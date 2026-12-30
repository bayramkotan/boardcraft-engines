// A database: one SQLite file (.bcdb) with the games of one game and an
// index of their positions.
//
// The moves of a game are numbers into the list of move texts. The index
// has a row for every position of the first plies of every game (all plies
// in small databases): what was played there and how the game ended. Large
// imports add their rows sorted, as a segment of their own; single games
// go to segment 0.

use crate::position;
use crate::records::{self, Format, Record};
use crate::rules::{Game, Rules, State};
use rusqlite::{params, params_from_iter, types::Value as Sql, Connection, OpenFlags, OptionalExtension};
use serde_json::{json, Value};
use std::collections::{BTreeMap, HashMap, HashSet};
use std::io::Read;
use std::path::{Path, PathBuf};
use std::sync::{mpsc, Mutex, OnceLock};

pub type Res<T> = Result<T, String>;

pub const EXT: &str = "bcdb";
const SCHEMA: i64 = 1;
/// Plies in the position index of a large database.
pub const DEPTH: u32 = 30;
/// Up to this many games every ply is in the index.
const SMALL: u64 = 20_000;
/// Rows sorted together in an import.
const CHUNK: usize = 2_000_000;

fn e(x: impl std::fmt::Display) -> String {
    x.to_string()
}

/// The folder of the databases (BCE_HOME overrides the app's folder).
pub fn default_dir() -> PathBuf {
    let var = |k: &str| std::env::var(k).ok().filter(|v| !v.is_empty());
    let root = if let Some(h) = var("BCE_HOME") {
        PathBuf::from(h)
    } else if cfg!(windows) {
        let base = var("APPDATA").or_else(|| var("USERPROFILE")).unwrap_or_else(|| ".".into());
        PathBuf::from(base).join("boardcraft-engines")
    } else {
        let home = PathBuf::from(var("HOME").unwrap_or_else(|| ".".into()));
        if cfg!(target_os = "macos") {
            home.join("Library/Application Support/boardcraft-engines")
        } else {
            var("XDG_DATA_HOME")
                .map_or_else(|| home.join(".local/share"), PathBuf::from)
                .join("boardcraft-engines")
        }
    };
    root.join("databases")
}

/// Small letters without accents, so "Aronjan" and "Şevket" are found as
/// they are typed.
pub fn fold(t: &str) -> String {
    let mut o = String::with_capacity(t.len());
    for c in t.chars() {
        let c = match c {
            'İ' | 'I' | 'ı' => 'i',
            _ => c,
        };
        for c in c.to_lowercase() {
            let plain = match c {
                'à'..='å' | 'ā' | 'ă' | 'ą' => 'a',
                'ç' | 'ć' | 'č' | 'ĉ' | 'ċ' => 'c',
                'ď' | 'đ' | 'ð' => 'd',
                'è'..='ë' | 'ē' | 'ė' | 'ę' | 'ě' => 'e',
                'ğ' | 'ģ' | 'ĝ' => 'g',
                'ì'..='ï' | 'ī' | 'į' => 'i',
                'ķ' => 'k',
                'ł' | 'ļ' | 'ľ' | 'ĺ' => 'l',
                'ñ' | 'ń' | 'ň' | 'ņ' => 'n',
                'ò'..='ö' | 'ø' | 'ō' | 'ő' => 'o',
                'ŕ' | 'ř' => 'r',
                'ś' | 'š' | 'ş' | 'ș' => 's',
                'ť' | 'ţ' | 'ț' => 't',
                'ù'..='ü' | 'ū' | 'ů' | 'ű' | 'ų' => 'u',
                'ý' | 'ÿ' => 'y',
                'ź' | 'ż' | 'ž' => 'z',
                'æ' => {
                    o.push('a');
                    'e'
                }
                'ß' => {
                    o.push('s');
                    's'
                }
                '\u{300}'..='\u{36f}' => continue,
                c => c,
            };
            o.push(plain);
        }
    }
    o
}

fn put_varint(out: &mut Vec<u8>, mut n: u32) {
    while n >= 0x80 {
        out.push(n as u8 | 0x80);
        n >>= 7;
    }
    out.push(n as u8);
}

fn varints(b: &[u8]) -> impl Iterator<Item = u32> + '_ {
    let mut i = 0;
    std::iter::from_fn(move || {
        let (mut n, mut shift) = (0u32, 0);
        loop {
            let c = *b.get(i)?;
            i += 1;
            n |= ((c & 0x7f) as u32) << shift;
            if c < 0x80 {
                return Some(n);
            }
            shift += 7;
            if shift > 28 {
                return None;
            }
        }
    })
}

fn hash(parts: impl Iterator<Item = u32>) -> i64 {
    let mut h = 0xcbf2_9ce4_8422_2325u64;
    for p in parts {
        for b in p.to_le_bytes() {
            h = (h ^ b as u64).wrapping_mul(0x100_0000_01b3);
        }
    }
    (h >> 1) as i64
}

fn hash_text<'a>(texts: impl Iterator<Item = &'a str>) -> i64 {
    hash(texts.flat_map(|t| t.bytes().map(u32::from).chain([0])))
}

/// What a position row says of its game: result, the mover's rating, year.
fn pack(rec: &Record, side: u8) -> i64 {
    let year = rec.date.get(..4).and_then(|y| y.parse::<i64>().ok()).unwrap_or(0);
    let year = if year > 1800 { (year - 1800).min(255) } else { 0 };
    let elo = (rec.elo[side as usize & 1] as i64).min(4095);
    rec.result as i64 | elo << 2 | year << 14
}

struct Row {
    h: u64,
    g: u32,
    ply: u16,
    m: u32,
    x: u32,
}

/// The key a game is recognised by: its first position and its moves.
fn same_key(rec: &Record) -> i64 {
    // By the position itself: files count the moves before it differently.
    let start = rec.start.as_ref().and_then(|_| rec.first_state()).map_or(0, |s| s.key()).to_string();
    hash_text(
        [rec.rules().id(), start.as_str()]
            .into_iter()
            .chain(rec.moves.iter().map(String::as_str)),
    )
}

// ------------------------------------------------------------ openings

struct Book(HashMap<u64, (&'static str, &'static str)>);

fn book() -> &'static Book {
    static B: OnceLock<Book> = OnceLock::new();
    B.get_or_init(|| {
        let mut map = HashMap::new();
        for l in include_str!("openings.tsv").lines() {
            let mut f = l.split('\t');
            let (Some(eco), Some(name), Some(uci)) = (f.next(), f.next(), f.next()) else { continue };
            let mut s = Rules::Chess.initial();
            for t in uci.split(' ') {
                match s.parse(t) {
                    Some(m) => s = s.play(&m),
                    None => break,
                }
            }
            map.entry(s.key()).or_insert((eco, name));
        }
        Book(map)
    })
}

/// ECO code and name of the opening of a position.
pub fn opening_of(key: u64) -> Option<(&'static str, &'static str)> {
    book().0.get(&key).copied()
}

const BOOK_PLIES: usize = 36;

// ------------------------------------------------------------- filters

/// Which games to take.
#[derive(Clone, Default)]
pub struct Filter {
    pub player: Option<String>,
    pub first: Option<String>,
    pub second: Option<String>,
    /// Together with `player`: the other side.
    pub against: Option<String>,
    /// 0..=3 as in Record; 4: decisive.
    pub result: Option<u8>,
    /// `player` won (1), lost (2) or drew (3).
    pub player_result: Option<u8>,
    pub elo_min: Option<u32>,
    pub elo_max: Option<u32>,
    /// Both players at least elo_min.
    pub elo_both: bool,
    pub from: Option<String>,
    pub to: Option<String>,
    pub event: Option<String>,
    pub opening: Option<String>,
    pub eco: Option<(String, String)>,
    pub plies_min: Option<u32>,
    pub plies_max: Option<u32>,
    pub rules: Option<Rules>,
    /// Words in any name.
    pub text: Option<String>,
    pub tags: Vec<(String, String)>,
    pub notes: bool,
    pub ids: Option<Vec<i64>>,
    /// Games in which this position was reached.
    pub position: Option<Box<State>>,
    /// Look at every ply of every game, not only at the index.
    pub deep: bool,
    pub start: Option<String>,
    /// The first moves, in this order.
    pub prefix: Option<Vec<String>>,
}

impl Filter {
    pub fn is_empty(&self) -> bool {
        let mut w = Where::default();
        w.simple(self);
        w.sql.is_empty()
            && self.player.is_none()
            && self.first.is_none()
            && self.second.is_none()
            && self.against.is_none()
            && self.event.is_none()
            && self.opening.is_none()
            && self.text.is_none()
            && self.position.is_none()
            && self.ids.is_none()
            && self.prefix.is_none()
    }
}

#[derive(Default)]
struct Where {
    sql: Vec<String>,
    args: Vec<Sql>,
}

impl Where {
    fn add(&mut self, sql: &str, args: Vec<Sql>) {
        self.sql.push(sql.into());
        self.args.extend(args);
    }

    fn simple(&mut self, f: &Filter) {
        match f.result {
            Some(4) => self.add("g.result IN (1,2)", vec![]),
            Some(r) => self.add("g.result = ?", vec![(r as i64).into()]),
            None => {}
        }
        if let Some(n) = f.elo_min {
            let how = if f.elo_both { "min" } else { "max" };
            self.add(&format!("{how}(g.elo1, g.elo2) >= ?"), vec![(n as i64).into()]);
        }
        if let Some(n) = f.elo_max {
            self.add("max(g.elo1, g.elo2) <= ? AND max(g.elo1, g.elo2) > 0", vec![(n as i64).into()]);
        }
        if let Some(d) = &f.from {
            self.add("g.date >= ?", vec![d.clone().into()]);
        }
        if let Some(d) = &f.to {
            // "2024" takes the whole year.
            self.add("g.date <> '' AND g.date < ?", vec![format!("{d}~").into()]);
        }
        if let Some((a, z)) = &f.eco {
            self.add("g.eco >= ? AND g.eco < ?", vec![a.clone().into(), format!("{z}~").into()]);
        }
        if let Some(n) = f.plies_min {
            self.add("g.plies >= ?", vec![(n as i64).into()]);
        }
        if let Some(n) = f.plies_max {
            self.add("g.plies <= ?", vec![(n as i64).into()]);
        }
        if let Some(r) = f.rules {
            self.add("g.rules = ?", vec![(r as i64).into()]);
        }
        for (k, v) in &f.tags {
            if v.is_empty() {
                self.add("instr(g.tags, ?) > 0", vec![format!("\"{k}\":").into()]);
            } else {
                self.add(
                    "json_extract(g.tags, ?) LIKE ?",
                    vec![format!("$.\"{}\"", k.replace('"', "")).into(), format!("%{v}%").into()],
                );
            }
        }
        if f.notes {
            self.add("g.id IN (SELECT game FROM notes)", vec![]);
        }
        if let Some(s) = &f.start {
            self.add("g.start = ?", vec![s.clone().into()]);
        }
    }
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Sort {
    Id,
    Date,
    First,
    Second,
    Elo,
    Event,
    Opening,
    Result,
    Plies,
}

impl Sort {
    pub fn parse(t: &str) -> Option<Sort> {
        Some(match t {
            "id" | "added" => Sort::Id,
            "date" => Sort::Date,
            "first" | "white" | "player" => Sort::First,
            "second" | "black" => Sort::Second,
            "elo" | "rating" => Sort::Elo,
            "event" => Sort::Event,
            "opening" | "eco" => Sort::Opening,
            "result" => Sort::Result,
            "length" | "plies" | "moves" => Sort::Plies,
            _ => return None,
        })
    }
}

/// A line of a list of games.
#[derive(Clone, Debug)]
pub struct Line {
    pub id: i64,
    pub rules: Rules,
    pub first: String,
    pub second: String,
    pub elo: [u16; 2],
    pub event: String,
    pub date: String,
    pub result: u8,
    pub eco: String,
    pub opening: String,
    pub plies: u32,
    pub notes: bool,
}

impl Line {
    pub fn json(&self) -> Value {
        json!({
            "id": self.id,
            "rules": self.rules.id(),
            "first": self.first,
            "second": self.second,
            "firstElo": self.elo[0],
            "secondElo": self.elo[1],
            "event": self.event,
            "date": self.date,
            "result": result_text(self.result),
            "eco": self.eco,
            "opening": self.opening,
            "plies": self.plies,
            "notes": self.notes,
        })
    }
}

pub fn result_text(r: u8) -> &'static str {
    ["*", "1-0", "0-1", "1/2-1/2"][r.min(3) as usize]
}

/// A move of the opening tree.
#[derive(Clone, Debug, Default)]
pub struct Branch {
    pub text: String,
    pub games: u64,
    /// Unknown, first won, second won, draw.
    pub results: [u64; 4],
    elo_sum: u64,
    elo_games: u64,
    pub last_year: u32,
    /// One of the games, the last one added.
    pub sample: i64,
}

impl Branch {
    pub fn elo(&self) -> u64 {
        self.elo_sum.checked_div(self.elo_games).unwrap_or(0)
    }

    /// Of the first player, 0..1.
    pub fn score(&self) -> Option<f64> {
        let n = self.results[1] + self.results[2] + self.results[3];
        (n > 0).then(|| (self.results[1] as f64 + self.results[3] as f64 / 2.0) / n as f64)
    }

    fn add(&mut self, g: i64, x: i64) {
        self.games += 1;
        self.results[(x & 3) as usize] += 1;
        let elo = (x >> 2 & 0xfff) as u64;
        if elo > 0 {
            self.elo_sum += elo;
            self.elo_games += 1;
        }
        let y = (x >> 14 & 0xff) as u32;
        if y > 0 {
            self.last_year = self.last_year.max(1800 + y);
        }
        self.sample = self.sample.max(g);
    }

    pub fn json(&self) -> Value {
        json!({
            "move": self.text,
            "games": self.games,
            "first": self.results[1],
            "draws": self.results[3],
            "second": self.results[2],
            "unknown": self.results[0],
            "score": self.score().map(|s| (s * 1000.0).round() / 1000.0),
            "elo": self.elo(),
            "lastYear": self.last_year,
            "sample": self.sample,
        })
    }
}

#[derive(Default, Debug, Clone)]
pub struct Report {
    pub read: u64,
    pub added: u64,
    pub doubles: u64,
    pub other_game: u64,
    pub refused: u64,
    pub cut: u64,
    /// The first few reasons.
    pub reasons: Vec<String>,
    pub seconds: f64,
}

impl Report {
    pub fn json(&self) -> Value {
        json!({
            "read": self.read, "added": self.added, "doubles": self.doubles,
            "otherGame": self.other_game, "refused": self.refused, "cut": self.cut,
            "reasons": self.reasons, "seconds": (self.seconds * 100.0).round() / 100.0,
        })
    }
}

pub struct ImportOptions {
    pub partial: bool,
    /// Leave out games that are there already.
    pub no_doubles: bool,
    /// None: every ply in small databases, 30 in large ones.
    pub depth: Option<u32>,
    pub limit: Option<u64>,
}

// ------------------------------------------------------------ database

pub struct Db {
    pub con: Connection,
    pub path: PathBuf,
    pub game: &'static Game,
    names: HashMap<String, i64>,
    moves: HashMap<String, u32>,
    texts: Vec<String>,
    names_loaded: bool,
    version: i64,
}

const TABLES: &str = "
CREATE TABLE meta (k TEXT PRIMARY KEY, v TEXT) WITHOUT ROWID;
CREATE TABLE names (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE, fold TEXT NOT NULL);
CREATE TABLE moves (id INTEGER PRIMARY KEY, text TEXT NOT NULL UNIQUE);
CREATE TABLE games (
  id INTEGER PRIMARY KEY AUTOINCREMENT, rules INTEGER NOT NULL,
  p1 INTEGER NOT NULL, p2 INTEGER NOT NULL, elo1 INTEGER NOT NULL, elo2 INTEGER NOT NULL,
  event INTEGER NOT NULL, date TEXT NOT NULL, result INTEGER NOT NULL,
  eco TEXT NOT NULL, opening INTEGER NOT NULL, plies INTEGER NOT NULL,
  same INTEGER NOT NULL, start TEXT, moves BLOB NOT NULL, tags TEXT, depth INTEGER NOT NULL,
  seg INTEGER NOT NULL);
CREATE TABLE notes (game INTEGER PRIMARY KEY, text TEXT NOT NULL);
CREATE TABLE trash (id INTEGER PRIMARY KEY, at TEXT NOT NULL, record TEXT NOT NULL);
CREATE TABLE segs (seg INTEGER PRIMARY KEY, rows INTEGER NOT NULL);
CREATE TABLE pos (seg INTEGER, h INTEGER, g INTEGER, ply INTEGER, m INTEGER, x INTEGER,
  PRIMARY KEY (seg, h, g, ply)) WITHOUT ROWID;
INSERT INTO segs VALUES (0, 0);
INSERT INTO names VALUES (0, '', '');
";

const INDEXES: [(&str, &str); 5] = [
    // Everything a list is filtered by, so that no game is read for it.
    ("games_list", "games (date, p1, p2, elo1, elo2, result, event, eco, opening, plies, rules)"),
    ("games_p1", "games (p1, date, result, p2)"),
    ("games_p2", "games (p2, date, result, p1)"),
    ("games_same", "games (same)"),
    ("games_event", "games (event)"),
];

impl Db {
    fn setup(con: &Connection) -> Res<()> {
        con.execute_batch(
            "PRAGMA journal_mode = WAL; PRAGMA synchronous = NORMAL; PRAGMA temp_store = MEMORY;
             PRAGMA cache_size = -65536; PRAGMA mmap_size = 1073741824; PRAGMA busy_timeout = 15000;",
        )
        .map_err(e)
    }

    pub fn create(path: &Path, game: &'static Game, title: &str) -> Res<Db> {
        if path.exists() {
            return Err(format!("{} is there already", path.display()));
        }
        if let Some(d) = path.parent() {
            std::fs::create_dir_all(d).map_err(e)?;
        }
        let con = Connection::open(path).map_err(e)?;
        con.execute_batch("PRAGMA page_size = 8192;").map_err(e)?;
        Db::setup(&con)?;
        con.execute_batch(&format!("BEGIN;{TABLES}COMMIT;")).map_err(e)?;
        for (n, on) in INDEXES {
            con.execute_batch(&format!("CREATE INDEX {n} ON {on}")).map_err(e)?;
        }
        let db = Db {
            con,
            path: path.into(),
            game,
            names: HashMap::new(),
            moves: HashMap::new(),
            texts: vec![],
            names_loaded: false,
            version: 0,
        };
        db.set_meta("schema", &SCHEMA.to_string())?;
        db.set_meta("game", game.id)?;
        db.set_meta("title", title)?;
        db.set_meta("created", &today())?;
        Ok(db)
    }

    pub fn open(path: &Path) -> Res<Db> {
        let flags = OpenFlags::SQLITE_OPEN_READ_WRITE | OpenFlags::SQLITE_OPEN_NO_MUTEX;
        let con = Connection::open_with_flags(path, flags)
            .map_err(|x| format!("{} cannot be opened: {x}", path.display()))?;
        let not = |x: rusqlite::Error| format!("{} is not a bc-db database: {x}", path.display());
        let get = |k: &str| -> Result<Option<String>, rusqlite::Error> {
            con.query_row("SELECT v FROM meta WHERE k = ?", [k], |r| r.get(0)).optional()
        };
        let schema: i64 = get("schema").map_err(not)?.and_then(|v| v.parse().ok()).unwrap_or(0);
        if schema > SCHEMA {
            return Err(format!("{} was made by a newer bc-db", path.display()));
        }
        let id = get("game").map_err(not)?.unwrap_or_default();
        let game = Game::by_id(&id).ok_or_else(|| format!("unknown game '{id}'"))?;
        Db::setup(&con)?;
        let mut db = Db {
            con,
            path: path.into(),
            game,
            names: HashMap::new(),
            moves: HashMap::new(),
            texts: vec![],
            names_loaded: false,
            version: 0,
        };
        db.load_moves()?;
        // An import that was stopped left its indexes out.
        db.indexes(true)?;
        Ok(db)
    }

    /// Reads the lists of names and moves again when another program has
    /// written to the file.
    pub fn refresh(&mut self) -> Res<()> {
        let v: i64 = self.con.query_row("PRAGMA data_version", [], |r| r.get(0)).map_err(e)?;
        if v != self.version {
            self.version = v;
            self.names_loaded = false;
            self.names.clear();
            self.load_moves()?;
        }
        Ok(())
    }

    pub fn meta(&self, k: &str) -> Option<String> {
        self.con
            .query_row("SELECT v FROM meta WHERE k = ?", [k], |r| r.get(0))
            .optional()
            .ok()
            .flatten()
    }

    pub fn set_meta(&self, k: &str, v: &str) -> Res<()> {
        self.con
            .execute("INSERT OR REPLACE INTO meta VALUES (?, ?)", [k, v])
            .map(|_| ())
            .map_err(e)
    }

    pub fn title(&self) -> String {
        self.meta("title").filter(|t| !t.is_empty()).unwrap_or_else(|| {
            self.path.file_stem().map(|s| s.to_string_lossy().into_owned()).unwrap_or_default()
        })
    }

    pub fn count(&self) -> u64 {
        self.con.query_row("SELECT count(*) FROM games", [], |r| r.get::<_, i64>(0)).unwrap_or(0) as u64
    }

    /// The rules most games are played by.
    pub fn main_rules(&self) -> &'static str {
        let first = self.game.rules[0];
        if self.game.rules.len() == 1 {
            return first.id();
        }
        self.con
            .query_row("SELECT rules FROM games GROUP BY rules ORDER BY count(*) DESC LIMIT 1", [], |r| r.get(0))
            .ok()
            .and_then(Rules::from_index)
            .unwrap_or(first)
            .id()
    }

    fn load_moves(&mut self) -> Res<()> {
        self.moves.clear();
        self.texts.clear();
        let mut q = self.con.prepare("SELECT id, text FROM moves ORDER BY id").map_err(e)?;
        let mut rows = q.query([]).map_err(e)?;
        while let Some(r) = rows.next().map_err(e)? {
            let (id, t): (i64, String) = (r.get(0).map_err(e)?, r.get(1).map_err(e)?);
            let id = id as usize;
            if self.texts.len() <= id {
                self.texts.resize(id + 1, String::new());
            }
            self.moves.insert(t.clone(), id as u32);
            self.texts[id] = t;
        }
        Ok(())
    }

    fn load_names(&mut self) -> Res<()> {
        if self.names_loaded {
            return Ok(());
        }
        let mut q = self.con.prepare("SELECT name, id FROM names").map_err(e)?;
        self.names =
            q.query_map([], |r| Ok((r.get(0)?, r.get(1)?))).map_err(e)?.collect::<Result<_, _>>().map_err(e)?;
        self.names_loaded = true;
        Ok(())
    }

    fn name_id(&mut self, name: &str) -> Res<i64> {
        if let Some(&id) = self.names.get(name) {
            return Ok(id);
        }
        self.con
            .prepare_cached("INSERT INTO names (name, fold) VALUES (?, ?)")
            .and_then(|mut q| q.execute([name, &fold(name)]))
            .map_err(e)?;
        let id = self.con.last_insert_rowid();
        self.names.insert(name.into(), id);
        Ok(id)
    }

    fn move_id(&mut self, text: &str) -> Res<u32> {
        if let Some(&id) = self.moves.get(text) {
            return Ok(id);
        }
        // Small numbers are written in one byte: the first moves met are
        // the common ones.
        let id = self.texts.len().max(1);
        self.con
            .prepare_cached("INSERT INTO moves VALUES (?, ?)")
            .and_then(|mut q| q.execute(params![id as i64, text]))
            .map_err(e)?;
        self.texts.resize(id, String::new());
        self.texts.push(text.into());
        self.moves.insert(text.into(), id as u32);
        Ok(id as u32)
    }

    fn indexes(&self, on: bool) -> Res<()> {
        for (n, def) in INDEXES {
            let sql = if on {
                format!("CREATE INDEX IF NOT EXISTS {n} ON {def}")
            } else {
                format!("DROP INDEX IF EXISTS {n}")
            };
            self.con.execute_batch(&sql).map_err(e)?;
        }
        Ok(())
    }

    /// Runs `f` in one transaction.
    fn atomic<T>(&mut self, f: impl FnOnce(&mut Db) -> Res<T>) -> Res<T> {
        self.con.execute_batch("BEGIN IMMEDIATE").map_err(e)?;
        match f(self).and_then(|v| self.con.execute_batch("COMMIT").map_err(e).map(|_| v)) {
            Ok(v) => Ok(v),
            Err(x) => {
                let _ = self.con.execute_batch("ROLLBACK");
                self.names_loaded = false;
                self.names.clear();
                self.load_moves()?;
                Err(x)
            }
        }
    }

    // ------------------------------------------------------ one game

    fn insert(&mut self, id: Option<i64>, rec: &Record, seg: i64, depth: u32) -> Res<i64> {
        let p1 = self.name_id(&rec.first)?;
        let p2 = self.name_id(&rec.second)?;
        let event = self.name_id(&rec.event)?;
        let opening = self.name_id(&rec.opening)?;
        let mut blob = Vec::with_capacity(rec.moves.len() * 2);
        for m in &rec.moves {
            let n = self.move_id(m)?;
            put_varint(&mut blob, n);
        }
        let tags = (!rec.tags.is_empty()).then(|| {
            let m: serde_json::Map<String, Value> =
                rec.tags.iter().map(|(k, v)| (k.clone(), json!(v))).collect();
            Value::Object(m).to_string()
        });
        self.con
            .prepare_cached("INSERT INTO games VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)")
            .and_then(|mut q| {
                q.execute(params![
                    id,
                    rec.rules as i64,
                    p1,
                    p2,
                    rec.elo[0],
                    rec.elo[1],
                    event,
                    rec.date,
                    rec.result as i64,
                    rec.eco,
                    opening,
                    rec.moves.len() as i64,
                    same_key(rec),
                    rec.start,
                    blob,
                    tags,
                    depth.min(rec.moves.len() as u32),
                    seg
                ])
            })
            .map_err(e)?;
        let id = self.con.last_insert_rowid();
        if let Some(n) = &rec.notes {
            self.con
                .prepare_cached("INSERT OR REPLACE INTO notes VALUES (?, ?)")
                .and_then(|mut q| q.execute(params![id, n]))
                .map_err(e)?;
        }
        Ok(id)
    }

    /// Adds one game (or puts it back under its number).
    pub fn add(&mut self, id: Option<i64>, rec: &Record) -> Res<i64> {
        self.load_names()?;
        self.atomic(|db| db.add_inner(id, rec))
    }

    fn add_inner(&mut self, id: Option<i64>, rec: &Record) -> Res<i64> {
        let states = rec.states()?;
        let depth = if self.count() < SMALL { u32::MAX } else { self.depth() };
        let id = self.insert(id, rec, 0, depth)?;
        for (i, m) in rec.moves.iter().enumerate().take(depth as usize) {
            let m = self.move_id(m)?;
            self.con
                .prepare_cached("INSERT INTO pos VALUES (0, ?, ?, ?, ?, ?)")
                .and_then(|mut q| {
                    q.execute(params![states[i].key() as i64, id, i as i64, m, pack(rec, states[i].side)])
                })
                .map_err(e)?;
        }
        // Where the game ended: a position without a move.
        if rec.moves.len() < depth as usize {
            let s = states.last().unwrap();
            self.con
                .prepare_cached("INSERT INTO pos VALUES (0, ?, ?, ?, 0, ?)")
                .and_then(|mut q| {
                    q.execute(params![s.key() as i64, id, rec.moves.len() as i64, pack(rec, s.side)])
                })
                .map_err(e)?;
        }
        Ok(id)
    }

    fn depth(&self) -> u32 {
        self.meta("depth").and_then(|d| d.parse().ok()).unwrap_or(DEPTH)
    }

    fn moves_of(&self, blob: &[u8]) -> Vec<String> {
        varints(blob)
            .map(|n| self.texts.get(n as usize).cloned().unwrap_or_default())
            .collect()
    }

    /// The whole game.
    pub fn get(&self, id: i64) -> Res<Record> {
        let mut q = self
            .con
            .prepare_cached(
                "SELECT g.rules, a.name, b.name, g.elo1, g.elo2, v.name, g.date, g.result, g.eco,
                   o.name, g.tags, g.start, g.moves, (SELECT text FROM notes WHERE game = g.id)
                 FROM games g JOIN names a ON a.id = g.p1 JOIN names b ON b.id = g.p2
                   JOIN names v ON v.id = g.event JOIN names o ON o.id = g.opening WHERE g.id = ?",
            )
            .map_err(e)?;
        q.query_row([id], |r| {
            let tags: Option<String> = r.get(10)?;
            let tags = tags
                .and_then(|t| serde_json::from_str::<serde_json::Map<String, Value>>(&t).ok())
                .unwrap_or_default()
                .into_iter()
                .map(|(k, v)| (k, v.as_str().unwrap_or("").to_string()))
                .collect();
            Ok(Record {
                rules: r.get(0)?,
                first: r.get(1)?,
                second: r.get(2)?,
                elo: [r.get(3)?, r.get(4)?],
                event: r.get(5)?,
                date: r.get(6)?,
                result: r.get(7)?,
                eco: r.get(8)?,
                opening: r.get(9)?,
                tags,
                start: r.get(11)?,
                moves: self.moves_of(r.get_ref(12)?.as_blob()?),
                notes: r.get(13)?,
            })
        })
        .optional()
        .map_err(e)?
        .ok_or_else(|| format!("there is no game {id}"))
    }

    /// Takes a game out of the tables and the index.
    fn take_out(&mut self, id: i64) -> Res<Record> {
        let rec = self.get(id)?;
        let (seg, depth): (i64, i64) = self
            .con
            .query_row("SELECT seg, depth FROM games WHERE id = ?", [id], |r| Ok((r.get(0)?, r.get(1)?)))
            .map_err(e)?;
        match rec.states() {
            Ok(states) => {
                let mut q = self
                    .con
                    .prepare_cached("DELETE FROM pos WHERE seg = ? AND h = ? AND g = ? AND ply = ?")
                    .map_err(e)?;
                // One more than the depth: the end of a short game.
                for (i, s) in states.iter().enumerate().take(depth as usize + 1) {
                    q.execute(params![seg, s.key() as i64, id, i as i64]).map_err(e)?;
                }
            }
            Err(_) => {
                self.con.execute("DELETE FROM pos WHERE g = ?", [id]).map_err(e)?;
            }
        }
        self.con.execute("DELETE FROM notes WHERE game = ?", [id]).map_err(e)?;
        self.con.execute("DELETE FROM games WHERE id = ?", [id]).map_err(e)?;
        Ok(rec)
    }

    /// Puts `rec` in the place of game `id`.
    pub fn replace(&mut self, id: i64, rec: &Record) -> Res<()> {
        rec.states()?;
        self.load_names()?;
        self.atomic(|db| {
            db.take_out(id)?;
            db.add_inner(Some(id), rec).map(|_| ())
        })
    }

    /// Moves games to the trash.
    pub fn delete(&mut self, ids: &[i64]) -> Res<u64> {
        self.atomic(|db| {
            let mut n = 0;
            for &id in ids {
                let rec = db.take_out(id)?;
                let text = record_json(&rec).to_string();
                db.con
                    .execute("INSERT OR REPLACE INTO trash VALUES (?, ?, ?)", params![id, today(), text])
                    .map_err(e)?;
                n += 1;
            }
            Ok(n)
        })
    }

    pub fn trash(&self) -> Res<Vec<(i64, String, Record)>> {
        let mut q = self.con.prepare("SELECT id, at, record FROM trash ORDER BY id").map_err(e)?;
        let v: Vec<(i64, String, String)> = q
            .query_map([], |r| Ok((r.get(0)?, r.get(1)?, r.get(2)?)))
            .map_err(e)?
            .collect::<Result<_, _>>()
            .map_err(e)?;
        Ok(v.into_iter()
            .filter_map(|(id, at, t)| Some((id, at, json_record(&serde_json::from_str(&t).ok()?)?)))
            .collect())
    }

    /// Brings games back from the trash (all of them without numbers).
    pub fn restore(&mut self, ids: &[i64]) -> Res<u64> {
        let list = self.trash()?;
        for id in ids {
            if !list.iter().any(|t| t.0 == *id) {
                return Err(format!("game {id} is not in the trash"));
            }
        }
        self.load_names()?;
        self.atomic(|db| {
            let mut n = 0;
            for (id, _, rec) in list {
                if ids.is_empty() || ids.contains(&id) {
                    db.add_inner(Some(id), &rec)?;
                    db.con.execute("DELETE FROM trash WHERE id = ?", [id]).map_err(e)?;
                    n += 1;
                }
            }
            Ok(n)
        })
    }

    pub fn empty_trash(&self) -> Res<u64> {
        self.con.execute("DELETE FROM trash", []).map(|n| n as u64).map_err(e)
    }

    // ------------------------------------------------------- import

    /// Reads files (or folders and archives of them) into the database.
    pub fn import(
        &mut self,
        files: &[PathBuf],
        o: &ImportOptions,
        progress: &mut dyn FnMut(&Report),
    ) -> Res<Report> {
        let t = std::time::Instant::now();
        let game = self.game;
        let partial = o.partial;
        let shallow = o.depth.unwrap_or_else(|| self.depth()).max(1);
        let threads = std::thread::available_parallelism().map_or(2, |n| n.get()).clamp(1, 16);
        type Read = Result<Parsed, records::Refused>;
        let (text_in, text_out) = mpsc::sync_channel::<(u64, u32, Vec<(String, Format)>)>(threads * 2);
        let (rec_in, rec_out) = mpsc::sync_channel::<(u64, Vec<Read>)>(threads * 2);
        let text_out = Mutex::new(text_out);
        let limit = o.limit.unwrap_or(u64::MAX);
        let mut report = Report::default();
        self.load_names()?;
        self.con.execute_batch("BEGIN IMMEDIATE").map_err(e)?;
        let start = self.count();
        let small = o.depth.is_none();
        let result = std::thread::scope(|sc| {
            let reader = sc.spawn(move || -> Res<()> {
                let mut batch = vec![];
                let mut size = 0;
                let (mut no, mut n) = (0, 0u64);
                let mut list = vec![];
                for f in files {
                    collect_files(f, &mut list, true)?;
                }
                if list.is_empty() {
                    return Err("no record files (pgn, pdn, sgf, kif, csa, usi, psq) there".into());
                }
                let mut go_on = true;
                // Every ply of the first games, fewer once it is a large
                // database.
                let depth = |n: u64| if small && start + n <= SMALL { u32::MAX } else { shallow };
                for f in &list {
                    let mut take = |text: String, format: Format| {
                        size += text.len();
                        batch.push((text, format));
                        n += 1;
                        if batch.len() >= 256 || size > 400_000 {
                            size = 0;
                            go_on = text_in.send((no, depth(n), std::mem::take(&mut batch))).is_ok();
                            no += 1;
                        }
                        go_on &= n < limit;
                        go_on
                    };
                    read_file(f, game, &mut take).map_err(|x| format!("{}: {x}", f.display()))?;
                    if !go_on {
                        break;
                    }
                }
                if !batch.is_empty() {
                    let _ = text_in.send((no, depth(n), batch));
                }
                Ok(())
            });
            for _ in 0..threads {
                let rec_in = rec_in.clone();
                let text_out = &text_out;
                sc.spawn(move || loop {
                    let Ok((no, depth, texts)) = text_out.lock().unwrap().recv() else { break };
                    let list = texts.iter().map(|(t, f)| read_one(t, *f, game, partial, depth)).collect();
                    if rec_in.send((no, list)).is_err() {
                        break;
                    }
                });
            }
            drop(rec_in);
            // The writer, in the order of the files.
            let mut wait: BTreeMap<u64, Vec<Read>> = BTreeMap::new();
            let mut next = 0;
            let mut w = Writer::new(self, o, start)?;
            let mut last = std::time::Instant::now();
            for (no, list) in rec_out.iter() {
                wait.insert(no, list);
                while let Some(list) = wait.remove(&next) {
                    next += 1;
                    for r in list {
                        report.read += 1;
                        match r {
                            Ok(p) => w.put(&p, &mut report)?,
                            Err(records::Refused::OtherGame(_)) => report.other_game += 1,
                            Err(records::Refused::Bad(x)) => {
                                report.refused += 1;
                                if report.reasons.len() < 20 {
                                    report.reasons.push(format!("game {}: {x}", report.read));
                                }
                            }
                        }
                    }
                }
                if last.elapsed().as_millis() > 250 {
                    last = std::time::Instant::now();
                    report.seconds = t.elapsed().as_secs_f64();
                    progress(&report);
                }
            }
            reader.join().map_err(|_| "reading stopped".to_string())??;
            w.finish()
        });
        match result {
            Ok(()) => {
                self.con.execute_batch("COMMIT").map_err(e)?;
            }
            Err(x) => {
                let _ = self.con.execute_batch("ROLLBACK");
                self.names_loaded = false;
                self.names.clear();
                self.load_moves()?;
                return Err(x);
            }
        }
        let _ = self.con.execute_batch("PRAGMA optimize; PRAGMA wal_checkpoint(TRUNCATE);");
        report.seconds = t.elapsed().as_secs_f64();
        Ok(report)
    }

    /// Copies games of another database of the same game.
    pub fn copy_from(&mut self, src: &Db, ids: Option<&[i64]>, no_doubles: bool) -> Res<Report> {
        if src.game.id != self.game.id {
            return Err(format!("{} is a database of {}", src.title(), src.game.name));
        }
        let all;
        let ids = match ids {
            Some(i) => i,
            None => {
                all = src.ids()?;
                &all
            }
        };
        self.load_names()?;
        let t = std::time::Instant::now();
        let start = self.count();
        let mut report = Report::default();
        let o = ImportOptions { partial: false, no_doubles, depth: None, limit: None };
        self.atomic(|db| {
            let mut w = Writer::new(db, &o, start)?;
            for &id in ids {
                let rec = src.get(id)?;
                report.read += 1;
                match rec.states() {
                    Ok(s) => {
                        let keys: Vec<u64> = s.iter().map(State::key).collect();
                        let depth = if start + report.read <= SMALL { u32::MAX } else { w.db.depth() };
                        w.put(&Parsed { side: s[0].side, rec, keys, depth }, &mut report)?;
                    }
                    Err(x) => {
                        report.refused += 1;
                        report.reasons.push(format!("game {id}: {x}"));
                    }
                }
            }
            w.finish()
        })?;
        report.seconds = t.elapsed().as_secs_f64();
        Ok(report)
    }

    pub fn ids(&self) -> Res<Vec<i64>> {
        self.ints("SELECT id FROM games ORDER BY id", vec![])
    }

    fn ints(&self, sql: &str, args: Vec<Sql>) -> Res<Vec<i64>> {
        let mut q = self.con.prepare(sql).map_err(e)?;
        let v = q.query_map(params_from_iter(args), |r| r.get(0)).map_err(e)?;
        v.collect::<Result<_, _>>().map_err(e)
    }

    // ------------------------------------------------------- search

    /// The names that have every word of `text`.
    fn name_ids(&self, text: &str) -> Res<Vec<i64>> {
        let t = fold(text);
        // "Carlsen, Magnus" finds "Magnus Carlsen" too.
        let words: Vec<String> = t
            .split(|c: char| c.is_whitespace() || c == ',')
            .filter(|w| !w.is_empty())
            .map(|w| format!("%{}%", w.replace(['%', '_'], "")))
            .collect();
        if words.is_empty() {
            return Ok(vec![0]);
        }
        let sql = format!("SELECT id FROM names WHERE id > 0{}", " AND fold LIKE ?".repeat(words.len()));
        self.ints(&sql, words.into_iter().map(Sql::from).collect())
    }

    fn where_of(&self, f: &Filter) -> Res<Where> {
        let mut w = Where::default();
        w.simple(f);
        let list = |v: &[i64]| v.iter().map(i64::to_string).collect::<Vec<_>>().join(",");
        if let Some(p) = &f.player {
            let a = list(&self.name_ids(p)?);
            let b = match &f.against {
                Some(o) => list(&self.name_ids(o)?),
                None => String::new(),
            };
            let one = |me: &str, other: &str, won: u8| {
                let mut s = format!("g.{me} IN ({a})");
                if f.against.is_some() {
                    s += &format!(" AND g.{other} IN ({b})");
                }
                match f.player_result {
                    Some(1) => s += &format!(" AND g.result = {won}"),
                    Some(2) => s += &format!(" AND g.result = {}", 3 - won),
                    Some(r) => s += &format!(" AND g.result = {r}"),
                    None => {}
                }
                s
            };
            // Two indexes, one for each side.
            w.add(
                &format!(
                    "g.id IN (SELECT id FROM games g WHERE {} UNION ALL SELECT id FROM games g WHERE {})",
                    one("p1", "p2", 1),
                    one("p2", "p1", 2)
                ),
                vec![],
            );
        }
        for (col, v) in [("p1", &f.first), ("p2", &f.second), ("event", &f.event), ("opening", &f.opening)] {
            if let Some(v) = v {
                w.add(&format!("g.{col} IN ({})", list(&self.name_ids(v)?)), vec![]);
            }
        }
        if let Some(t) = &f.text {
            for word in t.split_whitespace() {
                let ids = list(&self.name_ids(word)?);
                w.add(
                    &format!(
                        "(g.p1 IN ({ids}) OR g.p2 IN ({ids}) OR g.event IN ({ids}) OR g.opening IN ({ids})
                          OR g.eco = ? OR g.date LIKE ?)"
                    ),
                    vec![word.to_uppercase().into(), format!("{word}%").into()],
                );
            }
        }
        if let Some(v) = &f.prefix {
            let mut b = vec![];
            for m in v {
                // A move nobody has played: no game.
                put_varint(&mut b, self.moves.get(m).copied().unwrap_or(u32::MAX >> 4));
            }
            w.add("substr(g.moves, 1, ?) = ?", vec![(b.len() as i64).into(), b.into()]);
        }
        if let Some(v) = &f.ids {
            w.add(&format!("g.id IN ({})", list(v)), vec![]);
        }
        if let Some(s) = &f.position {
            let v = self.with_position(s, f.deep)?;
            // Long lists go through a table of their own.
            self.con
                .execute_batch("CREATE TEMP TABLE IF NOT EXISTS hits (id INTEGER PRIMARY KEY); DELETE FROM hits;")
                .map_err(e)?;
            let mut q = self.con.prepare_cached("INSERT OR IGNORE INTO hits VALUES (?)").map_err(e)?;
            for id in v {
                q.execute([id]).map_err(e)?;
            }
            w.add("g.id IN (SELECT id FROM hits)", vec![]);
        }
        Ok(w)
    }

    /// The numbers of the games that fit, in order.
    pub fn find(&self, f: &Filter, sort: Sort, down: bool, limit: u64, offset: u64) -> Res<Vec<i64>> {
        let w = self.where_of(f)?;
        let d = if down { "DESC" } else { "ASC" };
        let name = |col: &str| (format!("JOIN names n ON n.id = g.{col}"), format!("n.fold {d}, g.id"));
        let (join, order) = match sort {
            Sort::Id => (String::new(), format!("g.id {d}")),
            Sort::Date => (String::new(), format!("g.date {d}, g.id {d}")),
            Sort::First => name("p1"),
            Sort::Second => name("p2"),
            Sort::Event => name("event"),
            Sort::Opening => (
                "JOIN names n ON n.id = g.opening".into(),
                format!("(g.eco = '' AND g.opening = 0), g.eco {d}, n.fold {d}, g.id"),
            ),
            Sort::Elo => (String::new(), format!("max(g.elo1, g.elo2) {d}, g.elo1 + g.elo2 {d}, g.id")),
            Sort::Result => (String::new(), format!("g.result {d}, g.id")),
            Sort::Plies => (String::new(), format!("g.plies {d}, g.id")),
        };
        let sql = format!(
            "SELECT g.id FROM games g {join} {}{} ORDER BY {order} LIMIT {} OFFSET {offset}",
            if w.sql.is_empty() { "" } else { "WHERE " },
            w.sql.join(" AND "),
            limit.min(i64::MAX as u64)
        );
        self.ints(&sql, w.args)
    }

    /// How many games fit, and how they ended.
    pub fn tally(&self, f: &Filter) -> Res<[u64; 4]> {
        let w = self.where_of(f)?;
        let sql = format!(
            "SELECT g.result, count(*) FROM games g {}{} GROUP BY 1",
            if w.sql.is_empty() { "" } else { "WHERE " },
            w.sql.join(" AND ")
        );
        let mut out = [0; 4];
        let mut q = self.con.prepare(&sql).map_err(e)?;
        let mut rows = q.query(params_from_iter(w.args)).map_err(e)?;
        while let Some(r) = rows.next().map_err(e)? {
            let (k, n): (i64, i64) = (r.get(0).map_err(e)?, r.get(1).map_err(e)?);
            out[k.clamp(0, 3) as usize] += n as u64;
        }
        Ok(out)
    }

    pub fn lines(&self, ids: &[i64]) -> Res<Vec<Line>> {
        let mut q = self
            .con
            .prepare_cached(
                "SELECT g.id, g.rules, a.name, b.name, g.elo1, g.elo2, v.name, g.date, g.result, g.eco,
                   o.name, g.plies, EXISTS (SELECT 1 FROM notes WHERE game = g.id)
                 FROM games g JOIN names a ON a.id = g.p1 JOIN names b ON b.id = g.p2
                   JOIN names v ON v.id = g.event JOIN names o ON o.id = g.opening WHERE g.id = ?",
            )
            .map_err(e)?;
        ids.iter()
            .map(|id| {
                q.query_row([id], |r| {
                    Ok(Line {
                        id: r.get(0)?,
                        rules: Rules::from_index(r.get(1)?).unwrap_or(self.game.rules[0]),
                        first: r.get(2)?,
                        second: r.get(3)?,
                        elo: [r.get(4)?, r.get(5)?],
                        event: r.get(6)?,
                        date: r.get(7)?,
                        result: r.get(8)?,
                        eco: r.get(9)?,
                        opening: r.get(10)?,
                        plies: r.get(11)?,
                        notes: r.get(12)?,
                    })
                })
                .map_err(e)
            })
            .collect()
    }

    fn segments(&self) -> Res<Vec<i64>> {
        self.ints("SELECT seg FROM segs ORDER BY seg", vec![])
    }

    /// The games a position was reached in.
    pub fn with_position(&self, s: &State, deep: bool) -> Res<Vec<i64>> {
        let key = s.key() as i64;
        let mut out: HashSet<i64> = HashSet::new();
        for seg in self.segments()? {
            out.extend(self.ints("SELECT DISTINCT g FROM pos WHERE seg = ? AND h = ?", vec![seg.into(), key.into()])?);
        }
        if deep {
            out.extend(self.scan(s, &out)?);
        }
        let mut v: Vec<i64> = out.into_iter().collect();
        v.sort_unstable();
        Ok(v)
    }

    /// Whether every position of every game is in the index.
    pub fn complete(&self) -> bool {
        self.con
            .query_row("SELECT EXISTS (SELECT 1 FROM games WHERE depth < plies)", [], |r| r.get::<_, bool>(0))
            .map(|x| !x)
            .unwrap_or(false)
    }

    /// Plays through the games the index does not hold to their end.
    fn scan(&self, s: &State, known: &HashSet<i64>) -> Res<Vec<i64>> {
        let key = s.key();
        let threads = std::thread::available_parallelism().map_or(2, |n| n.get()).clamp(1, 16);
        let mut q = self
            .con
            .prepare("SELECT id, start, moves, depth FROM games WHERE depth < plies AND rules = ?")
            .map_err(e)?;
        let mut rows = q.query([s.rules as i64]).map_err(e)?;
        type Job = Vec<(i64, Option<String>, Vec<u8>, i64)>;
        let (tx, rx) = mpsc::sync_channel::<Job>(threads * 2);
        let rx = Mutex::new(rx);
        let found = Mutex::new(vec![]);
        let texts = &self.texts;
        let men = s.board.iter().filter(|&&p| p != 0).count();
        // Where pieces only go, a game with fewer men cannot come back.
        let shrinks = s.rules.is_draughts()
            || (s.rules.is_chess() && s.rules != Rules::Crazyhouse)
            || matches!(s.rules, Rules::Shatranj | Rules::Makruk | Rules::Chaturanga | Rules::Xiangqi | Rules::Janggi);
        std::thread::scope(|sc| -> Res<()> {
            for _ in 0..threads {
                let (rx, found) = (&rx, &found);
                sc.spawn(move || loop {
                    let Ok(job) = rx.lock().unwrap().recv() else { break };
                    for (id, start, blob, depth) in job {
                        let first = match &start {
                            Some(t) => position::read(s.rules, t),
                            None => Some(s.rules.initial()),
                        };
                        let Some(mut at) = first else { continue };
                        for (i, n) in varints(&blob).enumerate() {
                            let Some(m) = texts.get(n as usize).and_then(|t| at.parse(t)) else { break };
                            at = at.play(&m);
                            if i as i64 + 1 >= depth && at.key() == key {
                                found.lock().unwrap().push(id);
                                break;
                            }
                            if shrinks && m.capture && at.board.iter().filter(|&&p| p != 0).count() < men {
                                break;
                            }
                        }
                    }
                });
            }
            let mut job = vec![];
            while let Some(r) = rows.next().map_err(e)? {
                let id: i64 = r.get(0).map_err(e)?;
                if known.contains(&id) {
                    continue;
                }
                job.push((
                    id,
                    r.get(1).map_err(e)?,
                    r.get(2).map_err(e)?,
                    r.get(3).map_err(e)?,
                ));
                if job.len() == 512 && tx.send(std::mem::take(&mut job)).is_err() {
                    break;
                }
            }
            let _ = tx.send(job);
            drop(tx);
            Ok(())
        })?;
        Ok(found.into_inner().unwrap())
    }

    fn texts_at(&self, n: u32) -> Option<&str> {
        self.texts.get(n as usize).map(String::as_str)
    }

    /// The moves played from a position, the most played first, and the
    /// number of games; `only` takes the games that fit a filter.
    pub fn tree(&self, s: &State, only: Option<&HashSet<i64>>) -> Res<(Vec<Branch>, u64)> {
        let key = s.key() as i64;
        let mut games = 0;
        let mut map: HashMap<u32, Branch> = HashMap::new();
        let mut q = self
            .con
            .prepare_cached("SELECT g, m, x FROM pos WHERE seg = ? AND h = ? ORDER BY g, ply")
            .map_err(e)?;
        for seg in self.segments()? {
            let mut rows = q.query(params![seg, key]).map_err(e)?;
            // A game that comes back to the position counts once a move.
            let mut game = -1;
            let mut seen: Vec<u32> = vec![];
            while let Some(r) = rows.next().map_err(e)? {
                let (g, m, x): (i64, u32, i64) =
                    (r.get(0).map_err(e)?, r.get(1).map_err(e)?, r.get(2).map_err(e)?);
                if g != game {
                    game = g;
                    seen.clear();
                }
                if m == 0 || seen.contains(&m) || only.is_some_and(|o| !o.contains(&g)) {
                    continue;
                }
                games += u64::from(seen.is_empty());
                seen.push(m);
                map.entry(m).or_default().add(g, x);
            }
        }
        let mut v: Vec<Branch> = map
            .into_iter()
            .map(|(m, b)| Branch { text: self.texts_at(m).unwrap_or("").into(), ..b })
            .collect();
        v.sort_by(|a, b| b.games.cmp(&a.games).then_with(|| a.text.cmp(&b.text)));
        Ok((v, games))
    }

    // --------------------------------------------------- management

    /// Groups of games with the same moves (and, unless `loose`, the same
    /// players); the fullest record of a group first.
    pub fn doubles(&self, loose: bool) -> Res<Vec<Vec<i64>>> {
        let by = if loose { "same" } else { "same, p1, p2" };
        let sql = format!(
            "SELECT g.id, g.same, g.p1, g.p2, length(coalesce(g.tags, '')) + (g.date <> '') * 20
                + (g.event > 0) * 20 + (g.elo1 > 0) * 20 + (g.result > 0) * 40
                + coalesce((SELECT length(text) FROM notes WHERE game = g.id), 0) AS full
             FROM games g JOIN (SELECT {by} FROM games WHERE plies > 0 GROUP BY {by} HAVING count(*) > 1) d
               ON d.same = g.same {} ORDER BY g.same, g.p1 * ?1, g.p2 * ?1, full DESC, g.id",
            if loose { "" } else { "AND d.p1 = g.p1 AND d.p2 = g.p2" }
        );
        let mut q = self.con.prepare(&sql).map_err(e)?;
        let mut rows = q.query([i64::from(!loose)]).map_err(e)?;
        let mut out: Vec<Vec<i64>> = vec![];
        let mut last = None;
        while let Some(r) = rows.next().map_err(e)? {
            let id: i64 = r.get(0).map_err(e)?;
            let (a, b, c): (i64, i64, i64) =
                (r.get(1).map_err(e)?, r.get(2).map_err(e)?, r.get(3).map_err(e)?);
            let k = if loose { (a, 0, 0) } else { (a, b, c) };
            if last == Some(k) {
                out.last_mut().unwrap().push(id);
            } else {
                out.push(vec![id]);
                last = Some(k);
            }
        }
        Ok(out)
    }

    /// Writes a name (of a player, an event or an opening) another way in
    /// every game; two ways of one name become one.
    pub fn rename(&mut self, old: &str, new: &str) -> Res<u64> {
        self.load_names()?;
        let Some(&a) = self.names.get(old).filter(|&&a| a > 0) else {
            return Err(format!("no name is written \"{old}\" (see: names)"));
        };
        self.atomic(|db| {
            let b = db.name_id(new)?;
            let mut n = 0;
            if a != b {
                for c in ["p1", "p2", "event", "opening"] {
                    n += db
                        .con
                        .execute(&format!("UPDATE games SET {c} = ? WHERE {c} = ?"), [b, a])
                        .map_err(e)?;
                }
                db.con.execute("DELETE FROM names WHERE id = ?", [a]).map_err(e)?;
                db.names.remove(old);
            }
            Ok(n as u64)
        })
    }

    pub fn compact(&mut self) -> Res<()> {
        self.atomic(|db| {
            db.con
                .execute_batch(
                    "CREATE TABLE pos2 (seg INTEGER, h INTEGER, g INTEGER, ply INTEGER, m INTEGER, x INTEGER,
                       PRIMARY KEY (seg, h, g, ply)) WITHOUT ROWID;
                     INSERT INTO pos2 SELECT 0, h, g, ply, m, x FROM pos ORDER BY h, g, ply;
                     DROP TABLE pos; ALTER TABLE pos2 RENAME TO pos;
                     DELETE FROM segs WHERE seg > 0; UPDATE games SET seg = 0 WHERE seg <> 0;
                     UPDATE segs SET rows = (SELECT count(*) FROM pos);
                     DELETE FROM names WHERE id > 0 AND id NOT IN (SELECT p1 FROM games UNION SELECT p2 FROM games
                       UNION SELECT event FROM games UNION SELECT opening FROM games);",
                )
                .map_err(e)?;
            db.names_loaded = false;
            db.names.clear();
            Ok(())
        })?;
        self.con.execute_batch("VACUUM; PRAGMA wal_checkpoint(TRUNCATE);").map_err(e)
    }

    pub fn backup(&self, to: &Path) -> Res<()> {
        if to.exists() {
            return Err(format!("{} is there already", to.display()));
        }
        self.con.execute("VACUUM INTO ?", [to.to_string_lossy()]).map(|_| ()).map_err(e)
    }

    /// Reads everything back: the file itself, every game by the rules and
    /// its rows in the index. The problems found.
    pub fn check(&self) -> Res<(u64, Vec<String>)> {
        let mut bad = vec![];
        let ok: String =
            self.con.query_row("PRAGMA integrity_check(5)", [], |r| r.get(0)).map_err(e)?;
        if ok != "ok" {
            bad.push(ok);
        }
        let mut rows = 0i64;
        let ids = self.ids()?;
        for &id in &ids {
            let rec = match self.get(id) {
                Ok(r) => r,
                Err(x) => {
                    bad.push(format!("game {id}: {x}"));
                    continue;
                }
            };
            let states = match rec.states() {
                Ok(s) => s,
                Err(x) => {
                    bad.push(format!("game {id}: {x}"));
                    continue;
                }
            };
            let (seg, depth): (i64, i64) = self
                .con
                .prepare_cached("SELECT seg, depth FROM games WHERE id = ?")
                .and_then(|mut q| q.query_row([id], |r| Ok((r.get(0)?, r.get(1)?))))
                .map_err(e)?;
            let mut q = self
                .con
                .prepare_cached("SELECT m, x FROM pos WHERE seg = ? AND h = ? AND g = ? AND ply = ?")
                .map_err(e)?;
            for (i, s) in states.iter().enumerate().take(depth as usize + 1) {
                let r: Option<(u32, i64)> = q
                    .query_row(params![seg, s.key() as i64, id, i as i64], |r| Ok((r.get(0)?, r.get(1)?)))
                    .optional()
                    .map_err(e)?;
                match r {
                    Some((m, x)) => {
                        rows += 1;
                        let right = rec.moves.get(i).map_or(m == 0, |t| self.texts_at(m) == Some(t));
                        if !right || x != pack(&rec, s.side) {
                            bad.push(format!("game {id}: the index is wrong at ply {i}"));
                        }
                    }
                    None if i as i64 == depth && depth < rec.moves.len() as i64 => {}
                    None => bad.push(format!("game {id}: ply {i} is not in the index")),
                }
                if bad.len() > 50 {
                    return Ok((ids.len() as u64, bad));
                }
            }
        }
        let all: i64 = self.con.query_row("SELECT count(*) FROM pos", [], |r| r.get(0)).map_err(e)?;
        if all != rows && bad.is_empty() {
            bad.push(format!("the index has {} rows of no game", all - rows));
        }
        Ok((ids.len() as u64, bad))
    }

    /// Makes the position index again, `depth` plies deep.
    pub fn reindex(&mut self, depth: Option<u32>) -> Res<()> {
        if let Some(d) = depth {
            self.set_meta("depth", &d.to_string())?;
        }
        let ids = self.ids()?;
        let depth = depth.unwrap_or(if ids.len() as u64 <= SMALL { u32::MAX } else { self.depth() });
        self.atomic(|db| {
            db.con
                .execute_batch("DELETE FROM pos; DELETE FROM segs WHERE seg > 0; UPDATE segs SET rows = 0;")
                .map_err(e)?;
            let mut rows = vec![];
            for id in ids {
                let rec = db.get(id)?;
                let n = depth.min(rec.moves.len() as u32);
                let Ok(states) = rec.states() else { continue };
                db.con
                    .prepare_cached("UPDATE games SET depth = ?, seg = ? WHERE id = ?")
                    .and_then(|mut q| q.execute(params![n, 0, id]))
                    .map_err(e)?;
                for (i, s) in states.iter().enumerate() {
                    if i as u32 >= depth {
                        break;
                    }
                    let m = rec.moves.get(i).map_or(0, |t| db.moves[t]);
                    rows.push(Row {
                        h: s.key(),
                        g: id as u32,
                        ply: i as u16,
                        m,
                        x: pack(&rec, s.side) as u32,
                    });
                }
            }
            put_rows(&db.con, 0, &mut rows)
        })?;
        self.con.execute_batch("PRAGMA wal_checkpoint(TRUNCATE);").map_err(e)
    }

    /// Grouped counts for the statistics: (name, games, results).
    pub fn groups(&self, what: &str, f: &Filter, limit: u32) -> Res<Vec<(String, u64, [u64; 4])>> {
        let w = self.where_of(f)?;
        let cond = if w.sql.is_empty() { "1".into() } else { w.sql.join(" AND ") };
        let (col, join, order) = match what {
            "year" => ("substr(g.date, 1, 4)", "", "1"),
            "event" => ("n.name", "JOIN names n ON n.id = g.event", "2 DESC, 1"),
            "opening" => (
                "CASE WHEN instr(n.name, ':') > 0 THEN substr(n.name, 1, instr(n.name, ':') - 1) ELSE n.name END",
                "JOIN names n ON n.id = g.opening",
                "2 DESC, 1",
            ),
            "eco" => ("g.eco", "", "2 DESC, 1"),
            "rules" => ("g.rules", "", "2 DESC, 1"),
            "elo" => ("max(g.elo1, g.elo2) / 200 * 200", "", "1"),
            _ => return Err(format!("cannot group by {what}")),
        };
        let sql = format!(
            "SELECT {col}, count(*), sum(g.result = 0), sum(g.result = 1), sum(g.result = 2), sum(g.result = 3)
             FROM games g {join} WHERE {cond} GROUP BY 1 ORDER BY {order} LIMIT {limit}"
        );
        let mut q = self.con.prepare(&sql).map_err(e)?;
        let v = q
            .query_map(params_from_iter(w.args), |r| {
                let k: Sql = r.get(0)?;
                let k = match k {
                    Sql::Integer(n) if what == "rules" => {
                        Rules::from_index(n as u8).map_or(String::new(), |r| r.id().into())
                    }
                    Sql::Integer(n) => n.to_string(),
                    Sql::Text(t) => t,
                    _ => String::new(),
                };
                let n = |i| r.get::<_, i64>(i).map(|x| x as u64);
                Ok((k, n(1)?, [n(2)?, n(3)?, n(4)?, n(5)?]))
            })
            .map_err(e)?;
        v.collect::<Result<_, _>>().map_err(e)
    }

    /// The players with the most games: name, games, wins, draws, losses,
    /// highest rating.
    pub fn players(&self, like: &str, limit: u32) -> Res<Vec<(String, [u64; 5])>> {
        let ids = if like.is_empty() { None } else { Some(self.name_ids(like)?) };
        let cond = ids.map_or(String::new(), |v| {
            format!("WHERE p IN ({})", v.iter().map(i64::to_string).collect::<Vec<_>>().join(","))
        });
        let sql = format!(
            "SELECT n.name, c, w, d, l, r FROM (
               SELECT p, sum(c) AS c, sum(w) AS w, sum(d) AS d, sum(l) AS l, max(r) AS r FROM (
                 SELECT p1 AS p, count(*) AS c, sum(result = 1) AS w, sum(result = 3) AS d, sum(result = 2) AS l,
                   max(elo1) AS r FROM games GROUP BY p1
                 UNION ALL
                 SELECT p2, count(*), sum(result = 2), sum(result = 3), sum(result = 1), max(elo2)
                   FROM games GROUP BY p2) {cond} GROUP BY p ORDER BY 2 DESC LIMIT {limit}) q
             JOIN names n ON n.id = q.p ORDER BY c DESC, n.name"
        );
        let mut q = self.con.prepare(&sql).map_err(e)?;
        let v = q
            .query_map([], |r| {
                let n = |i| r.get::<_, i64>(i).map(|x| x as u64);
                Ok((r.get(0)?, [n(1)?, n(2)?, n(3)?, n(4)?, n(5)?]))
            })
            .map_err(e)?;
        v.collect::<Result<_, _>>().map_err(e)
    }

    /// Average length in plies and the shortest and longest games.
    pub fn lengths(&self) -> Res<(f64, i64, i64)> {
        self.con
            .query_row("SELECT coalesce(avg(plies), 0), coalesce(min(plies), 0), coalesce(max(plies), 0) FROM games", [], |r| {
                Ok((r.get(0)?, r.get(1)?, r.get(2)?))
            })
            .map_err(e)
    }
}

// -------------------------------------------------------- bulk writing

struct Writer<'a> {
    db: &'a mut Db,
    rows: Vec<Row>,
    /// Segment the rows go to.
    seg: i64,
    known: Option<HashSet<(i64, i64, i64)>>,
    bare: bool,
}

impl<'a> Writer<'a> {
    fn new(db: &'a mut Db, o: &ImportOptions, start: u64) -> Res<Writer<'a>> {
        let known = if o.no_doubles {
            let mut q = db.con.prepare("SELECT same, p1, p2 FROM games").map_err(e)?;
            let v = q.query_map([], |r| Ok((r.get(0)?, r.get(1)?, r.get(2)?))).map_err(e)?;
            Some(v.collect::<Result<_, _>>().map_err(e)?)
        } else {
            None
        };
        if let Some(d) = o.depth {
            db.set_meta("depth", &d.to_string())?;
        }
        // Into an almost empty database: the indexes come at the end.
        let bare = start < 2000;
        if bare {
            db.indexes(false)?;
        }
        let seg = db
            .con
            .query_row("SELECT max(seg) + 1 FROM segs", [], |r| r.get(0))
            .map_err(e)?;
        Ok(Writer { db, rows: vec![], seg, known, bare })
    }

    fn put(&mut self, p: &Parsed, report: &mut Report) -> Res<()> {
        let Parsed { rec, keys, side, depth } = p;
        let depth = *depth;
        if let Some(k) = &mut self.known {
            let id = |n: &str, db: &Db| db.names.get(n).copied();
            let key = (same_key(rec), id(&rec.first, self.db), id(&rec.second, self.db));
            if let (s, Some(a), Some(b)) = key {
                if !rec.moves.is_empty() && k.contains(&(s, a, b)) {
                    report.doubles += 1;
                    return Ok(());
                }
            }
        }
        // A small import goes to segment 0; it is known only at the end.
        let id = self.db.insert(None, rec, self.seg, depth)?;
        if let Some(k) = &mut self.known {
            k.insert((same_key(rec), self.db.names[&rec.first], self.db.names[&rec.second]));
        }
        if rec.tag("CutAt").is_some() {
            report.cut += 1;
        }
        report.added += 1;
        let ply = |i: usize| (*side as usize + i) as u8 & 1;
        // The side is known without the board except in the mancala games.
        let sides = rec.rules().is_mancala().then(|| rec.states().map(|s| s.iter().map(|s| s.side).collect::<Vec<_>>()));
        for (i, &h) in keys.iter().enumerate().take(depth as usize) {
            let m = rec.moves.get(i).map_or(0, |t| self.db.moves[t]);
            let side = match &sides {
                Some(Ok(v)) => v[i],
                _ => ply(i),
            };
            self.rows.push(Row { h, g: id as u32, ply: i as u16, m, x: pack(rec, side) as u32 });
        }
        if self.rows.len() >= CHUNK {
            self.flush()?;
        }
        Ok(())
    }

    fn flush(&mut self) -> Res<()> {
        put_rows(&self.db.con, self.seg, &mut self.rows)?;
        self.seg += 1;
        Ok(())
    }

    fn finish(&mut self) -> Res<()> {
        if self.rows.len() < 100_000 {
            self.db
                .con
                .execute("UPDATE games SET seg = 0 WHERE seg = ?", [self.seg])
                .map_err(e)?;
            self.seg = 0;
        }
        self.flush()?;
        if self.bare {
            self.db.indexes(true)?;
        }
        Ok(())
    }
}

fn put_rows(con: &Connection, seg: i64, rows: &mut Vec<Row>) -> Res<()> {
    if rows.is_empty() {
        return Ok(());
    }
    rows.sort_unstable_by_key(|r| (r.h, r.g, r.ply));
    let mut q = con.prepare_cached("INSERT INTO pos VALUES (?, ?, ?, ?, ?, ?)").map_err(e)?;
    for r in rows.iter() {
        q.execute(params![seg, r.h as i64, r.g, r.ply, r.m, r.x]).map_err(e)?;
    }
    con.execute(
        "INSERT INTO segs VALUES (?1, ?2) ON CONFLICT (seg) DO UPDATE SET rows = rows + ?2",
        params![seg, rows.len() as i64],
    )
    .map_err(e)?;
    rows.clear();
    Ok(())
}

// --------------------------------------------------------- reading files

/// A game ready to be stored: the keys of its first `depth` positions.
struct Parsed {
    rec: Record,
    keys: Vec<u64>,
    side: u8,
    depth: u32,
}

fn read_one(
    text: &str,
    format: Format,
    game: &'static Game,
    partial: bool,
    depth: u32,
) -> Result<Parsed, records::Refused> {
    let mut keys = vec![];
    let mut side = 0;
    let mut book_hit = None;
    let chess = game.id == "chess";
    let mut rec = records::read(text, format, Some(game), partial, &mut |i, s, _| {
        if i == 0 {
            side = s.side;
        }
        if i < depth as usize {
            keys.push(s.key());
            if chess && i <= BOOK_PLIES {
                if let Some(o) = opening_of(keys[i]) {
                    book_hit = Some(o);
                }
            }
        }
    })?;
    if let Some((eco, name)) = book_hit.filter(|_| rec.start.is_none()) {
        if rec.eco.is_empty() {
            rec.eco = eco.into();
        }
        if rec.opening.is_empty() {
            rec.opening = name.into();
        }
    }
    Ok(Parsed { rec, keys, side, depth })
}

/// Record files under `p`; `asked`: the file was named itself.
fn collect_files(p: &Path, out: &mut Vec<PathBuf>, asked: bool) -> Res<()> {
    if p.is_dir() {
        let mut list: Vec<PathBuf> =
            std::fs::read_dir(p).map_err(e)?.filter_map(|x| Some(x.ok()?.path())).collect();
        list.sort();
        for f in list {
            collect_files(&f, out, false)?;
        }
        return Ok(());
    }
    if !p.exists() {
        return Err(format!("{} is not there", p.display()));
    }
    let name = p.file_name().map(|n| n.to_string_lossy().to_lowercase()).unwrap_or_default();
    let inner = name.trim_end_matches(".zst").trim_end_matches(".gz");
    let known = name.ends_with(".zip")
        || is_tar(&name)
        || inner.rsplit_once('.').is_some_and(|(_, x)| Format::of_ext(x).is_some());
    if asked || known {
        out.push(p.into());
    }
    Ok(())
}

fn is_tar(name: &str) -> bool {
    [".tar", ".tgz", ".tar.gz"].iter().any(|x| name.ends_with(x))
}

/// The files of a tar archive, one after the other. A name longer than the
/// header has room for stands in an entry of its own before the file (GNU
/// "L", pax "x").
fn read_tar(mut r: Box<dyn Read>, game: &'static Game, f: &mut dyn FnMut(String, Format) -> bool) -> Res<()> {
    let mut h = [0u8; 512];
    let mut long: Option<String> = None;
    loop {
        if r.read_exact(&mut h).is_err() || h.iter().all(|&b| b == 0) {
            return Ok(());
        }
        let text = |b: &[u8]| String::from_utf8_lossy(b).trim_end_matches('\0').trim().to_string();
        let size = u64::from_str_radix(&text(&h[124..136]), 8).map_err(|_| "the tar archive is damaged")?;
        let name = long.take().unwrap_or_else(|| text(&h[..100])).to_lowercase();
        let pad = (512 - size % 512) % 512;
        let mut go_on = true;
        let mut part = r.by_ref().take(size);
        match h[156] {
            b'L' if size < 65536 => {
                let mut b = vec![];
                part.read_to_end(&mut b).map_err(e)?;
                long = Some(text(&b));
            }
            b'x' if size < 65536 => {
                let mut b = vec![];
                part.read_to_end(&mut b).map_err(e)?;
                // Lines of "<length> <key>=<value>".
                long = String::from_utf8_lossy(&b)
                    .lines()
                    .find_map(|l| l.split_once(" path=").map(|x| x.1.to_string()));
            }
            b'0' | 0 => {
                let last = name.rsplit('/').next().unwrap_or("").to_string();
                let ours = last.rsplit_once('.').is_some_and(|(_, x)| Format::of_ext(x).is_some());
                if ours && !last.starts_with("._") {
                    go_on = read_stream(Box::new(&mut part), &last, game, f)?;
                }
            }
            _ => {}
        }
        if !go_on {
            return Ok(());
        }
        std::io::copy(&mut part, &mut std::io::sink()).map_err(e)?;
        std::io::copy(&mut r.by_ref().take(pad), &mut std::io::sink()).map_err(e)?;
    }
}

fn read_file(p: &Path, game: &'static Game, f: &mut dyn FnMut(String, Format) -> bool) -> Res<()> {
    let file = std::fs::File::open(p).map_err(e)?;
    let name = p.file_name().map(|n| n.to_string_lossy().to_lowercase()).unwrap_or_default();
    if name.ends_with(".zip") {
        let mut z = zip::ZipArchive::new(file).map_err(e)?;
        for i in 0..z.len() {
            let entry = z.by_index(i).map_err(e)?;
            let n = entry.name().map_err(e)?.to_lowercase();
            if entry.is_dir() || n.rsplit_once('.').and_then(|(_, x)| Format::of_ext(x)).is_none() {
                continue;
            }
            if !read_stream(Box::new(entry), &n, game, f)? {
                break;
            }
        }
        return Ok(());
    }
    if is_tar(&name) {
        let r: Box<dyn Read> = if name.ends_with(".tar") {
            Box::new(std::io::BufReader::new(file))
        } else {
            Box::new(flate2::read::MultiGzDecoder::new(std::io::BufReader::new(file)))
        };
        return read_tar(r, game, f);
    }
    if let Some(n) = name.strip_suffix(".zst") {
        let r = ruzstd::StreamingDecoder::new(std::io::BufReader::new(file)).map_err(e)?;
        return read_stream(Box::new(r), n, game, f).map(|_| ());
    }
    if let Some(n) = name.strip_suffix(".gz") {
        return read_stream(Box::new(flate2::read::MultiGzDecoder::new(file)), n, game, f).map(|_| ());
    }
    read_stream(Box::new(file), &name, game, f).map(|_| ())
}

fn read_stream(
    r: Box<dyn Read + '_>,
    name: &str,
    game: &'static Game,
    f: &mut dyn FnMut(String, Format) -> bool,
) -> Res<bool> {
    let mut b = std::io::BufReader::with_capacity(1 << 18, r);
    let ext = name.rsplit_once('.').and_then(|(_, x)| Format::of_ext(x));
    let format = match ext {
        Some(x) => x,
        None => {
            let mut head = vec![];
            std::io::BufRead::fill_buf(&mut b).map_err(e)?.take(4096).read_to_end(&mut head).map_err(e)?;
            let _ = game;
            Format::sniff(&head)
        }
    };
    let mut go_on = true;
    records::split(&mut b, format, &mut |t| {
        go_on = f(t, format);
        go_on
    })
    .map_err(e)?;
    Ok(go_on)
}

/// The game the first record of a file is of, for a database made for it.
pub fn game_of_file(p: &Path) -> Option<&'static Game> {
    let mut list = vec![];
    collect_files(p, &mut list, true).ok()?;
    let mut out = None;
    for f in &list {
        let pdn = f.to_string_lossy().to_lowercase().contains(".pdn");
        let _ = read_file(f, &crate::rules::GAMES[0], &mut |t, format| {
            out = records::game_of(&t, format).filter(|g| !pdn || g.id != "chess");
            false
        });
        if out.is_some() {
            break;
        }
    }
    // A PDN without a GameType does not say which draughts it is.
    out
}

// ----------------------------------------------------------------- json

pub fn record_json(r: &Record) -> Value {
    json!({
        "rules": r.rules().id(), "first": r.first, "second": r.second,
        "firstElo": r.elo[0], "secondElo": r.elo[1], "event": r.event, "date": r.date,
        "result": r.result_text(), "eco": r.eco, "opening": r.opening,
        "tags": r.tags.iter().map(|(k, v)| (k.clone(), json!(v))).collect::<serde_json::Map<_, _>>(),
        "start": r.start, "moves": r.moves, "notes": r.notes,
    })
}

pub fn json_record(v: &Value) -> Option<Record> {
    let t = |k: &str| v[k].as_str().unwrap_or("").to_string();
    Some(Record {
        rules: Rules::from_id(v["rules"].as_str()?)? as u8,
        first: t("first"),
        second: t("second"),
        elo: [v["firstElo"].as_u64().unwrap_or(0) as u16, v["secondElo"].as_u64().unwrap_or(0) as u16],
        event: t("event"),
        date: t("date"),
        result: match v["result"].as_str()? {
            "1-0" => 1,
            "0-1" => 2,
            "1/2-1/2" => 3,
            _ => 0,
        },
        eco: t("eco"),
        opening: t("opening"),
        tags: v["tags"]
            .as_object()
            .map(|m| m.iter().map(|(k, v)| (k.clone(), v.as_str().unwrap_or("").into())).collect())
            .unwrap_or_default(),
        start: v["start"].as_str().map(String::from),
        moves: v["moves"].as_array()?.iter().map(|m| m.as_str().unwrap_or("").into()).collect(),
        notes: v["notes"].as_str().map(String::from),
    })
}

/// "2026.12.27", in UTC.
pub fn today() -> String {
    let days = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0, |d| d.as_secs() / 86400) as i64;
    let z = days + 719_468;
    let era = z / 146_097;
    let doe = z % 146_097;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    format!("{:04}.{m:02}.{d:02}", yoe + era * 400 + i64::from(m <= 2))
}

// The commands, as text for people and as JSON for programs: the command
// line and `bc-db serve` run the same ones.

use crate::records::{self, Format, Record};
use crate::rules::{Game, Rules, State, GAMES};
use crate::store::{self, result_text, Branch, Db, Filter, ImportOptions, Line, Report, Res, Sort, EXT};
use crate::{board, position};
use serde_json::{json, Value};
use std::collections::{HashMap, HashSet};
use std::io::{IsTerminal, Write};
use std::path::{Path, PathBuf};
use std::process::ExitCode;

pub const HELP: &str = "\
bc-db - the game databases of BoardCraft, for 18 games

Databases
  bc-db games                          the games and their rule sets
  bc-db list                           your databases
  bc-db create DB --game GAME          a new, empty one
  bc-db import DB FILE...              PGN, PDN, SGF, KIF, CSA, USI, PSQ files,
                                       folders, .zst .gz .zip .tgz (DB is made if new)
  bc-db export DB FILE [filters]       write games to a file (- : the terminal)
  bc-db copy DB TO [filters]           copy games to another database
  bc-db merge DB FROM...               take in all games of other databases
  bc-db backup DB FILE | title DB NAME | remove DB --yes
  bc-db check DB | compact DB | reindex DB [--depth PLIES | --all]

Games
  bc-db ls DB [filters]                list games
  bc-db search DB filters              the same, with totals and the time
  bc-db show DB ID [--at PLY] [--record]
                                       one game: its board after a move, or
                                       the whole record
  bc-db tree DB [--moves \"...\"] [filters]
                                       what was played from a position and who won
  bc-db board [--rules RULES] [--position \"FEN\"] [--moves \"...\"] [--legal]
                                       a position on its board; needs no database
  bc-db stats DB [filters]             results, years, ratings, openings
  bc-db players DB [NAME]              players and their results
  bc-db player DB NAME                 one player: colours, opponents, openings
  bc-db add DB --moves \"...\" [--first NAME] [--second NAME] [--result 1-0] ...
  bc-db edit DB ID [--first NAME] [--result 0-1] [--tag Site=Paris] ...
  bc-db delete DB ID... | delete DB filters --yes
  bc-db trash DB [--empty] | restore DB [ID...]
  bc-db dedupe DB [--loose] [--yes]    find (and delete) doubles
  bc-db rename DB \"OLD\" \"NEW\"          a player, event or opening in every game

Filters
  --player NAME [--against NAME] [--won | --lost | --drew]
  --first NAME  --second NAME          or the side: --white, --black, --sente...
  --result 1-0|0-1|draw|decisive       --event TEXT   --opening TEXT
  --eco B90 | B80-B99                  --from 2020    --to 2024.06
  --elo 2500 [--both]  --elo-max 2700  --plies 10-80  --rules atomic
  --moves \"e4 c5 Nf3\" [--exact]        --position \"FEN, SFEN or code\"  [--deep]
  --text WORDS  --tag Site=Paris       --notes        --id 1,2,3
  --sort date|first|second|elo|event|opening|result|length|id  [--up | --down]
  --limit N  --page N

  --json    the answer as JSON         --dir FOLDER   another databases folder
  bc-db serve                          JSON questions on standard input
https://boardcraft.me/engines/";

/// The answer to a command.
pub struct Out {
    pub text: String,
    pub json: Value,
}

fn out(text: impl Into<String>, json: Value) -> Res<Out> {
    Ok(Out { text: text.into(), json })
}

pub struct Ctx {
    pub dir: PathBuf,
    open: HashMap<PathBuf, Db>,
    pub color: bool,
    /// Called while a long import runs.
    pub progress: Option<Box<dyn FnMut(&Report)>>,
}

/// Options that take a value; every other `--word` is a flag.
const VALUED: [&str; 41] = [
    "game", "title", "depth", "limit", "page", "at", "moves", "position", "player", "against", "first", "second",
    "white", "black", "red", "cho", "han", "sente", "gote", "attackers", "defenders", "geese", "fox", "result",
    "event", "opening", "eco", "from", "to", "elo", "elo-max", "plies", "rules", "text", "tag", "id", "sort", "date",
    "first-elo", "second-elo", "dir",
];

const FLAGS: [&str; 24] = [
    "legal",
    "json", "yes", "all", "both", "won", "lost", "drew", "exact", "deep", "notes", "up", "down", "record", "empty",
    "loose", "no-doubles", "partial", "count", "positions", "help", "board", "raw", "no-color",
];

#[derive(Default)]
struct Args {
    words: Vec<String>,
    opts: Vec<(String, String)>,
}

impl Args {
    fn parse(args: &[String]) -> Res<Args> {
        let mut a = Args::default();
        let mut i = 0;
        while i < args.len() {
            let t = &args[i];
            i += 1;
            let Some(k) = t.strip_prefix("--").filter(|k| !k.is_empty()) else {
                a.words.push(t.clone());
                continue;
            };
            if let Some((k, v)) = k.split_once('=').filter(|(k, _)| VALUED.contains(k)) {
                a.opts.push((k.into(), v.into()));
            } else if VALUED.contains(&k) {
                let v = args.get(i).ok_or_else(|| format!("--{k} needs a value"))?;
                a.opts.push((k.into(), v.clone()));
                i += 1;
            } else if FLAGS.contains(&k) {
                a.opts.push((k.into(), String::new()));
            } else {
                return Err(format!("unknown option --{k} (see: bc-db help)"));
            }
        }
        Ok(a)
    }

    fn get(&self, k: &str) -> Option<&str> {
        self.opts.iter().rev().find(|o| o.0 == k).map(|o| o.1.as_str())
    }

    fn has(&self, k: &str) -> bool {
        self.get(k).is_some()
    }

    fn num<T: std::str::FromStr>(&self, k: &str) -> Res<Option<T>> {
        match self.get(k) {
            None => Ok(None),
            Some(v) => v.parse().map(Some).map_err(|_| format!("--{k}: {v} is not a number")),
        }
    }

    fn word(&self, i: usize, what: &str) -> Res<&str> {
        self.words.get(i).map(String::as_str).ok_or_else(|| format!("{what} is missing (see: bc-db help)"))
    }

    /// The value for the first or second player, by any of its names.
    fn side(&self, g: &Game, i: usize) -> Option<&str> {
        let (a, b) = g.sides;
        let name = if i == 0 { a } else { b }.to_lowercase();
        self.get(if i == 0 { "first" } else { "second" }).or_else(|| self.get(&name))
    }

    fn check_sides(&self, g: &Game) -> Res<()> {
        let (a, b) = (g.sides.0.to_lowercase(), g.sides.1.to_lowercase());
        for (k, _) in &self.opts {
            let side = ["white", "black", "red", "cho", "han", "sente", "gote", "attackers", "defenders", "geese", "fox"]
                .contains(&k.as_str());
            if side && *k != a && *k != b {
                return Err(format!("the players of {} are --{a} and --{b}", g.name));
            }
        }
        Ok(())
    }
}

fn num(n: u64) -> String {
    let s = n.to_string();
    let mut o = String::new();
    for (i, c) in s.chars().enumerate() {
        if i > 0 && (s.len() - i) % 3 == 0 {
            o.push(',');
        }
        o.push(c);
    }
    o
}

fn plural(n: u64, one: &str) -> String {
    format!("{} {one}{}", num(n), if n == 1 { "" } else { "s" })
}

fn size(b: u64) -> String {
    match b {
        0..=1_048_575 => format!("{:.0} KB", b as f64 / 1024.0),
        1_048_576..=1_073_741_823 => format!("{:.1} MB", b as f64 / 1_048_576.0),
        _ => format!("{:.2} GB", b as f64 / 1_073_741_824.0),
    }
}

/// Columns a character takes in a terminal.
fn wide(c: char) -> usize {
    match c as u32 {
        0x300..=0x36f => 0,
        0x1100..=0x115f | 0x2e80..=0xa4cf | 0xac00..=0xd7a3 | 0xf900..=0xfaff | 0xfe30..=0xfe6f
        | 0xff00..=0xff60 | 0xffe0..=0xffe6 | 0x20000..=0x3fffd => 2,
        _ => 1,
    }
}

fn width(t: &str) -> usize {
    t.chars().map(wide).sum()
}

/// `t` in exactly `w` columns.
fn pad(t: &str, w: usize) -> String {
    let mut o = String::new();
    let mut n = 0;
    let full = width(t);
    for c in t.chars() {
        let k = wide(c);
        if full > w && n + k > w - 1 {
            o.push('…');
            n += 1;
            break;
        }
        o.push(c);
        n += k;
    }
    o + &" ".repeat(w.saturating_sub(n))
}

/// A table with columns as wide as their longest cell, `max` at most;
/// a column whose title starts with '>' is aligned to the right.
fn table(ctx: &Ctx, head: &[(&str, usize)], rows: &[Vec<String>]) -> String {
    let used: Vec<bool> = (0..head.len()).map(|i| rows.is_empty() || rows.iter().any(|r| !r[i].is_empty())).collect();
    let w: Vec<usize> = head
        .iter()
        .enumerate()
        .map(|(i, (t, max))| {
            let cells = rows.iter().map(|r| width(&r[i])).max().unwrap_or(0);
            cells.min(*max).max(width(t.trim_start_matches('>')))
        })
        .collect();
    let line = |cells: Vec<&str>| {
        let mut o = String::new();
        for (i, c) in cells.into_iter().enumerate().filter(|(i, _)| used[*i]) {
            if head[i].0.starts_with('>') {
                o += &" ".repeat(w[i].saturating_sub(width(c)));
                o += c;
            } else {
                o += &pad(c, w[i]);
            }
            o += "  ";
        }
        o.truncate(o.trim_end().len());
        o + "\n"
    };
    let mut o = ctx.bold(line(head.iter().map(|h| h.0.trim_start_matches('>')).collect()).trim_end()) + "\n";
    for r in rows {
        o += &line(r.iter().map(String::as_str).collect());
    }
    o
}

fn percent(n: u64, of: u64) -> String {
    if of == 0 { "-".into() } else { format!("{:.1}%", 100.0 * n as f64 / of as f64) }
}

impl Ctx {
    pub fn new(dir: Option<PathBuf>) -> Ctx {
        Ctx { dir: dir.unwrap_or_else(store::default_dir), open: HashMap::new(), color: false, progress: None }
    }

    fn bold(&self, t: &str) -> String {
        if self.color { format!("\x1b[1m{t}\x1b[0m") } else { t.into() }
    }

    fn dim(&self, t: &str) -> String {
        if self.color { format!("\x1b[2m{t}\x1b[0m") } else { t.into() }
    }

    /// First wins, draws and second wins as a bar of `w` places.
    fn bar(&self, r: &[u64; 4], w: usize) -> String {
        let n = r[1] + r[2] + r[3];
        if n == 0 {
            return " ".repeat(w);
        }
        let a = (r[1] as f64 / n as f64 * w as f64).round() as usize;
        let c = ((r[2] as f64 / n as f64 * w as f64).round() as usize).min(w - a);
        let d = w - a - c;
        if self.color {
            format!(
                "\x1b[97m{}\x1b[90m{}\x1b[38;5;238m{}\x1b[0m",
                "█".repeat(a),
                "█".repeat(d),
                "█".repeat(c)
            )
        } else {
            format!("{}{}{}", "█".repeat(a), "▒".repeat(d), "░".repeat(c))
        }
    }

    fn path_of(&self, name: &str) -> PathBuf {
        if name.contains(['/', '\\']) || name.ends_with(&format!(".{EXT}")) {
            return PathBuf::from(name);
        }
        let slug: String = name
            .trim()
            .chars()
            .map(|c| if c.is_alphanumeric() || matches!(c, '.' | '_' | '-') { c } else { '-' })
            .collect();
        let p = self.dir.join(format!("{slug}.{EXT}"));
        if !p.exists() {
            // Small and capital letters are the same.
            if let Some(x) = self.files().into_iter().find(|f| {
                f.file_stem().is_some_and(|s| s.to_string_lossy().to_lowercase() == slug.to_lowercase())
            }) {
                return x;
            }
        }
        p
    }

    fn files(&self) -> Vec<PathBuf> {
        let mut v: Vec<PathBuf> = std::fs::read_dir(&self.dir)
            .map(|d| {
                d.filter_map(|x| Some(x.ok()?.path())).filter(|p| p.extension().is_some_and(|x| x == EXT)).collect()
            })
            .unwrap_or_default();
        v.sort();
        v
    }

    fn db(&mut self, name: &str) -> Res<&mut Db> {
        let p = self.path_of(name);
        if !p.exists() {
            self.open.remove(&p);
            return Err(format!("no database '{name}' (see: bc-db list)"));
        }
        if !self.open.contains_key(&p) {
            let db = Db::open(&p)?;
            self.open.insert(p.clone(), db);
        }
        let db = self.open.get_mut(&p).unwrap();
        db.refresh()?;
        Ok(db)
    }

    /// Two databases at once.
    fn pair(&mut self, a: &str, b: &str) -> Res<(Db, PathBuf, Db, PathBuf)> {
        let (pa, pb) = (self.path_of(a), self.path_of(b));
        if pa == pb {
            return Err("that is the same database twice".into());
        }
        self.db(a)?;
        self.db(b)?;
        Ok((self.open.remove(&pa).unwrap(), pa, self.open.remove(&pb).unwrap(), pb))
    }

    pub fn run(&mut self, args: &[String]) -> Res<Out> {
        let a = Args::parse(args.get(1..).unwrap_or(&[]))?;
        if let Some(d) = a.get("dir") {
            self.dir = d.into();
        }
        if a.has("help") {
            return out(HELP, json!({ "help": HELP }));
        }
        match args.first().map(String::as_str).unwrap_or("help") {
            "help" | "-h" | "--help" => out(HELP, json!({ "help": HELP })),
            "-V" | "--version" | "version" => {
                let v = env!("CARGO_PKG_VERSION");
                out(format!("bc-db {v}"), json!({ "version": v }))
            }
            "games" => self.games(),
            "list" | "databases" => self.list(),
            "dir" => out(self.dir.display().to_string(), json!({ "dir": self.dir })),
            "create" | "new" => self.create(&a),
            "import" => self.import(&a),
            "export" => self.export(&a),
            "copy" => self.copy(&a),
            "merge" => self.merge(&a),
            "backup" => self.backup(&a),
            "title" => self.title(&a),
            "remove" | "rm" => self.remove(&a),
            "check" => self.check(&a),
            "compact" => self.compact(&a),
            "reindex" => self.reindex(&a),
            "ls" => self.ls(&a, false),
            "search" | "find" => self.ls(&a, true),
            "show" => self.show(&a),
            "tree" => self.tree(&a),
            "board" | "position" => self.board(&a),
            "stats" => self.stats(&a),
            "players" => self.players(&a),
            "player" => self.player(&a),
            "add" => self.add(&a),
            "edit" => self.edit(&a),
            "delete" => self.delete(&a),
            "trash" => self.trash(&a),
            "restore" => self.restore(&a),
            "dedupe" | "doubles" => self.dedupe(&a),
            "rename" => self.rename(&a),
            x => Err(format!("unknown command: {x} (see: bc-db help)")),
        }
    }

    // --------------------------------------------------- databases

    fn games(&self) -> Res<Out> {
        let rows: Vec<Vec<String>> = GAMES
            .iter()
            .map(|g| {
                let r: Vec<&str> = g.rules.iter().map(|r| r.id()).collect();
                let rules = if r.len() > 1 { r.join(", ") } else { String::new() };
                vec![g.id.into(), g.name.into(), format!("{} / {}", g.sides.0, g.sides.1), g.ext.to_uppercase(), rules]
            })
            .collect();
        let t = table(self, &[("GAME", 20), ("NAME", 24), ("PLAYERS", 24), ("FILES", 5), ("RULES (--rules)", 90)], &rows);
        let j: Vec<Value> = GAMES
            .iter()
            .map(|g| {
                json!({ "id": g.id, "name": g.name, "first": g.sides.0, "second": g.sides.1, "ext": g.ext,
                        "rules": g.rules.iter().map(|r| r.id()).collect::<Vec<_>>() })
            })
            .collect();
        out(t, json!({ "games": j }))
    }

    fn list(&mut self) -> Res<Out> {
        let mut rows = vec![];
        let mut j = vec![];
        for f in self.files() {
            let name = f.file_stem().map(|s| s.to_string_lossy().into_owned()).unwrap_or_default();
            let bytes = std::fs::metadata(&f).map_or(0, |m| m.len());
            match self.db(&f.to_string_lossy()) {
                Ok(db) => {
                    let (n, title, g, full, main) = (db.count(), db.title(), db.game, db.complete(), db.main_rules());
                    rows.push(vec![
                        name.clone(),
                        g.name.into(),
                        num(n),
                        size(bytes),
                        if title == name { String::new() } else { title.clone() },
                    ]);
                    j.push(json!({ "name": name, "title": title, "game": g.id, "rules": main, "games": n, "bytes": bytes,
                                   "path": f, "complete": full, "created": db.meta("created") }));
                }
                Err(x) => {
                    rows.push(vec![name.clone(), "?".into(), "-".into(), size(bytes), x.clone()]);
                    j.push(json!({ "name": name, "path": f, "bytes": bytes, "error": x }));
                }
            }
        }
        let t = if rows.is_empty() {
            format!("No databases in {}\nMake one: bc-db import my-games games.pgn", self.dir.display())
        } else {
            table(self, &[("DB", 40), ("GAME", 24), (">GAMES", 14), (">SIZE", 10), ("TITLE", 50)], &rows)
        };
        out(t, json!({ "dir": self.dir, "databases": j }))
    }

    fn game_arg(&self, a: &Args) -> Res<Option<&'static Game>> {
        match a.get("game") {
            None => Ok(None),
            Some(g) => Game::by_id(g)
                .or_else(|| Rules::from_id(g).map(Rules::game))
                .map(Some)
                .ok_or_else(|| format!("no game called '{g}' (see: bc-db games)")),
        }
    }

    fn create(&mut self, a: &Args) -> Res<Out> {
        let name = a.word(0, "the name of the database")?;
        let g = self.game_arg(a)?.ok_or("which game? --game chess (see: bc-db games)")?;
        let p = self.path_of(name);
        let title = a.get("title").unwrap_or(if name.contains(['/', '\\']) { "" } else { name });
        let db = Db::create(&p, g, title)?;
        self.open.insert(p.clone(), db);
        out(format!("{name}: a new database of {}", g.name), json!({ "name": name, "game": g.id, "path": p }))
    }

    fn import(&mut self, a: &Args) -> Res<Out> {
        let name = a.word(0, "the name of the database")?;
        let files: Vec<PathBuf> = a.words[1..].iter().map(PathBuf::from).collect();
        if files.is_empty() {
            return Err("which files? bc-db import DB FILE...".into());
        }
        if let Some(f) = files.iter().find(|f| !f.exists()) {
            return Err(format!("{} is not there", f.display()));
        }
        let p = self.path_of(name);
        let made = !p.exists();
        if made {
            let g = match self.game_arg(a)? {
                Some(g) => g,
                None => store::game_of_file(&files[0]).ok_or("the file does not say which game it is: --game (see: bc-db games)")?,
            };
            let title = a.get("title").unwrap_or(name);
            let db = Db::create(&p, g, title)?;
            self.open.insert(p.clone(), db);
        }
        let o = ImportOptions {
            partial: a.has("partial"),
            no_doubles: a.has("no-doubles"),
            depth: if a.has("all") { Some(u32::MAX) } else { a.num("depth")? },
            limit: a.num("limit")?,
        };
        let mut progress = self.progress.take();
        let db = self.db(name)?;
        let r = db.import(&files, &o, &mut |r| {
            if let Some(p) = &mut progress {
                p(r);
            }
        });
        let g = db.game;
        let total = db.count();
        self.progress = progress;
        let r = match r {
            Ok(r) if !(made && r.added == 0) => r,
            x => {
                // Nothing came of it: no empty database is left behind.
                if made {
                    self.open.remove(&p);
                    erase(&p);
                }
                match x {
                    Err(x) => return Err(x),
                    Ok(r) => {
                        let why = r.reasons.first().cloned().unwrap_or_else(|| {
                            if r.other_game > 0 { "they are of another game".into() } else { "no games found".into() }
                        });
                        return Err(format!("nothing imported: {why}"));
                    }
                }
            }
        };
        let mut t = format!(
            "{name} ({}): {} added in {:.1} s ({} a second), {} now\n",
            g.name,
            plural(r.added, "game"),
            r.seconds,
            num((r.added as f64 / r.seconds.max(0.001)) as u64),
            num(total)
        );
        for (n, what) in [
            (r.doubles, "there already"),
            (r.other_game, "of another game"),
            (r.cut, "kept up to a move that cannot be played"),
            (r.refused, "not taken"),
        ] {
            if n > 0 {
                t += &format!("  {} {what}\n", num(n));
            }
        }
        for x in r.reasons.iter().take(5) {
            t += &format!("    {x}\n");
        }
        let mut j = r.json();
        j["name"] = json!(name);
        j["game"] = json!(g.id);
        j["games"] = json!(total);
        out(t.trim_end(), j)
    }

    fn export(&mut self, a: &Args) -> Res<Out> {
        let to = a.word(1, "the file to write")?.to_string();
        let db = self.db(a.word(0, "the database")?)?;
        let f = filter(db, a)?;
        let (sort, down) = sort_of(a, Sort::Id, false)?;
        let ids = db.find(&f, sort, down, a.num("limit")?.unwrap_or(u64::MAX), 0)?;
        let jsonl = to.ends_with(".jsonl");
        let mut text = String::new();
        let mut file = match to.as_str() {
            "-" => None,
            p => Some(std::io::BufWriter::new(std::fs::File::create(p).map_err(|x| format!("{p}: {x}"))?)),
        };
        for (i, &id) in ids.iter().enumerate() {
            let rec = db.get(id)?;
            let t = if jsonl {
                store::record_json(&rec).to_string() + "\n"
            } else {
                let sep = if i > 0 { records::separator(rec.rules()) } else { "" };
                sep.to_string() + &records::write(&rec)?
            };
            match &mut file {
                Some(w) => w.write_all(t.as_bytes()).map_err(|x| x.to_string())?,
                None => text += &t,
            }
        }
        if let Some(mut w) = file {
            w.flush().map_err(|x| x.to_string())?;
            return out(
                format!("{} written to {to}", plural(ids.len() as u64, "game")),
                json!({ "games": ids.len(), "file": to }),
            );
        }
        let j = json!({ "games": ids.len(), "text": text });
        out(text.trim_end(), j)
    }

    fn copy(&mut self, a: &Args) -> Res<Out> {
        let (from, to) = (a.word(0, "the database")?, a.word(1, "the database to copy to")?);
        let g = self.db(from)?.game;
        let p = self.path_of(to);
        if !p.exists() {
            let db = Db::create(&p, g, to)?;
            self.open.insert(p, db);
        }
        let (src, ps, mut dst, pd) = self.pair(from, to)?;
        let r = (|| {
            let f = filter(&src, a)?;
            let ids = src.find(&f, Sort::Id, false, a.num("limit")?.unwrap_or(u64::MAX), 0)?;
            dst.copy_from(&src, Some(&ids), a.has("no-doubles"))
        })();
        let total = dst.count();
        self.open.insert(ps, src);
        self.open.insert(pd, dst);
        let r = r?;
        let mut t = format!("{} copied to {to}, {} now", plural(r.added, "game"), num(total));
        if r.doubles > 0 {
            t += &format!(" ({} were there already)", num(r.doubles));
        }
        out(t, r.json())
    }

    fn merge(&mut self, a: &Args) -> Res<Out> {
        let to = a.word(0, "the database")?;
        a.word(1, "the database to take in")?;
        let mut t = String::new();
        let mut j = vec![];
        for from in &a.words[1..] {
            let (src, ps, mut dst, pd) = self.pair(from, to)?;
            // Games that are there already do not come twice.
            let r = dst.copy_from(&src, None, true);
            self.open.insert(ps, src);
            self.open.insert(pd, dst);
            let r = r?;
            t += &format!("{from}: {} added, {} were there already\n", plural(r.added, "game"), num(r.doubles));
            j.push(r.json());
        }
        let n = self.db(to)?.count();
        t += &format!("{to} has {} now", plural(n, "game"));
        out(t, json!({ "games": n, "from": j }))
    }

    fn backup(&mut self, a: &Args) -> Res<Out> {
        let to = PathBuf::from(a.word(1, "the file to write")?);
        self.db(a.word(0, "the database")?)?.backup(&to)?;
        let b = std::fs::metadata(&to).map_or(0, |m| m.len());
        out(format!("saved to {} ({})", to.display(), size(b)), json!({ "file": to, "bytes": b }))
    }

    fn title(&mut self, a: &Args) -> Res<Out> {
        let t = a.word(1, "the title")?;
        self.db(a.word(0, "the database")?)?.set_meta("title", t)?;
        out(format!("called \"{t}\" now"), json!({ "title": t }))
    }

    fn remove(&mut self, a: &Args) -> Res<Out> {
        let name = a.word(0, "the database")?;
        let db = self.db(name)?;
        let n = db.count();
        if !a.has("yes") {
            return Err(format!("{name} has {}: add --yes to delete it for good", plural(n, "game")));
        }
        let p = self.path_of(name);
        self.open.remove(&p);
        erase(&p);
        if p.exists() {
            return Err(format!("{} cannot be deleted", p.display()));
        }
        out(format!("{name} deleted ({})", plural(n, "game")), json!({ "removed": name, "games": n }))
    }

    fn check(&mut self, a: &Args) -> Res<Out> {
        let (n, bad) = self.db(a.word(0, "the database")?)?.check()?;
        if bad.is_empty() {
            return out(format!("{} checked: all right", plural(n, "game")), json!({ "games": n, "problems": [] }));
        }
        out(format!("{}\nbc-db reindex mends the index", bad.join("\n")), json!({ "games": n, "problems": bad }))
    }

    fn compact(&mut self, a: &Args) -> Res<Out> {
        let name = a.word(0, "the database")?;
        let p = self.path_of(name);
        let len = || std::fs::metadata(&p).map_or(0, |m| m.len());
        self.db(name)?;
        let before = len();
        self.db(name)?.compact()?;
        out(format!("{} before, {} now", size(before), size(len())), json!({ "before": before, "bytes": len() }))
    }

    fn reindex(&mut self, a: &Args) -> Res<Out> {
        let d = if a.has("all") { Some(u32::MAX) } else { a.num("depth")? };
        let db = self.db(a.word(0, "the database")?)?;
        db.reindex(d)?;
        let full = db.complete();
        let t = if full { "every position is in the index" } else { "the first positions are in the index" };
        out(t, json!({ "complete": full }))
    }

    // ------------------------------------------------------- games

    fn ls(&mut self, a: &Args, search: bool) -> Res<Out> {
        let t = std::time::Instant::now();
        let limit: u64 = a.num("limit")?.unwrap_or(20);
        let page: u64 = a.num("page")?.unwrap_or(1).max(1);
        let db = self.db(a.word(0, "the database")?)?;
        let f = filter(db, a)?;
        if search && f.is_empty() {
            return Err("what to look for? --player, --moves, --position... (see: bc-db help)".into());
        }
        let (sort, down) = sort_of(a, if search { Sort::Date } else { Sort::Id }, search)?;
        let tally = db.tally(&f)?;
        let ids = if a.has("count") { vec![] } else { db.find(&f, sort, down, limit, (page - 1) * limit)? };
        let lines = db.lines(&ids)?;
        let ms = t.elapsed().as_secs_f64() * 1000.0;
        let total: u64 = tally.iter().sum();
        let partial = f.position.is_some() && !f.deep && !db.complete();
        let g = db.game;
        let j = json!({
            "game": g.id, "total": total, "page": page, "limit": limit,
            "first": tally[1], "draws": tally[3], "second": tally[2], "unknown": tally[0],
            "indexOnly": partial, "ms": (ms * 10.0).round() / 10.0,
            "games": lines.iter().map(Line::json).collect::<Vec<_>>(),
        });
        let mut o = String::new();
        if !lines.is_empty() {
            o += &self.lines(g, &lines);
        }
        if search || a.has("count") {
            o += &format!("\n{}  ", self.bold(&plural(total, "game")));
            if total > 0 {
                o += &format!(
                    "{} {}  draws {}  {} {}  ",
                    g.sides.0,
                    percent(tally[1], total),
                    percent(tally[3], total),
                    g.sides.1,
                    percent(tally[2], total)
                );
            }
            o += &self.dim(&format!("{ms:.1} ms"));
        } else if total > lines.len() as u64 {
            let pages = total.div_ceil(limit.max(1));
            o += &self.dim(&format!("\npage {page} of {} ({}): --page N, --limit N", num(pages), plural(total, "game")));
        } else if total == 0 {
            o += "no games";
        }
        if partial {
            o += &self.dim("\nonly the first moves of long games are in the index; --deep looks at every move");
        }
        out(o.trim_start_matches('\n'), j)
    }

    fn lines(&self, g: &Game, lines: &[Line]) -> String {
        let name = |n: &str, e: u16| if e > 0 { format!("{n} {e}") } else { n.to_string() };
        let rows: Vec<Vec<String>> = lines
            .iter()
            .map(|l| {
                let what = [
                    if g.rules.len() > 1 { l.rules.id() } else { "" },
                    &l.eco,
                    &l.opening,
                ];
                vec![
                    l.id.to_string(),
                    l.date.clone(),
                    name(&l.first, l.elo[0]),
                    if l.result == 3 { "½-½".into() } else { result_text(l.result).into() },
                    name(&l.second, l.elo[1]),
                    l.plies.div_ceil(2).to_string(),
                    l.event.clone(),
                    what.into_iter().filter(|x| !x.is_empty()).collect::<Vec<_>>().join(" "),
                    if l.notes { "*".into() } else { String::new() },
                ]
            })
            .collect();
        let (a, b) = (g.sides.0.to_uppercase(), g.sides.1.to_uppercase());
        let what = if g.rules.len() > 1 { "RULES" } else { "OPENING" };
        table(
            self,
            &[(">ID", 12), ("DATE", 10), (&a, 26), ("", 3), (&b, 26), (">MOVES", 6), ("EVENT", 28), (what, 44), ("NOTES", 5)],
            &rows,
        )
    }

    fn show(&mut self, a: &Args) -> Res<Out> {
        let id: i64 = a.word(1, "the number of the game")?.parse().map_err(|_| "the number of a game, please")?;
        let db = self.db(a.word(0, "the database")?)?;
        let rec = db.get(id)?;
        let line = db.lines(&[id])?.remove(0);
        let states = rec.states()?;
        let n = rec.moves.len();
        let at: usize = a.num::<usize>("at")?.unwrap_or(n).min(n);
        let s = &states[at];
        let mut j = store::record_json(&rec);
        j["id"] = json!(id);
        j["game"] = json!(db.game.id);
        j["at"] = json!(at);
        j["position"] = json!(position::fen(s));
        j["code"] = json!(position::code(s));
        if a.has("positions") {
            j["positions"] = json!(states.iter().map(position::fen).collect::<Vec<_>>());
            j["codes"] = json!(states.iter().map(position::code).collect::<Vec<_>>());
        }
        let text = records::write(&rec)?;
        j["record"] = json!(text);
        if a.has("record") || a.has("raw") {
            return out(text.trim_end(), j);
        }
        let g = db.game;
        let who = |i: usize, name: &str| {
            let e = if rec.elo[i] > 0 { format!(" ({})", rec.elo[i]) } else { String::new() };
            format!("{}{e}", if name.is_empty() { "?" } else { name })
        };
        let mut o = format!(
            "{}\n",
            self.bold(&format!("{} {} {}", who(0, &rec.first), rec.result_text(), who(1, &rec.second)))
        );
        let facts = [rec.event.as_str(), rec.tag("Site").unwrap_or(""), &rec.date, rec.rules().id()];
        o += &format!("{}\n", facts.iter().filter(|x| !x.is_empty()).cloned().collect::<Vec<_>>().join(", "));
        if !line.opening.is_empty() || !line.eco.is_empty() {
            o += &format!("{} {}\n", line.eco, line.opening);
        }
        o.push('\n');
        let last = (at > 0).then(|| states[at - 1].parse(&rec.moves[at - 1])).flatten();
        o += &board::draw(s, last.as_ref());
        o += &format!(
            "    {}, {}\n\n",
            if at == 0 { "the first position".to_string() } else { format!("after move {} of {n}: {}", at, rec.moves[at - 1]) },
            if at == n && rec.result != 0 {
                format!("result {}", rec.result_text())
            } else {
                format!("{} to move", if s.side == 0 { g.sides.0 } else { g.sides.1 })
            }
        );
        let mut w = 0;
        for (i, m) in rec.moves.iter().enumerate() {
            let m = if i + 1 == at { format!("[{m}]") } else { m.clone() };
            let t = if i % 2 == 0 { format!("{}. {m}", i / 2 + 1) } else { m };
            if w + t.len() + 1 > 78 {
                o.push('\n');
                w = 0;
            }
            if w > 0 {
                o.push(' ');
            }
            w += t.len() + 1;
            o += &t;
        }
        if let Some(x) = &rec.notes {
            o += &format!("\n\n{}\n{x}", self.bold("With notes"));
        }
        out(o, j)
    }

    /// A position and what can be played in it, without a database.
    fn board(&mut self, a: &Args) -> Res<Out> {
        let rules = match a.get("rules") {
            None => Rules::Chess,
            Some(r) => match Rules::from_id(r) {
                Some(r) => r,
                None => Game::by_id(r).ok_or_else(|| format!("no rules '{r}' (see: bc-db games)"))?.rules[0],
            },
        };
        let start = match a.get("position") {
            None => rules.initial(),
            Some(p) => position::read(rules, p)
                .ok_or_else(|| format!("that is not a position of {} (--rules says which rules)", rules.id()))?,
        };
        let begin = position::fen(&start);
        let (at, moves) = play(start, a.get("moves").unwrap_or(""))?;
        let g = rules.game();
        let mut j = json!({
            "game": g.id, "rules": rules.id(), "start": begin, "moves": moves,
            "position": position::fen(&at), "code": position::code(&at), "side": at.side,
            "check": at.in_check(), "over": at.over() || at.legal().is_empty(),
        });
        if a.has("legal") {
            j["legal"] = legal_json(&at);
        }
        let mut o = board::draw(&at, None);
        o += &format!("    {} to move\n\n    {}", if at.side == 0 { g.sides.0 } else { g.sides.1 }, position::fen(&at));
        if a.has("legal") {
            let l: Vec<String> = at.legal().iter().map(|m| at.text(m)).collect();
            o += &format!("\n    {}: {}", plural(l.len() as u64, "move"), l.join(" "));
        }
        out(o, j)
    }

    fn tree(&mut self, a: &Args) -> Res<Out> {
        let t = std::time::Instant::now();
        let db = self.db(a.word(0, "the database")?)?;
        let f = filter(db, a)?;
        let rules = f.rules.unwrap_or(db.game.rules[0]);
        let at = match &f.position {
            Some(s) => (**s).clone(),
            None => rules.initial(),
        };
        let rest = Filter { position: None, prefix: None, rules: None, ..f };
        let only: Option<HashSet<i64>> = if rest.is_empty() {
            None
        } else {
            Some(db.find(&rest, Sort::Id, false, u64::MAX, 0)?.into_iter().collect())
        };
        let (list, total) = db.tree(&at, only.as_ref())?;
        let ms = t.elapsed().as_secs_f64() * 1000.0;
        let opening = (rules == Rules::Chess).then(|| store::opening_of(at.key())).flatten();
        let mut j = json!({
            "game": db.game.id, "rules": rules.id(), "position": position::fen(&at), "code": position::code(&at),
            "side": at.side, "total": total, "ms": (ms * 10.0).round() / 10.0,
            "eco": opening.map(|o| o.0), "opening": opening.map(|o| o.1),
            "moves": list.iter().map(Branch::json).collect::<Vec<_>>(),
        });
        if a.has("legal") {
            j["legal"] = legal_json(&at);
        }
        let g = db.game;
        let limit: usize = a.num("limit")?.unwrap_or(12);
        let mut o = board::draw(&at, None);
        if let Some((eco, name)) = opening {
            o += &format!("    {eco} {name}\n");
        }
        o += &format!("    {} to move\n\n", if at.side == 0 { g.sides.0 } else { g.sides.1 });
        if list.is_empty() {
            return out(o + "no game went on from here", j);
        }
        let rows: Vec<Vec<String>> = list
            .iter()
            .take(limit)
            .map(|b| {
                let n = b.results[1] + b.results[2] + b.results[3];
                vec![
                    b.text.clone(),
                    num(b.games),
                    percent(b.games, total),
                    self.bar(&b.results, 24),
                    percent(b.results[1], n),
                    percent(b.results[3], n),
                    percent(b.results[2], n),
                    if b.elo() > 0 { b.elo().to_string() } else { String::new() },
                    if b.last_year > 0 { b.last_year.to_string() } else { String::new() },
                ]
            })
            .collect();
        let (x, y) = (format!(">{}", g.sides.0.to_uppercase()), format!(">{}", g.sides.1.to_uppercase()));
        o += &table(
            self,
            &[("MOVE", 20), (">GAMES", 12), (">SHARE", 7), ("", 200), (&x, 10), (">DRAW", 6), (&y, 10), (">ELO", 5), (">LAST", 5)],
            &rows,
        );
        if list.len() > limit {
            o += &self.dim(&format!("and {} (--limit N)\n", plural((list.len() - limit) as u64, "more move")));
        }
        o += &format!("\n{}  {}", self.bold(&plural(total, "game")), self.dim(&format!("{ms:.1} ms")));
        out(o, j)
    }

    fn stats(&mut self, a: &Args) -> Res<Out> {
        let db = self.db(a.word(0, "the database")?)?;
        let f = filter(db, a)?;
        let tally = db.tally(&f)?;
        let total: u64 = tally.iter().sum();
        let years = db.groups("year", &f, 400)?;
        let elos = db.groups("elo", &f, 40)?;
        let rules = if db.game.rules.len() > 1 { db.groups("rules", &f, 40)? } else { vec![] };
        let openings = db.groups("opening", &f, 11)?;
        let events = db.groups("event", &f, 11)?;
        let (avg, min, max) = db.lengths()?;
        let players = db.players("", 10)?;
        let g = db.game;
        let title = db.title();
        let group = |v: &[(String, u64, [u64; 4])]| {
            v.iter()
                .map(|(k, n, r)| json!({ "name": k, "games": n, "first": r[1], "draws": r[3], "second": r[2] }))
                .collect::<Vec<_>>()
        };
        let j = json!({
            "game": g.id, "title": title, "games": total,
            "first": tally[1], "draws": tally[3], "second": tally[2], "unknown": tally[0],
            "plies": { "average": (avg * 10.0).round() / 10.0, "shortest": min, "longest": max },
            "years": group(&years), "ratings": group(&elos), "rules": group(&rules),
            "openings": group(&openings), "events": group(&events),
            "players": players.iter().map(|(n, c)| json!({ "name": n, "games": c[0], "won": c[1], "drew": c[2], "lost": c[3], "elo": c[4] })).collect::<Vec<_>>(),
        });
        let mut o = format!("{}\n{}, {}\n\n", self.bold(&title), g.name, plural(total, "game"));
        o += &format!(
            "{}  {} {}  draws {}  {} {}\n",
            self.bar(&tally, 40),
            g.sides.0,
            percent(tally[1], total),
            percent(tally[3], total),
            g.sides.1,
            percent(tally[2], total)
        );
        o += &format!("average length {:.0} moves, shortest {}, longest {}\n", avg / 2.0, (min + 1) / 2, (max + 1) / 2);
        let mut part = |head: &str, v: &[(String, u64, [u64; 4])], label: &dyn Fn(&str) -> String| {
            let v: Vec<_> = v.iter().filter(|x| !x.0.is_empty() && x.0 != "0").collect();
            if v.is_empty() || (v.len() == 1 && v[0].1 == total && head != "RULES" && head != "YEAR") {
                return;
            }
            let rows: Vec<Vec<String>> = v
                .iter()
                .take(10)
                .map(|(k, n, r)| {
                    let k = label(k);
                    let known = r[1] + r[2] + r[3];
                    vec![k, num(*n), self.bar(r, 24), percent(r[1], known), percent(r[3], known), percent(r[2], known)]
                })
                .collect();
            o.push('\n');
            o += &table(self, &[(head, 44), (">GAMES", 12), ("", 200), (">WON", 6), (">DRAW", 6), (">LOST", 6)], &rows);
        };
        let same = |k: &str| k.to_string();
        part("RULES", &rules, &same);
        part("OPENING", &openings, &same);
        let last: Vec<_> = years.iter().rev().take(10).rev().cloned().collect();
        part("YEAR", &last, &same);
        part("RATING", &elos, &|k| {
            let n: u32 = k.parse().unwrap_or(0);
            format!("{n}-{}", n + 199)
        });
        part("EVENT", &events, &same);
        o.push('\n');
        if f.is_empty() {
            o += &self.player_table(&players);
        }
        out(o.trim_end(), j)
    }

    fn player_table(&self, v: &[(String, [u64; 5])]) -> String {
        let rows: Vec<Vec<String>> = v
            .iter()
            .filter(|p| !p.0.is_empty())
            .map(|(n, c)| {
                let known = c[1] + c[2] + c[3];
                let score = if known == 0 { "-".into() } else { format!("{:.1}%", (c[1] as f64 + c[2] as f64 / 2.0) * 100.0 / known as f64) };
                vec![
                    n.clone(),
                    num(c[0]),
                    num(c[1]),
                    num(c[2]),
                    num(c[3]),
                    score,
                    if c[4] > 0 { c[4].to_string() } else { String::new() },
                ]
            })
            .collect();
        table(
            self,
            &[("PLAYER", 40), (">GAMES", 12), (">WON", 12), (">DREW", 12), (">LOST", 12), (">SCORE", 7), (">BEST ELO", 8)],
            &rows,
        )
    }

    fn players(&mut self, a: &Args) -> Res<Out> {
        let like = a.words.get(1).map(String::as_str).unwrap_or("");
        let v = self.db(a.word(0, "the database")?)?.players(like, a.num("limit")?.unwrap_or(20))?;
        let j: Vec<Value> = v
            .iter()
            .map(|(n, c)| json!({ "name": n, "games": c[0], "won": c[1], "drew": c[2], "lost": c[3], "elo": c[4] }))
            .collect();
        let t = if v.is_empty() { "no player of that name".into() } else { self.player_table(&v) };
        out(t.trim_end(), json!({ "players": j }))
    }

    fn player(&mut self, a: &Args) -> Res<Out> {
        let who = a.word(1, "the name")?.to_string();
        let db = self.db(a.word(0, "the database")?)?;
        let g = db.game;
        let base = filter(db, a)?;
        let names = db.players(&who, 6)?;
        if names.is_empty() {
            return Err(format!("no player called '{who}'"));
        }
        let mut side = [[0u64; 4]; 2];
        let mut open = vec![];
        for (i, s) in side.iter_mut().enumerate() {
            let mut f = base.clone();
            if i == 0 { f.first = Some(who.clone()) } else { f.second = Some(who.clone()) }
            *s = db.tally(&f)?;
            open.push(db.groups("opening", &f, 6)?);
        }
        let f = Filter { player: Some(who.clone()), ..base };
        let years = db.groups("year", &f, 200)?;
        let last = db.find(&f, Sort::Date, true, 5, 0)?;
        let last = db.lines(&last)?;
        let j = json!({
            "names": names.iter().map(|n| &n.0).collect::<Vec<_>>(),
            "asFirst": { "won": side[0][1], "drew": side[0][3], "lost": side[0][2], "unknown": side[0][0] },
            "asSecond": { "won": side[1][2], "drew": side[1][3], "lost": side[1][1], "unknown": side[1][0] },
            "openingsFirst": open[0].iter().map(|o| json!([o.0, o.1])).collect::<Vec<_>>(),
            "openingsSecond": open[1].iter().map(|o| json!([o.0, o.1])).collect::<Vec<_>>(),
            "years": years.iter().map(|y| json!([y.0, y.1])).collect::<Vec<_>>(),
            "last": last.iter().map(Line::json).collect::<Vec<_>>(),
        });
        let mut o = self.player_table(&names) + "\n";
        for (i, (s, name)) in side.iter().zip([g.sides.0, g.sides.1]).enumerate() {
            let n: u64 = s.iter().sum();
            let mine = if i == 0 { *s } else { [s[0], s[2], s[1], s[3]] };
            o += &format!(
                "as {:<10} {:>9}  {}  won {}  drew {}  lost {}\n",
                name,
                num(n),
                self.bar(&mine, 24),
                percent(mine[1], n),
                percent(mine[3], n),
                percent(mine[2], n)
            );
            for (k, c, _) in open[i].iter().filter(|x| !x.0.is_empty()).take(5) {
                o += &format!("   {} {}\n", pad(k, 40), num(*c));
            }
        }
        o += &format!("\n{}\n{}", self.bold("Last games"), self.lines(g, &last));
        out(o.trim_end(), j)
    }

    // ----------------------------------------------------- changes

    fn add(&mut self, a: &Args) -> Res<Out> {
        let db = self.db(a.word(0, "the database")?)?;
        a.check_sides(db.game)?;
        let rules = rules_of(db, a)?.unwrap_or(db.game.rules[0]);
        let mut rec = Record { rules: rules as u8, ..Record::default() };
        change(&mut rec, db.game, a)?;
        if rec.moves.is_empty() && rec.start.is_none() {
            return Err("what was played? --moves \"...\" (files: bc-db import)".into());
        }
        name_opening(&mut rec);
        let id = db.add(None, &rec)?;
        out(format!("game {id} added"), json!({ "id": id }))
    }

    fn edit(&mut self, a: &Args) -> Res<Out> {
        let id: i64 = a.word(1, "the number of the game")?.parse().map_err(|_| "the number of a game, please")?;
        let db = self.db(a.word(0, "the database")?)?;
        a.check_sides(db.game)?;
        let mut rec = db.get(id)?;
        if a.opts.is_empty() {
            return Err("what to change? --first, --second, --result, --date, --event, --tag, --moves...".into());
        }
        change(&mut rec, db.game, a)?;
        db.replace(id, &rec)?;
        let l = db.lines(&[id])?;
        let g = db.game;
        let j = json!({ "id": id, "game": l[0].json() });
        out(self.lines(g, &l).trim_end(), j)
    }

    fn delete(&mut self, a: &Args) -> Res<Out> {
        let db = self.db(a.word(0, "the database")?)?;
        let mut ids: Vec<i64> = vec![];
        for w in &a.words[1..] {
            for x in w.split(',').filter(|x| !x.is_empty()) {
                ids.push(x.parse().map_err(|_| format!("{x} is not the number of a game"))?);
            }
        }
        if ids.is_empty() {
            let f = filter(db, a)?;
            if f.is_empty() {
                return Err("which games? their numbers, or filters".into());
            }
            ids = db.find(&f, Sort::Id, false, u64::MAX, 0)?;
            if !a.has("yes") {
                return Err(format!("{} would be deleted: add --yes", plural(ids.len() as u64, "game")));
            }
        }
        ids.sort_unstable();
        ids.dedup();
        let n = db.delete(&ids)?;
        out(format!("{} moved to the trash (bc-db restore brings them back)", plural(n, "game")), json!({ "deleted": n }))
    }

    fn trash(&mut self, a: &Args) -> Res<Out> {
        let db = self.db(a.word(0, "the database")?)?;
        if a.has("empty") {
            let n = db.empty_trash()?;
            return out(format!("{} gone for good", plural(n, "game")), json!({ "removed": n }));
        }
        let v = db.trash()?;
        let g = db.game;
        let lines: Vec<Line> = v
            .iter()
            .map(|(id, _, r)| Line {
                id: *id,
                rules: r.rules(),
                first: r.first.clone(),
                second: r.second.clone(),
                elo: r.elo,
                event: r.event.clone(),
                date: r.date.clone(),
                result: r.result,
                eco: r.eco.clone(),
                opening: r.opening.clone(),
                plies: r.moves.len() as u32,
                notes: r.notes.is_some(),
            })
            .collect();
        let j = json!({ "games": lines.iter().map(Line::json).collect::<Vec<_>>() });
        let t = if v.is_empty() { "the trash is empty".into() } else { self.lines(g, &lines) };
        out(t.trim_end(), j)
    }

    fn restore(&mut self, a: &Args) -> Res<Out> {
        let ids: Vec<i64> = a.words.iter().skip(1).map(|w| w.parse()).collect::<Result<_, _>>().map_err(|_| "the numbers of games, please")?;
        let n = self.db(a.word(0, "the database")?)?.restore(&ids)?;
        out(format!("{} back in the database", plural(n, "game")), json!({ "restored": n }))
    }

    fn dedupe(&mut self, a: &Args) -> Res<Out> {
        let db = self.db(a.word(0, "the database")?)?;
        let v = db.doubles(a.has("loose"))?;
        let extra: Vec<i64> = v.iter().flat_map(|g| g[1..].to_vec()).collect();
        let n = extra.len() as u64;
        if n == 0 {
            return out("no doubles", json!({ "groups": [], "doubles": 0, "deleted": 0 }));
        }
        if a.has("yes") {
            db.delete(&extra)?;
            return out(
                format!("{} moved to the trash, the fullest record of each kept", plural(n, "double")),
                json!({ "doubles": n, "deleted": n }),
            );
        }
        let show: Vec<i64> = v.iter().take(5).flatten().copied().take(20).collect();
        let lines = db.lines(&show)?;
        let g = db.game;
        let t = format!("{}\n{} in {}: --yes deletes them", self.lines(g, &lines), plural(n, "double"), plural(v.len() as u64, "group"));
        out(t, json!({ "groups": v.iter().take(1000).collect::<Vec<_>>(), "doubles": n, "deleted": 0 }))
    }

    fn rename(&mut self, a: &Args) -> Res<Out> {
        let (old, new) = (a.word(1, "the old name")?, a.word(2, "the new name")?);
        let n = self.db(a.word(0, "the database")?)?.rename(old, new)?;
        out(format!("{old} is {new} now, in {}", plural(n, "place")), json!({ "changed": n }))
    }
}

fn erase(p: &Path) {
    let _ = std::fs::remove_file(p);
    for x in ["-wal", "-shm", "-journal"] {
        let _ = std::fs::remove_file(PathBuf::from(format!("{}{x}", p.display())));
    }
}

fn name_opening(rec: &mut Record) {
    if rec.rules() != Rules::Chess || rec.start.is_some() || !rec.eco.is_empty() {
        return;
    }
    if let Some((eco, name)) =
        rec.states().ok().and_then(|s| s.iter().rev().find_map(|s| store::opening_of(s.key())))
    {
        rec.eco = eco.into();
        if rec.opening.is_empty() {
            rec.opening = name.into();
        }
    }
}

fn rules_of(db: &Db, a: &Args) -> Res<Option<Rules>> {
    let Some(r) = a.get("rules") else { return Ok(None) };
    let list = || db.game.rules.iter().map(|r| r.id()).collect::<Vec<_>>().join(", ");
    Rules::from_id(r)
        .filter(|r| db.game.rules.contains(r))
        .map(Some)
        .ok_or_else(|| format!("{} is played by: {}", db.game.name, list()))
}

/// Moves as people type them: numbers and results are left out.
fn tokens(t: &str) -> Vec<String> {
    t.split_whitespace()
        .filter_map(|w| {
            let n = w.bytes().take_while(u8::is_ascii_digit).count();
            let w = if n > 0 && w[n..].starts_with('.') { w[n..].trim_start_matches('.') } else { w };
            let end = matches!(w, "" | "*" | "1-0" | "0-1" | "1/2-1/2");
            (!end).then(|| w.trim_end_matches(['!', '?']).to_string())
        })
        .collect()
}

/// Plays `text` from `s`; the moves as the databases write them.
fn play(mut s: State, text: &str) -> Res<(State, Vec<String>)> {
    let mut out = vec![];
    for t in tokens(text) {
        let m = s.parse(&t).ok_or_else(|| format!("{t} cannot be played as move {}", out.len() + 1))?;
        out.push(s.text(&m));
        s = s.play(&m);
    }
    Ok((s, out))
}

fn result_arg(t: &str, g: &Game) -> Res<u8> {
    let k = t.to_lowercase();
    Ok(match k.as_str() {
        "1-0" | "first" | "2-0" => 1,
        "0-1" | "second" | "0-2" => 2,
        "draw" | "1/2-1/2" | "1-1" | "½-½" | "draws" => 3,
        "*" | "unknown" => 0,
        "decisive" => 4,
        _ if k == g.sides.0.to_lowercase() => 1,
        _ if k == g.sides.1.to_lowercase() => 2,
        _ => return Err(format!("--result {t}: 1-0, 0-1, draw, decisive or *")),
    })
}

fn date_arg(a: &Args, k: &str) -> Res<Option<String>> {
    match a.get(k) {
        None => Ok(None),
        Some(v) => match records::date(v) {
            d if d.is_empty() => Err(format!("--{k} {v}: a date like 2024, 2024.05 or 2024.05.17")),
            d => Ok(Some(d)),
        },
    }
}

fn filter(db: &Db, a: &Args) -> Res<Filter> {
    a.check_sides(db.game)?;
    let text = |k: &str| a.get(k).map(String::from);
    let mut f = Filter {
        player: text("player"),
        first: a.side(db.game, 0).map(String::from),
        second: a.side(db.game, 1).map(String::from),
        against: text("against"),
        event: text("event"),
        opening: text("opening"),
        text: text("text"),
        elo_min: a.num("elo")?,
        elo_max: a.num("elo-max")?,
        elo_both: a.has("both"),
        from: date_arg(a, "from")?,
        to: date_arg(a, "to")?,
        rules: rules_of(db, a)?,
        notes: a.has("notes"),
        deep: a.has("deep"),
        ..Filter::default()
    };
    if let Some(r) = a.get("result") {
        f.result = Some(result_arg(r, db.game)?);
    }
    for (i, k) in ["won", "lost", "drew"].into_iter().enumerate() {
        if a.has(k) {
            if f.player.is_none() {
                return Err(format!("--{k} goes with --player NAME"));
            }
            f.player_result = Some(i as u8 + 1);
        }
    }
    if f.against.is_some() && f.player.is_none() {
        f.player = f.against.take();
    }
    if let Some(e) = a.get("eco") {
        let e = e.to_uppercase();
        let (x, y) = e.split_once('-').unwrap_or((&e, &e));
        f.eco = Some((x.into(), y.into()));
    }
    if let Some(p) = a.get("plies") {
        let n = |t: &str| t.parse::<u32>().map_err(|_| format!("--plies {p}: a number, or two like 10-80"));
        match p.split_once('-') {
            Some((x, y)) => {
                f.plies_min = if x.is_empty() { None } else { Some(n(x)?) };
                f.plies_max = if y.is_empty() { None } else { Some(n(y)?) };
            }
            None => {
                f.plies_min = Some(n(p)?);
                f.plies_max = f.plies_min;
            }
        }
    }
    for (k, v) in &a.opts {
        if k == "tag" {
            let (x, y) = v.split_once('=').unwrap_or((v, ""));
            f.tags.push((x.into(), y.into()));
        }
    }
    if let Some(v) = a.get("id") {
        f.ids = Some(
            v.split([',', ' '])
                .filter(|x| !x.is_empty())
                .map(|x| x.parse().map_err(|_| format!("--id {x}: the numbers of games")))
                .collect::<Res<_>>()?,
        );
    }
    if a.has("moves") || a.has("position") {
        let rules = f.rules.unwrap_or(db.game.rules[0]);
        let start = match a.get("position") {
            None => rules.initial(),
            Some(p) => position::read(rules, p)
                .ok_or_else(|| format!("that is not a position of {} (--rules says which rules)", rules.id()))?,
        };
        let (s, moves) = play(start, a.get("moves").unwrap_or(""))?;
        if a.has("exact") && !a.has("position") {
            f.prefix = Some(moves);
            f.start = None;
        }
        f.position = Some(Box::new(s));
    }
    Ok(f)
}

fn sort_of(a: &Args, default: Sort, down: bool) -> Res<(Sort, bool)> {
    let (s, d) = match a.get("sort") {
        None => (default, down),
        Some(k) => {
            let s = Sort::parse(k)
                .ok_or_else(|| format!("--sort {k}: date, first, second, elo, event, opening, result, length or id"))?;
            // The newest and the strongest first, names from A.
            (s, matches!(s, Sort::Date | Sort::Elo | Sort::Plies))
        }
    };
    Ok((s, if a.has("up") { false } else { d || a.has("down") }))
}

/// What can be played: squares count from the top left, row by row; a drop
/// or a new stone has no "from".
fn legal_json(at: &State) -> Value {
    at.legal()
        .iter()
        .map(|m| json!({ "move": at.text(m), "from": m.from, "to": m.to, "drop": m.drop, "path": m.path }))
        .collect()
}

/// Puts what the options say into `rec`.
fn change(rec: &mut Record, g: &'static Game, a: &Args) -> Res<()> {
    if let Some(v) = a.side(g, 0) {
        rec.first = v.into();
    }
    if let Some(v) = a.side(g, 1) {
        rec.second = v.into();
    }
    for (i, k) in ["first-elo", "second-elo"].into_iter().enumerate() {
        if let Some(n) = a.num::<u16>(k)? {
            rec.elo[i] = n;
        }
    }
    if let Some(v) = a.get("event") {
        rec.event = v.into();
    }
    if let Some(v) = a.get("date") {
        rec.date = if v.is_empty() { String::new() } else { date_arg(a, "date")?.unwrap_or_default() };
    }
    if let Some(v) = a.get("result") {
        rec.result = result_arg(v, g)?;
        if rec.result > 3 {
            return Err("--result: 1-0, 0-1, draw or *".into());
        }
    }
    if let Some(v) = a.get("eco") {
        rec.eco = v.to_uppercase();
    }
    if let Some(v) = a.get("opening") {
        rec.opening = v.into();
    }
    for (k, v) in &a.opts {
        if k != "tag" {
            continue;
        }
        let (x, y) = v.split_once('=').ok_or("--tag Name=Value (--tag Name= takes it away)")?;
        rec.tags.retain(|t| t.0 != x);
        if !y.is_empty() {
            rec.tags.push((x.into(), y.into()));
        }
    }
    if a.has("position") {
        let s = position::read(rec.rules(), a.get("position").unwrap()).ok_or("the position cannot be read")?;
        rec.start = (!position::is_start(&s)).then(|| position::fen(&s));
        rec.notes = None;
    }
    if let Some(m) = a.get("moves") {
        let s = rec.first_state().ok_or("the first position cannot be read")?;
        rec.moves = play(s, m)?.1;
        rec.notes = None;
        rec.eco.clear();
        rec.opening.clear();
        name_opening(rec);
        if let Some(v) = a.get("eco") {
            rec.eco = v.to_uppercase();
        }
        if let Some(v) = a.get("opening") {
            rec.opening = v.into();
        }
    }
    Ok(())
}

/// Questions as JSON lines on standard input, answers on standard output:
/// {"id": 1, "args": ["ls", "my-games", "--limit", "50"]} is answered by
/// {"id": 1, "ok": true, "result": {...}} (or "ok": false, "error": "...");
/// while an import runs come lines with "progress". `{"args": ["quit"]}`
/// or the end of the input ends it.
pub fn serve(dir: Option<PathBuf>) {
    let mut ctx = Ctx::new(dir);
    let stdin = std::io::stdin();
    let mut line = String::new();
    let say = |v: Value| {
        let mut o = std::io::stdout().lock();
        let _ = writeln!(o, "{v}");
        let _ = o.flush();
    };
    loop {
        line.clear();
        match stdin.read_line(&mut line) {
            Ok(n) if n > 0 => {}
            _ => return,
        }
        if line.trim().is_empty() {
            continue;
        }
        let Ok(q) = serde_json::from_str::<Value>(&line) else {
            say(json!({ "ok": false, "error": "that line is not JSON" }));
            continue;
        };
        let id = q["id"].clone();
        let args: Vec<String> = q["args"]
            .as_array()
            .map(|v| v.iter().map(|x| x.as_str().map_or_else(|| x.to_string(), String::from)).collect())
            .unwrap_or_default();
        if args.first().is_some_and(|x| x == "quit") {
            return;
        }
        let no = id.clone();
        ctx.progress = Some(Box::new(move |r| {
            let mut o = std::io::stdout().lock();
            let _ = writeln!(o, "{}", json!({ "id": no, "progress": r.json() }));
            let _ = o.flush();
        }));
        match ctx.run(&args) {
            Ok(r) => say(json!({ "id": id, "ok": true, "result": r.json })),
            Err(x) => say(json!({ "id": id, "ok": false, "error": x })),
        }
    }
}

/// How a file that is about to be read would be read.
pub fn format_of(p: &Path) -> Option<Format> {
    p.extension().and_then(|x| Format::of_ext(&x.to_string_lossy()))
}

/// The program `bc-db` (here and in the bc-engine package).
pub fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if args.first().is_some_and(|a| a == "serve") {
        let dir = args.iter().position(|a| a == "--dir").and_then(|i| args.get(i + 1));
        serve(dir.map(Into::into));
        return ExitCode::SUCCESS;
    }
    let json = args.iter().any(|a| a == "--json");
    let plain = std::env::var_os("NO_COLOR").is_some() || args.iter().any(|a| a == "--no-color");
    let force = std::env::var_os("CLICOLOR_FORCE").is_some();
    let mut ctx = Ctx::new(None);
    ctx.color = !plain && (force || std::io::stdout().is_terminal());
    let show = !json && std::io::stderr().is_terminal();
    if show {
        ctx.progress = Some(Box::new(|r| {
            let rate = r.read as f64 / r.seconds.max(0.001);
            eprint!("\r{} games read, {:.0} a second   ", r.read, rate);
            let _ = std::io::stderr().flush();
        }));
    }
    let r = ctx.run(&args);
    if show && args.first().is_some_and(|a| a == "import") {
        eprint!("\r{}\r", " ".repeat(60));
    }
    // A closed pipe (| head) is no error.
    let print = |t: String| {
        let _ = writeln!(std::io::stdout(), "{t}");
    };
    match r {
        Ok(o) if json => print(o.json.to_string()),
        Ok(o) => print(o.text.trim_end().to_string()),
        Err(e) if json => {
            print(json!({ "error": e }).to_string());
            return ExitCode::FAILURE;
        }
        Err(e) => {
            eprintln!("bc-db: {e}");
            return ExitCode::FAILURE;
        }
    }
    ExitCode::SUCCESS
}

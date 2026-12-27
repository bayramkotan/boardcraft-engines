// Game records in the files other programs use: PGN and PDN, SGF, KIF,
// CSA, USI lines and the PSQ files of gomoku programs. Reading replays
// every move through the rules; a record that does not fit is refused with
// the move that does not.

use crate::position;
use crate::rules::{shogi, Game, Move, Rules, State, GAMES};
use std::io::{self, BufRead};
use Rules::*;

/// A game: tags with PGN names, the moves as the databases keep them.
#[derive(Clone, Debug, Default)]
pub struct Record {
    pub rules: u8,
    pub first: String,
    pub second: String,
    pub elo: [u16; 2],
    pub event: String,
    /// "2024.05.17", "2024.05", "2024" or empty.
    pub date: String,
    /// 0 unknown or unfinished, 1 the first player won, 2 the second, 3 draw.
    pub result: u8,
    pub eco: String,
    pub opening: String,
    /// Everything else, in the order of the file.
    pub tags: Vec<(String, String)>,
    /// The first position when it is not the usual one.
    pub start: Option<String>,
    pub moves: Vec<String>,
    /// The move section as written, when it has comments or variations.
    pub notes: Option<String>,
}

impl Record {
    pub fn rules(&self) -> Rules {
        Rules::from_index(self.rules).unwrap_or(Chess)
    }

    pub fn tag(&self, k: &str) -> Option<&str> {
        self.tags.iter().find(|t| t.0 == k).map(|t| t.1.as_str())
    }

    pub fn first_state(&self) -> Option<State> {
        match &self.start {
            Some(t) => position::read(self.rules(), t),
            None => Some(self.rules().initial()),
        }
    }

    /// The positions of the game, the first one included.
    pub fn states(&self) -> Result<Vec<State>, String> {
        let mut s = self.first_state().ok_or("the first position cannot be read")?;
        let mut out = Vec::with_capacity(self.moves.len() + 1);
        for (i, t) in self.moves.iter().enumerate() {
            let m = s.parse(t).ok_or_else(|| format!("move {}: {t}", i + 1))?;
            let n = s.play(&m);
            out.push(std::mem::replace(&mut s, n));
        }
        out.push(s);
        Ok(out)
    }

    pub fn result_text(&self) -> &'static str {
        ["*", "1-0", "0-1", "1/2-1/2"][self.result.min(3) as usize]
    }
}

/// How the tags of a rule set's PGN call the two players.
fn player_tags(r: Rules) -> (&'static str, &'static str) {
    match r {
        Checkers => ("Black", "White"),
        Xiangqi => ("Red", "Black"),
        _ => ("White", "Black"),
    }
}

// --------------------------------------------------------------- files

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Format {
    Pgn,
    Sgf,
    Kif,
    Csa,
    Usi,
    Psq,
}

impl Format {
    pub fn of_ext(ext: &str) -> Option<Format> {
        Some(match ext.to_lowercase().as_str() {
            "pgn" | "pdn" => Format::Pgn,
            "sgf" => Format::Sgf,
            "kif" | "kifu" | "ki2" => Format::Kif,
            "csa" => Format::Csa,
            "usi" | "sfen" => Format::Usi,
            "psq" => Format::Psq,
            _ => return None,
        })
    }

    /// From the first bytes of a file.
    pub fn sniff(head: &[u8]) -> Format {
        let t = String::from_utf8_lossy(head);
        let t = t.trim_start_matches('\u{feff}').trim_start();
        if t.starts_with("(;") || t.starts_with("( ;") {
            Format::Sgf
        } else if t.starts_with("Piskvorky") {
            Format::Psq
        } else if t.starts_with("startpos") || t.starts_with("position ") || t.starts_with("sfen ") {
            Format::Usi
        } else if t.starts_with("V2") || t.starts_with("N+") || t.starts_with("'CSA") || t.starts_with("PI") {
            Format::Csa
        } else if t.starts_with("# ----") || t.contains("手合割") || t.contains("手数--") || t.starts_with("#KIF") {
            Format::Kif
        } else {
            Format::Pgn
        }
    }
}

/// Text of unknown encoding: UTF-8, else what files of the game are
/// usually in.
pub fn decode(b: &[u8], format: Format) -> String {
    if let Some((e, n)) = encoding_rs::Encoding::for_bom(b) {
        return e.decode_without_bom_handling(&b[n..]).0.into_owned();
    }
    if let Ok(t) = std::str::from_utf8(b) {
        return t.to_string();
    }
    let e = match format {
        Format::Kif | Format::Csa => encoding_rs::SHIFT_JIS,
        Format::Sgf => {
            let head = String::from_utf8_lossy(&b[..b.len().min(2000)]).into_owned();
            head.find("CA[")
                .and_then(|i| {
                    let l = head[i + 3..].split(']').next()?;
                    encoding_rs::Encoding::for_label(l.trim().as_bytes())
                })
                .filter(|e| *e != encoding_rs::UTF_8)
                .unwrap_or(encoding_rs::GB18030)
        }
        _ => encoding_rs::WINDOWS_1252,
    };
    e.decode_without_bom_handling(b).0.into_owned()
}

/// Calls `f` with the text of every game in `r`, until it answers false.
pub fn split(
    r: &mut dyn BufRead,
    format: Format,
    f: &mut dyn FnMut(String) -> bool,
) -> io::Result<()> {
    if format == Format::Pgn {
        return split_pgn(r, f);
    }
    let mut b = vec![];
    r.read_to_end(&mut b)?;
    let text = decode(&b, format);
    match format {
        Format::Sgf => {
            let b = text.as_bytes();
            let (mut depth, mut start, mut value) = (0, 0, false);
            let mut i = 0;
            while i < b.len() {
                match b[i] {
                    b'\\' if value => i += 1,
                    b']' => value = false,
                    _ if value => {}
                    b'[' => value = true,
                    b'(' => {
                        if depth == 0 {
                            start = i;
                        }
                        depth += 1;
                    }
                    b')' if depth > 0 => {
                        depth -= 1;
                        if depth == 0 && !f(text[start..=i].to_string()) {
                            return Ok(());
                        }
                    }
                    _ => {}
                }
                i += 1;
            }
            // A last game cut off: read what is there.
            if depth > 0 {
                f(text[start..].to_string());
            }
        }
        Format::Usi => {
            for l in text.lines().filter(|l| !l.trim().is_empty()) {
                if !f(l.trim().to_string()) {
                    break;
                }
            }
        }
        Format::Psq => {
            f(text);
        }
        _ => {
            let cut = |l: &str| {
                if format == Format::Csa { l.trim_end() == "/" } else { l.starts_with("# ----") }
            };
            let mut cur = String::new();
            for l in text.lines() {
                if cut(l) && !cur.trim().is_empty() {
                    if !f(std::mem::take(&mut cur)) {
                        return Ok(());
                    }
                }
                cur += l;
                cur.push('\n');
            }
            if !cur.trim().is_empty() {
                f(cur);
            }
        }
    }
    Ok(())
}

fn is_tag_line(l: &[u8]) -> bool {
    let l = l.trim_ascii();
    l.len() > 5
        && l[0] == b'['
        && l[1].is_ascii_alphabetic()
        && l.ends_with(b"\"]")
        && l.windows(2).any(|w| w == b" \"")
}

fn split_pgn(r: &mut dyn BufRead, f: &mut dyn FnMut(String) -> bool) -> io::Result<()> {
    let mut game: Vec<u8> = vec![];
    let mut line: Vec<u8> = vec![];
    let (mut moves, mut event) = (false, false);
    loop {
        line.clear();
        if r.read_until(b'\n', &mut line)? == 0 {
            break;
        }
        let l = line.strip_prefix(b"\xef\xbb\xbf").unwrap_or(&line);
        let blank = l.iter().all(u8::is_ascii_whitespace);
        if !blank && is_tag_line(l) {
            let is_event = l.trim_ascii_start().starts_with(b"[Event ");
            if moves || (is_event && event) {
                if !f(decode(&game, Format::Pgn)) {
                    return Ok(());
                }
                game.clear();
                moves = false;
                event = false;
            }
            event |= is_event;
        } else if !blank {
            moves = true;
        }
        if !blank || !game.is_empty() {
            game.extend_from_slice(l);
        }
    }
    if !game.trim_ascii().is_empty() {
        f(decode(&game, Format::Pgn));
    }
    Ok(())
}

// ------------------------------------------------------------- reading

/// A record before its moves are checked.
struct Raw {
    rules: Rules,
    rec: Record,
    start: Option<State>,
    tokens: Vec<String>,
}

/// What stopped a record from being read.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Refused {
    /// It is of another game.
    OtherGame(String),
    /// Something in it cannot be read or played.
    Bad(String),
}

impl std::fmt::Display for Refused {
    fn fmt(&self, f: &mut std::fmt::Formatter) -> std::fmt::Result {
        match self {
            Refused::OtherGame(g) => write!(f, "another game ({g})"),
            Refused::Bad(e) => f.write_str(e),
        }
    }
}

fn bad<T>(e: impl Into<String>) -> Result<T, Refused> {
    Err(Refused::Bad(e.into()))
}

pub type Visit<'a> = dyn FnMut(usize, &State, &str) + 'a;

/// Reads one game of `game` (or of whatever game it says). `partial`: a
/// game with a move that does not fit is kept up to that move. `visit` is
/// called with every position and the move played from it (none from the
/// last one).
pub fn read(
    text: &str,
    format: Format,
    game: Option<&'static Game>,
    partial: bool,
    visit: &mut Visit,
) -> Result<Record, Refused> {
    let raw = match format {
        Format::Pgn => raw_pgn(text, game)?,
        Format::Sgf => raw_sgf(text)?,
        Format::Kif => raw_kif(text)?,
        Format::Csa => raw_csa(text)?,
        Format::Usi => raw_usi(text)?,
        Format::Psq => raw_psq(text)?,
    };
    if let Some(g) = game {
        if !g.rules.contains(&raw.rules) {
            return Err(Refused::OtherGame(raw.rules.game().name.into()));
        }
    }
    let Raw { rules, mut rec, start, tokens } = raw;
    rec.rules = rules as u8;
    let mut s = match start {
        Some(s) => {
            if !position::is_start(&s) {
                rec.start = Some(position::fen(&s));
            }
            s
        }
        None => rules.initial(),
    };
    let mut prev = -1;
    rec.moves.reserve(tokens.len());
    for (i, t) in tokens.iter().enumerate() {
        let m = if rules == Shogi { shogi_token(&s, t, prev) } else { s.parse(t) };
        let Some(m) = m else {
            if partial && i > 0 {
                rec.tags.push(("CutAt".into(), format!("{} {t}", i + 1)));
                rec.notes = None;
                rec.result = 0;
                break;
            }
            return bad(format!("move {}: {t} cannot be played", i / 2 + 1));
        };
        let text = s.text(&m);
        visit(i, &s, &text);
        s = s.play(&m);
        rec.moves.push(text);
        prev = m.to;
    }
    visit(rec.moves.len(), &s, "");
    if rec.moves.is_empty() && rec.start.is_none() && rec.first.is_empty() && rec.second.is_empty() {
        return bad("no moves");
    }
    Ok(rec)
}

/// The game a record is of; None when it does not say.
pub fn detect(text: &str, format: Format) -> Option<Rules> {
    match format {
        Format::Kif | Format::Csa | Format::Usi => Some(Shogi),
        Format::Psq => Some(Gomoku),
        Format::Sgf => raw_sgf(text).ok().map(|r| r.rules),
        Format::Pgn => tag_rules(&pgn_tags(text).0).ok().flatten(),
    }
}

fn clean(v: &str) -> &str {
    let v = v.trim();
    if v == "?" || v == "-" || v == "????.??.??" { "" } else { v }
}

/// "2024.05.17" from the ways dates are written, unknown parts dropped.
pub fn date(v: &str) -> String {
    let mut parts = v
        .trim()
        .split(|c: char| !c.is_ascii_digit() && c != '?')
        .filter(|p| !p.is_empty());
    let num = |p: Option<&str>, max: u32| {
        p.and_then(|p| p.parse::<u32>().ok()).filter(|&n| n > 0 && n <= max)
    };
    let first = parts.next().unwrap_or("");
    if first.len() == 8 && first.parse::<u32>().is_ok() {
        return format!("{}.{}.{}", &first[..4], &first[4..6], &first[6..]);
    }
    if first.len() != 4 {
        // "17.05.2024"
        let (m, y) = (parts.next(), parts.next());
        return match (num(Some(first), 31), num(m, 12), num(y, 2999)) {
            (Some(d), Some(m), Some(y)) if y > 999 => format!("{y:04}.{m:02}.{d:02}"),
            _ => String::new(),
        };
    }
    let Some(y) = num(Some(first), 2999) else { return String::new() };
    let mut out = format!("{y:04}");
    if let Some(m) = num(parts.next(), 12) {
        out += &format!(".{m:02}");
        if let Some(d) = num(parts.next(), 31) {
            out += &format!(".{d:02}");
        }
    }
    out
}

fn elo(v: &str) -> u16 {
    let n: String = v.trim().chars().take_while(char::is_ascii_digit).collect();
    n.parse::<u16>().ok().filter(|n| (100..4096).contains(n)).unwrap_or(0)
}

fn result(v: &str) -> u8 {
    match v.trim() {
        "1-0" | "2-0" | "1-0F" | "+-" => 1,
        "0-1" | "0-2" | "0-1F" | "-+" => 2,
        "1/2-1/2" | "1-1" | "1/2" | "½-½" => 3,
        _ => 0,
    }
}

// ----------------------------------------------------------------- PGN

/// The tags of a game and the place its moves begin.
fn pgn_tags(text: &str) -> (Vec<(String, String)>, usize) {
    let mut tags = vec![];
    let mut at = 0;
    let b = text.as_bytes();
    loop {
        while at < b.len() && b[at].is_ascii_whitespace() {
            at += 1;
        }
        if b.get(at) != Some(&b'[') {
            return (tags, at);
        }
        let rest = &text[at + 1..];
        let Some(q) = rest.find('"') else { return (tags, at) };
        let name = rest[..q].trim();
        if name.is_empty() || !name.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'_') {
            return (tags, at);
        }
        // A quote inside a value is often left without its backslash: the
        // value ends at the last one of the line before "]".
        let line = rest.find('\n').map_or(rest, |n| &rest[..n]).trim_end();
        let (value, len) = match line.strip_suffix("\"]") {
            Some(l) if l.len() > q && !l[q + 1..].contains("\"]") => {
                (&l[q + 1..], line.len())
            }
            _ => {
                let mut end = q + 1;
                let r = rest.as_bytes();
                while end < r.len() && r[end] != b'"' {
                    end += if r[end] == b'\\' { 2 } else { 1 };
                }
                let Some(close) = rest.get(end..).and_then(|x| x.find(']')) else {
                    return (tags, at);
                };
                (&rest[q + 1..end], end + close + 1)
            }
        };
        let value = if value.contains('\\') {
            value.replace("\\\"", "\"").replace("\\\\", "\\")
        } else {
            value.to_string()
        };
        tags.push((name.to_string(), value));
        at += 1 + len;
    }
}

fn get<'a>(tags: &'a [(String, String)], k: &str) -> Option<&'a str> {
    tags.iter().find(|t| t.0.eq_ignore_ascii_case(k)).map(|t| t.1.as_str())
}

/// The rules the tags name; an error for a game we do not have.
fn tag_rules(tags: &[(String, String)]) -> Result<Option<Rules>, Refused> {
    if let Some(v) = get(tags, "Variant") {
        let k: String =
            v.to_lowercase().chars().filter(|c| c.is_ascii_alphanumeric()).collect();
        return Ok(Some(match k.as_str() {
            "" | "standard" | "chess" | "fromposition" | "normal" => Chess,
            "chess960" | "fischerandom" | "fischerrandom" | "freestylechess" | "freestyle" => Chess960,
            "threecheck" | "3check" => ThreeCheck,
            "kingofthehill" | "koth" => KingOfTheHill,
            "giveaway" | "losers" | "suicide" | "antichess" => Antichess,
            "crazyhouse" | "zh" => Crazyhouse,
            "racingkings" | "race" => RacingKings,
            "capablancachess" => Capablanca,
            "awale" | "awari" => Oware,
            "chinesechess" => Xiangqi,
            "turkishdraughts" | "dama" => TurkishDraughts,
            "internationaldraughts" | "draughts" => InternationalDraughts,
            "ninemensmorris" => Morris,
            "standardgomoku" => GomokuStd,
            _ => match Rules::from_id(&k) {
                Some(r) => r,
                None => return Err(Refused::OtherGame(v.into())),
            },
        }));
    }
    if let Some(t) = get(tags, "GameType") {
        let n: String = t.chars().take_while(char::is_ascii_digit).collect();
        return Ok(Some(match n.as_str() {
            "20" => InternationalDraughts,
            "21" => Checkers,
            "30" => TurkishDraughts,
            "0" | "1" | "" => Chess,
            _ => return Err(Refused::OtherGame(format!("GameType {n}"))),
        }));
    }
    let xq = get(tags, "Game").is_some_and(|g| {
        let g = g.to_lowercase();
        g.contains("chinese chess") || g.contains("xiangqi")
    }) || get(tags, "Format").is_some_and(|f| matches!(f, "ICCS" | "WXF" | "iccs" | "wxf"))
        || get(tags, "Red").is_some();
    Ok(xq.then_some(Xiangqi))
}

fn raw_pgn(text: &str, game: Option<&'static Game>) -> Result<Raw, Refused> {
    let (tags, at) = pgn_tags(text);
    let told = tag_rules(&tags)?;
    let rules = match (told, game) {
        (Some(r), _) => r,
        (None, Some(g)) => g.rules[0],
        (None, None) => Chess,
    };
    let (tokens, notes, last) = pgn_moves(&text[at..], rules);
    let set = |k: &str| get(&tags, k).map(str::trim).filter(|v| !v.is_empty());
    let start = match set("Position").or(set("FEN")) {
        Some(t) => match position::read(rules, t) {
            Some(s) => Some(s),
            None => return bad(format!("the position cannot be read: {t}")),
        },
        None => None,
    };
    let (p1, p2) = player_tags(rules);
    let mut rec = Record { notes, ..Record::default() };
    let elo_of = |p: &str| set(&format!("{p}Elo")).or(set(&format!("{p}Rating"))).map_or(0, elo);
    rec.elo = [elo_of(p1), elo_of(p2)];
    let p1e = [format!("{p1}Elo"), format!("{p2}Elo")];
    for (k, v) in &tags {
        let v = v.trim();
        match k.as_str() {
            _ if k == p1 => rec.first = clean(v).into(),
            _ if k == p2 => rec.second = clean(v).into(),
            _ if (k == &p1e[0] && rec.elo[0] > 0) || (k == &p1e[1] && rec.elo[1] > 0) => {}
            "Event" => rec.event = clean(v).into(),
            "Date" => rec.date = date(v),
            "UTCDate" if rec.date.is_empty() => rec.date = date(v),
            "Result" => rec.result = result(v),
            "ECO" => rec.eco = clean(v).into(),
            "Opening" => rec.opening = clean(v).into(),
            "Variant" | "GameType" | "FEN" | "SetUp" | "Position" | "Game" | "Format" | "UTCDate" => {}
            _ if clean(v).is_empty() => {}
            _ => rec.tags.push((k.clone(), v.into())),
        }
    }
    if rec.result == 0 {
        rec.result = last;
    }
    Ok(Raw { rules, rec, start, tokens })
}

/// Comments without the clocks and evaluations programs write in them.
fn comment(c: &str) -> String {
    let mut out = String::new();
    let mut rest = c;
    while let Some(i) = rest.find("[%") {
        out += &rest[..i];
        match rest[i..].find(']') {
            Some(j) => rest = &rest[i + j + 1..],
            None => {
                rest = "";
                break;
            }
        }
    }
    out += rest;
    out.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// The main line, the annotated text when there is something in it, and
/// the result at the end.
fn pgn_moves(body: &str, rules: Rules) -> (Vec<String>, Option<String>, u8) {
    let b = body.as_bytes();
    let mut tokens = vec![];
    // Built again piece by piece, without clocks.
    let mut notes = String::new();
    let mut noted = false;
    let mut last = 0;
    let mut depth = 0;
    let mut i = 0;
    let push = |n: &mut String, t: &str| {
        if !n.is_empty() && !n.ends_with('(') && t != ")" {
            n.push(' ');
        }
        n.push_str(t);
    };
    while i < b.len() {
        match b[i] {
            c if c.is_ascii_whitespace() => i += 1,
            b'{' => {
                let end = body[i..].find('}').map_or(b.len(), |e| i + e);
                let c = comment(&body[i + 1..end]);
                if !c.is_empty() {
                    noted = true;
                    push(&mut notes, &format!("{{{c}}}"));
                }
                i = end + 1;
            }
            b';' => {
                let end = body[i..].find('\n').map_or(b.len(), |e| i + e);
                let c = comment(&body[i + 1..end].replace(['{', '}'], ""));
                if !c.is_empty() {
                    noted = true;
                    push(&mut notes, &format!("{{{c}}}"));
                }
                i = end;
            }
            b'%' if i == 0 || b[i - 1] == b'\n' => {
                i = body[i..].find('\n').map_or(b.len(), |e| i + e);
            }
            b'(' => {
                depth += 1;
                noted = true;
                push(&mut notes, "(");
                i += 1;
            }
            b')' => {
                if depth > 0 {
                    depth -= 1;
                    push(&mut notes, ")");
                }
                i += 1;
            }
            _ => {
                let from = i;
                while i < b.len()
                    && !b[i].is_ascii_whitespace()
                    && !matches!(b[i], b'{' | b'(' | b')' | b';')
                {
                    i += 1;
                }
                let t = &body[from..i];
                let digits = t.bytes().take_while(u8::is_ascii_digit).count();
                let dots = t[digits..].bytes().take_while(|&c| c == b'.').count();
                let mut mv = t;
                if dots > 0 || t.starts_with('…') {
                    mv = t[digits + dots..].trim_start_matches('…');
                    // Our own numbers are written again on export.
                    push(&mut notes, &t[..t.len() - mv.len()]);
                    if mv.is_empty() {
                        continue;
                    }
                }
                let zero = matches!(mv, "0-0" | "0-0-0") && rules.is_chess();
                if matches!(mv, "*" | "1-0" | "0-1" | "1/2-1/2" | "2-0" | "0-2" | "1-1" | "0-0" | "1/2" | "½-½")
                    && !zero
                {
                    if depth == 0 {
                        last = result(mv);
                    }
                    continue;
                }
                if mv.starts_with('$') {
                    noted = true;
                    push(&mut notes, mv);
                    continue;
                }
                let plain = mv.trim_end_matches(['!', '?', '□', '±', '∓']);
                if plain.len() < mv.len() {
                    noted = true;
                }
                push(&mut notes, mv);
                if depth == 0 && !plain.is_empty() && !matches!(plain, "e.p." | "ep" | "N" | "+-" | "-+" | "=") {
                    tokens.push(plain.to_string());
                }
            }
        }
    }
    while depth > 0 {
        notes.push(')');
        depth -= 1;
    }
    (tokens, noted.then_some(notes), last)
}

// ----------------------------------------------------------------- SGF

const SGF_TAGS: [(&str, &str); 18] = [
    ("RO", "Round"),
    ("PC", "Site"),
    ("BR", "BlackRank"),
    ("WR", "WhiteRank"),
    ("BT", "BlackTeam"),
    ("WT", "WhiteTeam"),
    ("RE", "Score"),
    ("KM", "Komi"),
    ("RU", "Rules"),
    ("HA", "Handicap"),
    ("TM", "Time"),
    ("OT", "Overtime"),
    ("GN", "GameName"),
    ("AN", "Annotator"),
    ("SO", "Source"),
    ("CP", "Copyright"),
    ("GC", "Comment"),
    ("US", "User"),
];

type Node = Vec<(String, Vec<String>)>;

/// The nodes of the main line, the end of the first node in the text and
/// whether there is a variation.
fn sgf_line(text: &str) -> (Vec<Node>, usize, bool) {
    let b = text.as_bytes();
    let mut nodes: Vec<Node> = vec![];
    let mut root_end = 0;
    let mut branches = false;
    // Depth at which something is skipped: siblings of the first variation.
    let (mut depth, mut closed) = (0i32, i32::MAX);
    let mut skip = false;
    let mut i = 0;
    while i < b.len() {
        match b[i] {
            b'(' => {
                depth += 1;
                if depth > closed {
                    skip = true;
                    branches = true;
                }
                if nodes.len() == 1 && root_end == 0 {
                    root_end = i;
                }
                i += 1;
            }
            b')' => {
                depth -= 1;
                closed = closed.min(depth);
                i += 1;
            }
            b';' => {
                if !skip {
                    if nodes.len() == 1 && root_end == 0 {
                        root_end = i;
                    }
                    nodes.push(vec![]);
                }
                i += 1;
            }
            c if c.is_ascii_alphabetic() => {
                let from = i;
                while i < b.len() && b[i].is_ascii_alphabetic() {
                    i += 1;
                }
                // FF[1..3] allowed small letters in the names.
                let name: String =
                    text[from..i].chars().filter(char::is_ascii_uppercase).collect();
                let mut values = vec![];
                loop {
                    while i < b.len() && b[i].is_ascii_whitespace() {
                        i += 1;
                    }
                    if b.get(i) != Some(&b'[') {
                        break;
                    }
                    i += 1;
                    let start = i;
                    let mut esc = false;
                    while i < b.len() && b[i] != b']' {
                        if b[i] == b'\\' {
                            esc = true;
                            i += 1;
                        }
                        i += 1;
                    }
                    let v = text.get(start..i.min(b.len())).unwrap_or("");
                    values.push(if esc {
                        let mut o = String::new();
                        let mut it = v.chars();
                        while let Some(c) = it.next() {
                            match c {
                                '\\' => o.extend(it.next().filter(|c| *c != '\n')),
                                c => o.push(c),
                            }
                        }
                        o
                    } else {
                        v.to_string()
                    });
                    i += 1;
                }
                if !skip && !values.is_empty() {
                    if let Some(n) = nodes.last_mut() {
                        n.push((name, values));
                    }
                }
            }
            _ => i += 1,
        }
    }
    (nodes, if root_end == 0 { text.len() } else { root_end }, branches)
}

fn sgf_point(v: &str, n: usize) -> Option<usize> {
    let b = v.trim().as_bytes();
    if b.len() != 2 {
        return None;
    }
    let (c, r) = (b[0].wrapping_sub(b'a') as usize, b[1].wrapping_sub(b'a') as usize);
    (c < n && r < n).then_some(r * n + c)
}

fn raw_sgf(text: &str) -> Result<Raw, Refused> {
    let (nodes, root_end, branches) = sgf_line(text);
    let Some(root) = nodes.first() else { return bad("no game in it") };
    let prop = |k: &str| root.iter().find(|p| p.0 == k).map(|p| p.1[0].trim());
    let gm = prop("GM").unwrap_or("1");
    let size: usize = prop("SZ").and_then(|s| s.split(':').next()?.parse().ok()).unwrap_or(19);
    let rules = match (gm, size) {
        ("1", 9) => Go9,
        ("1", 13) => Go13,
        ("1", 19) => Go19,
        ("1", n) => return bad(format!("a board of {n} x {n}")),
        ("4", 15) => Gomoku,
        ("4", n) => return bad(format!("a gomoku board of {n} x {n}")),
        _ => return Err(Refused::OtherGame(format!("GM[{gm}]"))),
    };
    let mut rec = Record::default();
    rec.first = clean(prop("PB").unwrap_or("")).into();
    rec.second = clean(prop("PW").unwrap_or("")).into();
    rec.event = clean(prop("EV").unwrap_or("")).into();
    rec.date = date(prop("DT").unwrap_or(""));
    let re = prop("RE").unwrap_or("");
    rec.result = match re.as_bytes() {
        [b'B' | b'b', b'+', ..] => 1,
        [b'W' | b'w', b'+', ..] => 2,
        [b'0'] => 3,
        _ if re.to_lowercase().starts_with("draw") || re.eq_ignore_ascii_case("jigo") => 3,
        _ => 0,
    };
    for (i, k) in ["BR", "WR"].into_iter().enumerate() {
        // "9d" stays a rank; a plain number is a rating.
        rec.elo[i] = prop(k).filter(|v| v.len() >= 3 && v.parse::<f32>().is_ok()).map_or(0, elo);
    }
    for (k, name) in SGF_TAGS {
        let known = (k == "BR" && rec.elo[0] > 0) || (k == "WR" && rec.elo[1] > 0);
        if let Some(v) = prop(k).filter(|v| !clean(v).is_empty() && !known) {
            rec.tags.push((name.into(), v.into()));
        }
    }
    if let Some(c) = prop("C").filter(|c| !c.is_empty()) {
        rec.tags.push(("RootComment".into(), c.into()));
    }
    // Stones on the board before the first move.
    let mut s = State::empty(rules);
    let mut set_up = false;
    let mut side = None;
    let mut tokens: Vec<(u8, String)> = vec![];
    let mut noted = branches;
    for (i, node) in nodes.iter().enumerate() {
        for (k, values) in node {
            let sign = match k.as_str() {
                "AB" => 1i8,
                "AW" => -1,
                "AE" => 0,
                "PL" => {
                    side = Some(u8::from(!values[0].trim().to_uppercase().starts_with('B')));
                    continue;
                }
                "B" | "W" => {
                    let c = u8::from(k == "W");
                    let v = values[0].trim();
                    let t = if v.is_empty() || (v == "tt" && size <= 19) {
                        "pass".into()
                    } else {
                        match sgf_point(v, size) {
                            Some(x) => rules.square_name(x),
                            None => return bad(format!("move {}: {k}[{v}]", tokens.len() + 1)),
                        }
                    };
                    tokens.push((c, t));
                    continue;
                }
                "C" | "N" | "LB" | "TR" | "SQ" | "MA" | "CR" if i > 0 => {
                    noted = true;
                    continue;
                }
                _ => continue,
            };
            if !tokens.is_empty() {
                return bad("stones are set during the game");
            }
            set_up = true;
            for v in values {
                let (a, z) = v.split_once(':').unwrap_or((v, v));
                let (Some(a), Some(z)) = (sgf_point(a, size), sgf_point(z, size)) else {
                    return bad(format!("{k}[{v}]"));
                };
                for r in a / size..=z / size {
                    for c in a % size..=z % size {
                        s.board[r * size + c] = sign;
                    }
                }
            }
        }
    }
    // Handicap stones written as moves: Black before White's first.
    let run = tokens.iter().take_while(|t| t.0 == 0).count();
    if run > 1 && !set_up && rules.is_go() && tokens.len() > run {
        for (_, t) in tokens.drain(..run) {
            if let Some(x) = rules.square(&t) {
                s.board[x] = 1;
            }
        }
        set_up = true;
        noted = false;
    }
    let first = tokens.first().map(|t| t.0);
    s.side = first.or(side).unwrap_or(0);
    s.ply = s.side as u32;
    let start = (set_up || s.side == 1).then_some(s);
    // The same colour twice: the other one passed.
    let mut turn = first.unwrap_or(0);
    let mut list = Vec::with_capacity(tokens.len());
    for (c, t) in tokens {
        if c != turn {
            if !rules.is_go() {
                return bad(format!("move {}: the same colour twice", list.len() + 1));
            }
            list.push("pass".to_string());
        }
        list.push(t);
        turn = c ^ 1;
    }
    if noted {
        let end = text.trim_end().trim_end_matches(')').len();
        // One bracket closes the game; the rest belong to variations.
        let end = text.trim_end().len().saturating_sub(1).max(end.min(text.len()));
        rec.notes = text.get(root_end..end).map(|t| t.trim().to_string());
    }
    Ok(Raw { rules, rec, start, tokens: list })
}

fn raw_psq(text: &str) -> Result<Raw, Refused> {
    let mut lines = text.lines();
    let head = lines.next().unwrap_or("");
    if !head.contains("15x15") {
        return bad(format!("a board other than 15 x 15 ({head})"));
    }
    let mut rec = Record::default();
    let mut tokens = vec![];
    let mut names = vec![];
    for l in lines {
        let n: Vec<usize> = l.split(',').filter_map(|x| x.trim().parse().ok()).collect();
        if n.len() >= 2 && names.is_empty() {
            if !(1..=15).contains(&n[0]) || !(1..=15).contains(&n[1]) {
                return bad(format!("move {}: {l}", tokens.len() + 1));
            }
            tokens.push(Gomoku.square_name((n[1] - 1) * 15 + n[0] - 1));
        } else if !l.trim().is_empty() && l.trim().parse::<i32>().is_err() && !l.contains(',') {
            let name = l.rsplit(['\\', '/']).next().unwrap_or(l).trim();
            names.push(name.trim_end_matches(".zip").trim_end_matches(".exe").to_string());
        }
    }
    let mut names = names.into_iter();
    rec.first = names.next().unwrap_or_default();
    rec.second = names.next().unwrap_or_default();
    // The file does not say who won; five in a row does.
    let mut s = Gomoku.initial();
    for t in &tokens {
        match s.parse(t) {
            Some(m) => s = s.play(&m),
            None => break,
        }
    }
    if s.flag {
        rec.result = if s.side == 1 { 1 } else { 2 };
    }
    Ok(Raw { rules: Gomoku, rec, start: None, tokens })
}

// --------------------------------------------------------------- shogi

fn kif_piece(p: &str) -> u8 {
    match p {
        "歩" => 8,
        "香" => 7,
        "桂" => 6,
        "銀" => 5,
        "金" => 4,
        "角" => 3,
        "飛" => 2,
        "玉" | "王" => 1,
        "と" => 16,
        "成香" | "杏" => 15,
        "成桂" | "圭" => 14,
        "成銀" | "全" => 13,
        "馬" => 11,
        "龍" | "竜" => 10,
        _ => 0,
    }
}

const CSA: [&str; 17] = [
    "", "OU", "HI", "KA", "KI", "GI", "KE", "KY", "FU", "", "RY", "UM", "", "NG", "NK", "NY", "TO",
];

fn digit(c: char) -> usize {
    for set in ["123456789", "１２３４５６７８９", "一二三四五六七八九"] {
        if let Some(i) = set.chars().position(|x| x == c) {
            return i + 1;
        }
    }
    0
}

fn shogi_sq(file: usize, rank: usize) -> Option<usize> {
    ((1..=9).contains(&file) && (1..=9).contains(&rank)).then(|| (rank - 1) * 9 + 9 - file)
}

/// A move in USI ("7g7f"), CSA ("+7776FU") or KIF ("７六歩(77)").
fn shogi_token(s: &State, t: &str, prev: i16) -> Option<Move> {
    if let Some(m) = shogi::parse(s, t) {
        return Some(m);
    }
    if t.is_ascii() {
        // CSA
        let b = t.strip_prefix(['+', '-']).unwrap_or(t);
        if b.len() < 6 {
            return None;
        }
        let d: Vec<usize> = b[..4].chars().map(|c| c.to_digit(10).unwrap_or(0) as usize).collect();
        let kind = CSA.iter().position(|c| *c == &b[4..6]).filter(|&k| k > 0)? as i8;
        let to = shogi_sq(d[2], d[3])?;
        if d[0] == 0 {
            return shogi::find(s, None, kind as u8, to, false);
        }
        let from = shogi_sq(d[0], d[1])?;
        let before = s.board[from] * s.sign();
        return shogi::find(s, Some(from), 0, to, kind == before + 8);
    }
    let mut c = t.chars().filter(|c| !matches!(c, '　' | ' ' | '▲' | '△' | '☗' | '☖')).peekable();
    let to = if c.peek() == Some(&'同') {
        c.next();
        usize::try_from(prev).ok()?
    } else {
        shogi_sq(digit(c.next()?), digit(c.next()?))?
    };
    let rest: String = c.collect();
    let (rest, origin) = match rest.split_once('(') {
        Some((a, o)) => {
            let mut o = o.chars();
            (a.to_string(), shogi_sq(digit(o.next()?), digit(o.next()?)))
        }
        None => (rest, None),
    };
    let drop = rest.contains('打');
    let stay = rest.contains("不成") || rest.ends_with('生');
    let mut name = rest.replace(['打', '生'], "").replace("不成", "");
    let mut promote = false;
    if name.chars().count() > 1 && name.ends_with('成') {
        name.truncate(name.len() - '成'.len_utf8());
        promote = !stay;
    }
    // KI2: 右左直上寄引 tell twins apart.
    let marks: Vec<char> = name.chars().filter(|c| "右左直上寄引".contains(*c)).collect();
    name.retain(|c| !"右左直上寄引".contains(c));
    let kind = kif_piece(&name);
    if kind == 0 {
        return None;
    }
    if drop {
        return shogi::find(s, None, kind, to, false);
    }
    if let Some(from) = origin {
        return (s.board[from] * s.sign() == kind as i8)
            .then(|| shogi::find(s, Some(from), 0, to, promote))
            .flatten();
    }
    let mut hits: Vec<Move> = (0..81)
        .filter(|&f| s.board[f] * s.sign() == kind as i8)
        .filter_map(|f| shogi::find(s, Some(f), 0, to, promote))
        .collect();
    if hits.is_empty() {
        return shogi::find(s, None, kind, to, false);
    }
    let (tr, tc) = ((to / 9) as i32, (to % 9) as i32);
    let d = s.sign() as i32;
    for m in marks {
        let rel = |x: &Move| {
            let f = x.from as i32;
            // From the mover's side: rows towards him, columns to his right.
            ((f / 9 - tr) * d, (f % 9 - tc) * d)
        };
        let right = hits.iter().map(|x| rel(x).1).max()?;
        let left = hits.iter().map(|x| rel(x).1).min()?;
        hits.retain(|x| {
            let (r, c) = rel(x);
            match m {
                '右' => c == right,
                '左' => c == left,
                '直' => c == 0 && r == 1,
                '上' => r > 0,
                '寄' => r == 0,
                _ => r < 0,
            }
        });
        if hits.is_empty() {
            return None;
        }
    }
    (hits.len() == 1).then(|| hits.remove(0))
}

/// The pieces the stronger side gives away.
fn handicap(name: &str) -> Option<State> {
    let off: &[usize] = match name {
        "香落ち" => &[8],
        "右香落ち" => &[0],
        "角落ち" => &[16],
        "飛車落ち" | "飛落ち" => &[10],
        "飛香落ち" => &[10, 8],
        "二枚落ち" => &[10, 16],
        "三枚落ち" => &[10, 16, 0],
        "四枚落ち" => &[10, 16, 0, 8],
        "五枚落ち" => &[10, 16, 0, 8, 1],
        "六枚落ち" => &[10, 16, 0, 8, 1, 7],
        "八枚落ち" => &[10, 16, 0, 8, 1, 7, 2, 6],
        "十枚落ち" => &[10, 16, 0, 8, 1, 7, 2, 6, 3, 5],
        _ => return None,
    };
    let mut s = Shogi.initial();
    for &x in off {
        s.board[x] = 0;
    }
    s.side = 1;
    s.ply = 1;
    Some(s)
}

fn kanji_number(t: &str) -> u8 {
    let one = |c: char| "一二三四五六七八九".chars().position(|x| x == c).map_or(0, |i| i as u8 + 1);
    match t.strip_prefix('十') {
        Some(r) => 10 + r.chars().next().map_or(0, one),
        None => t.chars().next().map_or(1, one).max(1),
    }
}

/// The board diagram of a KIF file.
fn kif_board(text: &str) -> Option<State> {
    let rows: Vec<&str> = text
        .lines()
        .map(str::trim_end)
        .filter(|l| l.starts_with('|') && l.chars().last().is_some_and(|c| "一二三四五六七八九".contains(c)))
        .collect();
    if rows.len() != 9 {
        return None;
    }
    let mut s = State::empty(Shogi);
    for (r, row) in rows.iter().enumerate() {
        let cells: Vec<char> = row[1..row.rfind('|')?].chars().collect();
        if cells.len() < 18 {
            return None;
        }
        for c in 0..9 {
            let p = cells[c * 2 + 1];
            if p == '・' {
                continue;
            }
            let t = kif_piece(&p.to_string()) as i8;
            if t == 0 {
                return None;
            }
            s.board[r * 9 + c] = if cells[c * 2] == 'v' { -t } else { t };
        }
    }
    for (i, names) in [["先手", "下手"], ["後手", "上手"]].into_iter().enumerate() {
        for l in text.lines() {
            let Some((k, v)) = l.split_once('：') else { continue };
            if !(names.iter().any(|n| k.starts_with(n)) && k.ends_with("持駒")) {
                continue;
            }
            for part in v.split_whitespace() {
                let mut c = part.chars();
                let t = kif_piece(&c.next()?.to_string());
                if (2..=8).contains(&t) {
                    s.hands[i][t as usize] = kanji_number(c.as_str());
                }
            }
        }
    }
    s.side = u8::from(text.lines().any(|l| matches!(l.trim(), "後手番" | "上手番")));
    s.ply = s.side as u32;
    Some(s)
}

fn raw_kif(text: &str) -> Result<Raw, Refused> {
    let mut rec = Record::default();
    let mut start = kif_board(text);
    let mut tokens: Vec<String> = vec![];
    let (mut over, mut noted) = (false, false);
    let mut body = None;
    let mut at = 0;
    let ki2 = |l: &str| l.starts_with(['▲', '△', '☗', '☖']);
    for full in text.split_inclusive('\n') {
        let here = at;
        at += full.len();
        let l = full.trim_end();
        if l.starts_with("手数") || (body.is_none() && ki2(l)) {
            body = Some(here);
        }
        if l.starts_with('*') || l.starts_with("変化：") {
            noted |= l.len() > 1;
            // Variations come after the main line.
            if l.starts_with("変化：") {
                break;
            }
            continue;
        }
        if let Some(i) = l.find("まで") {
            let r = &l[i..];
            if r.contains("の勝ち") {
                rec.result = if r.contains("先手") || r.contains("下手") { 1 } else { 2 };
            } else if r.contains("千日手") || r.contains("持将棋") {
                rec.result = 3;
            }
            continue;
        }
        if l.starts_with('#') || l.starts_with('|') || l.starts_with('+') {
            continue;
        }
        if let Some((k, v)) = l.split_once(['：', ':']).filter(|(k, _)| !k.starts_with([' ', '1'])) {
            let v = v.trim_matches([' ', '　']);
            match k {
                "先手" | "下手" => rec.first = v.into(),
                "後手" | "上手" => rec.second = v.into(),
                "棋戦" => rec.event = v.into(),
                "開始日時" | "対局日" => rec.date = date(v),
                "戦型" => rec.opening = v.into(),
                "手合割" if start.is_none() => start = handicap(v),
                "場所" if !v.is_empty() => rec.tags.push(("Site".into(), v.into())),
                "持ち時間" if !v.is_empty() => rec.tags.push(("Time".into(), v.into())),
                _ => {}
            }
            continue;
        }
        if over {
            continue;
        }
        if ki2(l) {
            for t in l.split(['▲', '△', '☗', '☖']) {
                let t = t.trim_matches([' ', '　']);
                if !t.is_empty() {
                    tokens.push(t.into());
                }
            }
            continue;
        }
        // "  12 ７六歩(77)   ( 0:03/00:00:12)"
        let t = l.trim_start();
        let n = t.bytes().take_while(u8::is_ascii_digit).count();
        if n == 0 || !t[n..].starts_with([' ', '　']) {
            continue;
        }
        let mv = t[n..].trim_start();
        let start_side = start.as_ref().map_or(0, |s| s.side as usize);
        let mover = ((tokens.len() + start_side) % 2) as u8;
        let end: Option<u8> = ["投了", "詰み", "切れ負け", "反則負け", "反則勝ち", "入玉", "千日手", "持将棋", "中断", "不詰", "不戦敗"]
            .into_iter()
            .position(|x| mv.starts_with(x))
            .map(|i| match i {
                0..=3 | 10 => 2 - mover,
                4 | 5 => mover + 1,
                6 | 7 => 3,
                _ => 0,
            });
        if let Some(r) = end {
            rec.result = r;
            over = true;
            continue;
        }
        // The time after the move is not part of it.
        let mv = if mv.starts_with('同') {
            let rest = mv['同'.len_utf8()..].trim_start_matches([' ', '　']);
            format!("同{}", rest.split([' ', '　']).next().unwrap_or(""))
        } else {
            mv.split([' ', '　']).next().unwrap_or("").to_string()
        };
        tokens.push(mv.trim_end_matches('+').into());
    }
    if noted {
        rec.notes = body.map(|b| text[b..].trim_end().to_string());
    }
    Ok(Raw { rules: Shogi, rec, start, tokens })
}

fn raw_csa(text: &str) -> Result<Raw, Refused> {
    let mut rec = Record::default();
    let mut tokens: Vec<String> = vec![];
    let mut s = State::empty(Shogi);
    let mut set_up = false;
    let kind = |k: &str| CSA.iter().position(|c| *c == k).filter(|&k| k > 0);
    for l in text.lines().flat_map(|l| {
        if l.starts_with(['\'', '$', 'N']) { vec![l] } else { l.split(',').collect() }
    }) {
        let l = l.trim_end();
        let b = l.as_bytes();
        let mover = ((tokens.len() + s.side as usize) % 2) as u8;
        if let Some(n) = l.strip_prefix("N+") {
            rec.first = n.into();
        } else if let Some(n) = l.strip_prefix("N-") {
            rec.second = n.into();
        } else if let Some(v) = l.strip_prefix("$EVENT:") {
            rec.event = v.into();
        } else if let Some(v) = l.strip_prefix("$START_TIME:") {
            rec.date = date(v);
        } else if let Some(v) = l.strip_prefix("$OPENING:") {
            rec.opening = v.into();
        } else if let Some(v) = l.strip_prefix("$SITE:") {
            rec.tags.push(("Site".into(), v.into()));
        } else if let Some(v) = l.strip_prefix("$TIME_LIMIT:") {
            rec.tags.push(("Time".into(), v.into()));
        } else if let Some(v) = l.strip_prefix("'black_rate:") {
            rec.elo[0] = v.rsplit(':').next().map_or(0, elo);
        } else if let Some(v) = l.strip_prefix("'white_rate:") {
            rec.elo[1] = v.rsplit(':').next().map_or(0, elo);
        } else if let Some(v) = l.strip_prefix("PI") {
            s = Shogi.initial();
            let v: Vec<char> = v.chars().collect();
            for p in v.chunks(4) {
                let sq = (p.len() == 4).then(|| shogi_sq(digit(p[0]), digit(p[1]))).flatten();
                let Some(sq) = sq else { return bad(l) };
                s.board[sq] = 0;
                set_up = true;
            }
        } else if b.len() > 2 && b[0] == b'P' && b[1].is_ascii_digit() {
            let r = (b[1] - b'1') as usize;
            for c in 0..9 {
                let cell = l.get(2 + c * 3..5 + c * 3).unwrap_or(" * ");
                if r > 8 || cell.starts_with(' ') {
                    continue;
                }
                let Some(t) = kind(&cell[1..]) else { return bad(l) };
                s.board[r * 9 + c] = if cell.starts_with('+') { t as i8 } else { -(t as i8) };
            }
            set_up = true;
        } else if l.starts_with("P+") || l.starts_with("P-") {
            let i = usize::from(b[1] == b'-');
            let mut v = &l[2..];
            while v.len() >= 4 && v.is_ascii() {
                if v[2..4] == *"AL" {
                    let mut full = [0u8, 0, 2, 2, 4, 4, 4, 4, 18];
                    for &p in s.board.iter() {
                        let t = p.unsigned_abs() as usize;
                        let t = if t > 8 { t - 8 } else { t };
                        full[t] = full[t].saturating_sub(1);
                    }
                    for t in 2..9 {
                        s.hands[i][t] = full[t].saturating_sub(s.hands[i ^ 1][t]);
                    }
                } else {
                    let Some(t) = kind(&v[2..4]) else { return bad(l) };
                    if &v[..2] == "00" {
                        if !(2..=8).contains(&t) {
                            return bad(l);
                        }
                        s.hands[i][t] += 1;
                    } else {
                        let c: Vec<usize> = v[..2].chars().map(digit).collect();
                        let Some(sq) = shogi_sq(c[0], c[1]) else { return bad(l) };
                        s.board[sq] = if i == 0 { t as i8 } else { -(t as i8) };
                    }
                }
                set_up = true;
                v = &v[4..];
            }
        } else if l == "+" || l == "-" {
            s.side = u8::from(l == "-");
            s.ply = s.side as u32;
        } else if l.starts_with(['+', '-']) && b.len() >= 7 {
            tokens.push(l.get(..7).unwrap_or(l).into());
        } else if let Some(e) = l.strip_prefix('%') {
            rec.result = match e {
                "TORYO" | "TIME_UP" | "TSUMI" => 2 - mover,
                "KACHI" => mover + 1,
                "ILLEGAL_MOVE" => mover + 1,
                "+ILLEGAL_ACTION" => 2,
                "-ILLEGAL_ACTION" => 1,
                "SENNICHITE" | "JISHOGI" | "HIKIWAKE" => 3,
                _ => rec.result,
            };
        } else if b.first() == Some(&b'\'') && b.get(1) == Some(&b'*') && b.len() > 2 && b[2] != b'*' {
            // Comments are kept as they are.
            rec.notes = Some(String::new());
        }
    }
    if rec.notes.is_some() {
        rec.notes = None;
        let c: Vec<&str> = text
            .lines()
            .filter(|l| l.starts_with("'*") && !l.starts_with("'**"))
            .map(|l| &l[2..])
            .collect();
        rec.tags.push(("Comment".into(), c.join("\n")));
    }
    let start = (set_up || s.side == 1).then(|| {
        if !set_up {
            let side = s.side;
            s = Shogi.initial();
            s.side = side;
            s.ply = side as u32;
        }
        s
    });
    Ok(Raw { rules: Shogi, rec, start, tokens })
}

fn raw_usi(text: &str) -> Result<Raw, Refused> {
    let t = text.trim().trim_start_matches("position ").trim();
    let (pos, moves) = t.split_once("moves").unwrap_or((t, ""));
    let pos = pos.trim();
    let start = if pos.is_empty() || pos.starts_with("startpos") {
        None
    } else {
        match position::read(Shogi, pos) {
            Some(s) => Some(s),
            None => return bad(format!("the position cannot be read: {pos}")),
        }
    };
    let mut rec = Record::default();
    let mut tokens: Vec<String> = moves.split_whitespace().map(String::from).collect();
    if tokens.last().is_some_and(|t| t == "resign") {
        tokens.pop();
        let side = start.as_ref().map_or(0, |s| s.side as usize);
        rec.result = 2 - ((tokens.len() + side) % 2) as u8;
    }
    Ok(Raw { rules: Shogi, rec, start, tokens })
}

// ------------------------------------------------------------- writing

fn tag_line(out: &mut String, k: &str, v: &str) {
    let v = v.replace('\\', "\\\\").replace('"', "\\\"").replace(['\n', '\r'], " ");
    *out += &format!("[{k} \"{v}\"]\n");
}

/// The record as a file of its game.
pub fn write(r: &Record) -> Result<String, String> {
    match r.rules() {
        x if x.is_go() => Ok(write_sgf(r)),
        Shogi => write_kif(r),
        x => Ok(write_pgn(r, x)),
    }
}

/// Between two games of one file.
pub fn separator(rules: Rules) -> &'static str {
    if rules.is_go() || rules == Shogi { "" } else { "\n" }
}

fn pgn_date(d: &str) -> String {
    match d.len() {
        0 => "????.??.??".into(),
        4 => format!("{d}.??.??"),
        7 => format!("{d}.??"),
        _ => d.into(),
    }
}

fn or_q(v: &str) -> &str {
    if v.is_empty() { "?" } else { v }
}

fn write_pgn(r: &Record, rules: Rules) -> String {
    let mut o = String::new();
    let (p1, p2) = player_tags(rules);
    if rules == Xiangqi {
        tag_line(&mut o, "Game", "Chinese Chess");
    }
    tag_line(&mut o, "Event", or_q(&r.event));
    if let Some(v) = r.tag("Site") {
        tag_line(&mut o, "Site", v);
    }
    tag_line(&mut o, "Date", &pgn_date(&r.date));
    if let Some(v) = r.tag("Round") {
        tag_line(&mut o, "Round", v);
    }
    tag_line(&mut o, p1, or_q(&r.first));
    tag_line(&mut o, p2, or_q(&r.second));
    let res = match (rules, r.result) {
        (InternationalDraughts, 1) => "2-0",
        (InternationalDraughts, 2) => "0-2",
        (InternationalDraughts, 3) => "1-1",
        _ => r.result_text(),
    };
    tag_line(&mut o, "Result", res);
    for (p, e) in [(p1, r.elo[0]), (p2, r.elo[1])] {
        if e > 0 {
            tag_line(&mut o, &format!("{p}Elo"), &e.to_string());
        }
    }
    if !r.eco.is_empty() {
        tag_line(&mut o, "ECO", &r.eco);
    }
    if !r.opening.is_empty() {
        tag_line(&mut o, "Opening", &r.opening);
    }
    match rules {
        Chess => {}
        Xiangqi => tag_line(&mut o, "Format", "ICCS"),
        Checkers => tag_line(&mut o, "GameType", "21"),
        InternationalDraughts => tag_line(&mut o, "GameType", "20"),
        TurkishDraughts => tag_line(&mut o, "GameType", "30"),
        _ => tag_line(&mut o, "Variant", &rules.pgn_name()),
    }
    let mut black = false;
    let mut number = 1;
    if let Some(p) = &r.start {
        if rules.is_chess() || rules.is_draughts() || matches!(rules, Xiangqi | Janggi) {
            if rules.is_chess() {
                tag_line(&mut o, "SetUp", "1");
                number = p.split(' ').next_back().and_then(|n| n.parse().ok()).unwrap_or(1);
            }
            tag_line(&mut o, "FEN", p);
        } else if let Some(s) = position::read(rules, p) {
            tag_line(&mut o, "Position", &position::code(&s));
        }
        black = position::read(rules, p).is_some_and(|s| s.side == 1);
    }
    for (k, v) in &r.tags {
        if k != "Site" && k != "Round" {
            tag_line(&mut o, k, v);
        }
    }
    o.push('\n');
    let mut line = 0;
    let mut put = |t: &str| {
        let n = t.chars().count();
        if line > 0 && line + n + 1 > 80 {
            o.push('\n');
            line = 0;
        } else if line > 0 {
            o.push(' ');
            line += 1;
        }
        o.push_str(t);
        line += n;
    };
    if let Some(n) = &r.notes {
        n.split(' ').for_each(&mut put);
    } else {
        let off = usize::from(black);
        for (i, m) in r.moves.iter().enumerate() {
            if (i + off) % 2 == 0 {
                put(&format!("{}.", number + (i + off) / 2));
            } else if i == 0 {
                put(&format!("{number}..."));
            }
            put(m);
        }
    }
    put(res);
    o.push('\n');
    o
}

fn write_sgf(r: &Record) -> String {
    let rules = r.rules();
    let n = rules.width();
    let esc = |v: &str| v.replace('\\', "\\\\").replace(']', "\\]");
    let point = |x: usize| format!("{}{}", (97 + (x % n) as u8) as char, (97 + (x / n) as u8) as char);
    let mut o = format!("(;GM[1]FF[4]CA[UTF-8]AP[bc-db]SZ[{n}]");
    let mut put = |k: &str, v: &str| {
        if !v.is_empty() {
            o += &format!("{k}[{}]", esc(v));
        }
    };
    put("PB", &r.first);
    put("PW", &r.second);
    put("EV", &r.event);
    put("DT", &r.date.replace('.', "-"));
    for (i, k) in ["BR", "WR"].into_iter().enumerate() {
        if r.elo[i] > 0 {
            put(k, &r.elo[i].to_string());
        }
    }
    for (k, name) in SGF_TAGS {
        // The score has to agree with the result, which may have been
        // corrected.
        if let Some(v) = r.tag(name).filter(|v| k != "RE" || score_fits(v, r.result)) {
            put(k, v);
        }
    }
    if !r.tag("Score").is_some_and(|v| score_fits(v, r.result)) {
        put("RE", ["", "B+", "W+", "0"][r.result.min(3) as usize]);
    }
    put("C", r.tag("RootComment").unwrap_or(""));
    let mut side = 0;
    if let Some(s) = r.start.as_ref().and_then(|p| position::read(rules, p)) {
        side = s.side as usize;
        for (k, c) in [("AB", 1), ("AW", -1)] {
            let v: String =
                (0..n * n).filter(|&x| s.board[x] == c).map(|x| format!("[{}]", point(x))).collect();
            if !v.is_empty() {
                o += k;
                o += &v;
            }
        }
        if side == 1 {
            o += "PL[W]";
        }
    }
    if let Some(t) = &r.notes {
        o.push('\n');
        o += t;
    } else {
        for (i, m) in r.moves.iter().enumerate() {
            if i % 12 == 0 {
                o.push('\n');
            }
            let c = if (i + side) % 2 == 0 { 'B' } else { 'W' };
            let p = rules.square(m).map(point).unwrap_or_default();
            o += &format!(";{c}[{p}]");
        }
    }
    o += ")\n";
    o
}

fn score_fits(v: &str, result: u8) -> bool {
    match v.as_bytes().first() {
        Some(b'B' | b'b') => result == 1,
        Some(b'W' | b'w') => result == 2,
        _ => result == 3 || result == 0,
    }
}

const KIF: [&str; 17] = [
    "", "玉", "飛", "角", "金", "銀", "桂", "香", "歩", "", "龍", "馬", "", "成銀", "成桂", "成香", "と",
];
const KIF_BOARD: [&str; 17] = [
    "", "玉", "飛", "角", "金", "銀", "桂", "香", "歩", "", "龍", "馬", "", "全", "圭", "杏", "と",
];
const WIDE: [&str; 10] = ["", "１", "２", "３", "４", "５", "６", "７", "８", "９"];
const KANJI: [&str; 19] = [
    "", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十", "十一", "十二", "十三", "十四", "十五",
    "十六", "十七", "十八",
];

fn write_kif_board(s: &State) -> String {
    let hand = |i: usize| {
        let v: Vec<String> = (2..=8)
            .filter(|&t| s.hands[i][t] > 0)
            .map(|t| {
                let n = s.hands[i][t].min(18) as usize;
                format!("{}{}", KIF_BOARD[t], if n > 1 { KANJI[n] } else { "" })
            })
            .collect();
        if v.is_empty() { "なし".to_string() } else { v.join("　") }
    };
    let mut o = format!(
        "後手の持駒：{}\n  ９ ８ ７ ６ ５ ４ ３ ２ １\n+---------------------------+\n",
        hand(1)
    );
    for r in 0..9 {
        o.push('|');
        for c in 0..9 {
            let p = s.board[r * 9 + c];
            if p == 0 {
                o += " ・";
            } else {
                o.push(if p < 0 { 'v' } else { ' ' });
                o += KIF_BOARD[p.unsigned_abs() as usize];
            }
        }
        o += &format!("|{}\n", KANJI[r + 1]);
    }
    o += &format!("+---------------------------+\n先手の持駒：{}\n", hand(0));
    if s.side == 1 {
        o += "後手番\n";
    }
    o
}

fn write_kif(r: &Record) -> Result<String, String> {
    let mut o = String::from("# ---- BoardCraft ----\n");
    let mut head = |k: &str, v: &str| {
        if !v.is_empty() {
            o += &format!("{k}：{}\n", v.replace('\n', " "));
        }
    };
    head("開始日時", &r.date.replace('.', "/"));
    head("棋戦", &r.event);
    head("場所", r.tag("Site").unwrap_or(""));
    head("持ち時間", r.tag("Time").unwrap_or(""));
    head("戦型", &r.opening);
    let mut s = r.first_state().ok_or("the first position cannot be read")?;
    if r.start.is_some() {
        o += &write_kif_board(&s);
    } else {
        o += "手合割：平手\n";
    }
    o += &format!("先手：{}\n後手：{}\n", r.first, r.second);
    if let Some(n) = &r.notes {
        o += n;
        o.push('\n');
        return Ok(o);
    }
    o += "手数----指手---------消費時間--\n";
    let mut prev = -1;
    for (i, t) in r.moves.iter().enumerate() {
        let m = s.parse(t).ok_or_else(|| format!("move {}: {t}", i + 1))?;
        o += &format!("{:>4} {}\n", i + 1, kif_move(&s, &m, prev));
        s = s.play(&m);
        prev = m.to;
    }
    let n = r.moves.len();
    match r.result {
        3 => o += &format!("{:>4} 千日手\nまで{n}手で千日手\n", n + 1),
        w @ (1 | 2) => {
            // Resigning is the loser's move; a mate or a claim otherwise.
            let word = if s.side + 1 != w { "投了" } else { "入玉宣言" };
            let who = if w == 1 { "先手" } else { "後手" };
            o += &format!("{:>4} {word}\nまで{n}手で{who}の勝ち\n", n + 1);
        }
        _ => {}
    }
    Ok(o)
}

/// "７六歩(77)"
pub fn kif_move(s: &State, m: &Move, prev: i16) -> String {
    let name = |sq: i16| (9 - sq as usize % 9, sq as usize / 9 + 1);
    let (f, k) = name(m.to);
    let to = if m.to == prev { "同　".into() } else { format!("{}{}", WIDE[f], KANJI[k]) };
    if m.drop != 0 {
        return format!("{to}{}打", KIF[m.drop as usize]);
    }
    let t = s.board[m.from as usize].unsigned_abs();
    let promo = if m.promote {
        "成"
    } else if shogi::promotable(t) && shogi::may_promote(s.side, m.from as usize, m.to as usize) {
        "不成"
    } else {
        ""
    };
    let (ff, fk) = name(m.from);
    format!("{to}{}{promo}({ff}{fk})", KIF[t as usize])
}

/// Which game a text file is of, from its first game.
pub fn game_of(text: &str, format: Format) -> Option<&'static Game> {
    let r = detect(text, format).unwrap_or(Chess);
    GAMES.iter().find(|g| g.rules.contains(&r))
}

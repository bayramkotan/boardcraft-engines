// Positions as text: the codes BoardCraft uses, FEN for the games that
// have it, SFEN for shogi and the FEN of PDN for draughts.

use crate::rules::{chess, lines, shogi, small, Rules, State};
use Rules::*;

/// "<side>;<board>;<hand>;<hand>": rows from the top split by '/', runs of
/// empty places as numbers, the first player's pieces as capitals by type
/// (A = 1), the second's as small letters.
pub fn code(s: &State) -> String {
    let side = s.side;
    if s.rules.is_mancala() {
        let c: Vec<String> = s.board.iter().map(i8::to_string).collect();
        return format!("{side};{};;", c.join(","));
    }
    let w = s.rules.width();
    let rows: Vec<String> = s
        .board
        .chunks(w)
        .map(|row| {
            let mut o = String::new();
            let mut gap = 0;
            for &p in row {
                if p == 0 {
                    gap += 1;
                    continue;
                }
                if gap > 0 {
                    o += &gap.to_string();
                    gap = 0;
                }
                o.push((if p > 0 { 64 + p } else { 96 - p }) as u8 as char);
            }
            if gap > 0 {
                o += &gap.to_string();
            }
            o
        })
        .collect();
    let hand = |i: usize| match s.rules {
        Shogi => s.hands[i].map(|n| n.to_string()).join("."),
        Morris => s.hands[i][0].to_string(),
        _ => String::new(),
    };
    format!("{side};{};{};{}", rows.join("/"), hand(0), hand(1))
}

fn from_code(rules: Rules, text: &str) -> Option<State> {
    let parts: Vec<&str> = text.trim().split(';').collect();
    let mut s = State::empty(rules);
    s.side = parts.first()?.parse().ok().filter(|&x| x < 2)?;
    s.ply = s.side as u32;
    let body = parts.get(1)?;
    if rules.is_mancala() {
        let c: Vec<i8> = body.split(',').map(|x| x.parse().ok()).collect::<Option<_>>()?;
        if c.len() != 14 || c.iter().any(|&n| n < 0) || c.iter().map(|&n| n as u32).sum::<u32>() > 96 {
            return None;
        }
        s.board.copy_from_slice(&c);
        return Some(s);
    }
    let (w, h) = (rules.width(), rules.height());
    let rows: Vec<&str> = body.split('/').collect();
    if rows.len() != h {
        return None;
    }
    for (r, row) in rows.iter().enumerate() {
        let (mut c, mut digits) = (0usize, 0usize);
        for ch in row.bytes() {
            if ch.is_ascii_digit() {
                digits = digits * 10 + (ch - b'0') as usize;
                if digits > 99 {
                    return None;
                }
                continue;
            }
            c += digits;
            digits = 0;
            let p = match ch {
                b'A'..=b'P' => (ch - 64) as i8,
                b'a'..=b'p' => -((ch - 96) as i8),
                _ => return None,
            };
            if c >= w || p.abs() > max_piece(rules) {
                return None;
            }
            s.board[r * w + c] = p;
            c += 1;
        }
        if c + digits != w {
            return None;
        }
    }
    for i in 0..2 {
        let t = parts.get(2 + i).copied().unwrap_or("");
        match rules {
            Shogi => {
                for (k, n) in t.split(['.', ',']).enumerate().take(9) {
                    s.hands[i][k] = n.parse::<u8>().unwrap_or(0).min(18);
                }
            }
            Morris => s.hands[i][0] = t.parse::<u8>().unwrap_or(0).min(9),
            _ => {}
        }
    }
    Some(s)
}

fn max_piece(rules: Rules) -> i8 {
    match rules {
        Shogi => 16,
        r if r.is_chess() => 8,
        Shatranj | Makruk | Chaturanga | Xiangqi | Janggi => 7,
        TurkishDraughts | Checkers | InternationalDraughts | Hnefatafl | Tablut | Brandubh => 2,
        _ => 1,
    }
}

fn piece_letters(rules: Rules) -> &'static str {
    match rules {
        Xiangqi | Janggi => " KABNRCP",
        Makruk => " PNBRMKS",
        _ => " PNBRQKS",
    }
}

fn is_fen_game(rules: Rules) -> bool {
    matches!(rules, Xiangqi | Janggi | Shatranj | Makruk | Chaturanga)
}

/// The position in the notation other programs of the game read.
pub fn fen(s: &State) -> String {
    match s.rules {
        r if r.is_chess() => chess::fen(s),
        Shogi => shogi::sfen(s),
        r if r.is_draughts() => pdn_fen(s),
        r if is_fen_game(r) => {
            let l = piece_letters(r).as_bytes();
            let rows: Vec<String> = s
                .board
                .chunks(r.width())
                .map(|row| {
                    let mut o = String::new();
                    let mut gap = 0;
                    for &p in row {
                        if p == 0 {
                            gap += 1;
                            continue;
                        }
                        if gap > 0 {
                            o += &gap.to_string();
                            gap = 0;
                        }
                        let ch = l[p.unsigned_abs() as usize] as char;
                        o.push(if p > 0 { ch } else { ch.to_ascii_lowercase() });
                    }
                    if gap > 0 {
                        o += &gap.to_string();
                    }
                    o
                })
                .collect();
            let side = if s.side == 0 { 'w' } else { 'b' };
            format!("{} {side} - - {} {}", rows.join("/"), s.quiet, s.ply / 2 + 1)
        }
        _ => code(s),
    }
}

/// Reads any of these forms; None when it is not a position of `rules`.
pub fn read(rules: Rules, text: &str) -> Option<State> {
    let t = text.trim();
    if matches!(t.as_bytes(), [b'0' | b'1', b';', ..]) {
        let mut s = from_code(rules, t)?;
        if rules.is_chess() {
            s = chess::from_fen(rules, &format!("{} - - 0 1", chess_placement(&s)))?;
        }
        return Some(check(s));
    }
    match rules {
        r if r.is_chess() => chess::from_fen(rules, t),
        Shogi => shogi::from_sfen(t),
        r if r.is_draughts() => from_pdn_fen(rules, t),
        r if is_fen_game(r) => from_letters(rules, t),
        _ => None,
    }
    .map(check)
}

/// What a position set up by hand already decides.
fn check(mut s: State) -> State {
    if matches!(s.rules, Gomoku | GomokuStd) {
        let b = s.board.clone();
        s.flag = (0..225).any(|x| b[x] != 0 && small::five(&b, x, s.rules == GomokuStd));
    }
    if matches!(s.rules, FoxGeese | FoxGeese17 | Morris) {
        for x in 0..49 {
            if !lines::valid(s.rules, x) {
                s.board[x] = 0;
            }
        }
    }
    s
}

fn chess_placement(s: &State) -> String {
    let f = chess::fen(s);
    let mut p = f.split(' ');
    format!("{} {}", p.next().unwrap(), p.next().unwrap())
}

fn from_letters(rules: Rules, text: &str) -> Option<State> {
    let mut parts = text.split_whitespace();
    let rows: Vec<&str> = parts.next()?.split('/').collect();
    let (w, h) = (rules.width(), rules.height());
    if rows.len() != h {
        return None;
    }
    let mut s = State::empty(rules);
    for (r, row) in rows.iter().enumerate() {
        let mut c = 0usize;
        for ch in row.bytes() {
            if ch.is_ascii_digit() {
                c += (ch - b'0') as usize;
                continue;
            }
            let up = ch.to_ascii_uppercase();
            let t = piece_letters(rules).bytes().position(|x| x == up).or(match (up, rules) {
                (b'E', Xiangqi | Janggi) => Some(3),
                (b'H', Xiangqi | Janggi) => Some(4),
                (b'G', Janggi) => Some(2),
                (b'Q', Makruk) | (b'F', _) => Some(5),
                (b'A', _) => Some(3),
                _ => None,
            })?;
            if c >= w || t == 0 {
                return None;
            }
            s.board[r * w + c] = if ch.is_ascii_uppercase() { t as i8 } else { -(t as i8) };
            c += 1;
        }
        if c != w {
            return None;
        }
    }
    s.side = u8::from(parts.next().is_some_and(|x| x.eq_ignore_ascii_case("b")));
    s.ply = s.side as u32;
    Some(s)
}

/// The colours of the first and the second player in PDN.
fn pdn_letters(rules: Rules) -> (char, char) {
    if rules == Checkers { ('B', 'W') } else { ('W', 'B') }
}

fn pdn_fen(s: &State) -> String {
    let (a, z) = pdn_letters(s.rules);
    let list = |sign: i8| {
        let v: Vec<String> = (0..s.board.len())
            .filter(|&x| s.board[x] * sign > 0)
            .map(|x| {
                let k = if s.board[x].abs() == 2 { "K" } else { "" };
                format!("{k}{}", s.rules.square_name(x))
            })
            .collect();
        v.join(",")
    };
    format!("{}:{a}{}:{z}{}", if s.side == 0 { a } else { z }, list(1), list(-1))
}

fn from_pdn_fen(rules: Rules, text: &str) -> Option<State> {
    let (a, _) = pdn_letters(rules);
    let t = text.replace('"', "");
    let t = t.trim().trim_end_matches('.');
    let parts: Vec<&str> = t.split(':').map(str::trim).collect();
    if parts.len() < 3 {
        return None;
    }
    let mut s = State::empty(rules);
    for part in &parts[1..] {
        let Some(l) = part.chars().next().filter(char::is_ascii) else { continue };
        let sign = if l.to_ascii_uppercase() == a { 1 } else { -1 };
        for tok in part[1..].split(',').map(str::trim).filter(|x| !x.is_empty()) {
            let man = tok.trim_start_matches(['K', 'k']);
            let p = if man.len() < tok.len() { 2 * sign } else { sign };
            let range = man
                .split_once('-')
                .and_then(|(x, y)| Some((x.parse::<usize>().ok()?, y.parse::<usize>().ok()?)));
            if let Some((x, y)) = range {
                for n in x..=y.min(50) {
                    s.board[rules.square(&n.to_string())?] = p;
                }
            } else {
                s.board[rules.square(man)?] = p;
            }
        }
    }
    s.side = u8::from(!parts[0].eq_ignore_ascii_case(&a.to_string()));
    s.ply = s.side as u32;
    Some(s)
}

/// Whether `s` is the usual start of its rules.
pub fn is_start(s: &State) -> bool {
    s.key() == s.rules.initial().key()
}

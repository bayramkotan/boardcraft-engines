// Shatranj, makruk and chaturanga. Pieces: 1 pawn, 2 knight, 3 alfil,
// 4 rook, 5 firzan / met, 6 king, 7 khon.

use super::*;

const LETTERS: [&str; 8] = ["", "", "N", "A", "R", "F", "K", "S"];

pub fn initial(rules: Rules) -> State {
    let mut s = State::empty(rules);
    for c in 0..8 {
        if rules == Makruk {
            s.board[c] = -[4, 2, 7, 5, 6, 7, 2, 4][c];
            s.board[16 + c] = -1;
            s.board[40 + c] = 1;
            s.board[56 + c] = [4, 2, 7, 6, 5, 7, 2, 4][c];
        } else {
            let back = [4, 2, 3, 5, 6, 3, 2, 4][c];
            s.board[c] = -back;
            s.board[8 + c] = -1;
            s.board[48 + c] = 1;
            s.board[56 + c] = back;
        }
    }
    s
}

fn last_row(rules: Rules, side: u8) -> usize {
    match (rules, side) {
        (Makruk, 0) => 2,
        (Makruk, _) => 5,
        (_, 0) => 0,
        _ => 7,
    }
}

const ALFIL: [(i32, i32); 4] = [(-2, -2), (-2, 2), (2, -2), (2, 2)];

fn piece_moves(s: &State, sq: usize, out: &mut Vec<Move>) {
    let b = &s.board;
    let sign = s.sign();
    let (r, c) = ((sq / 8) as i32, (sq % 8) as i32);
    let fwd = if s.side == 0 { -1 } else { 1 };
    let t = b[sq].abs();
    let mut add = |dr: i32, dc: i32| {
        if let Some(to) = at(8, 8, r + dr, c + dc) {
            if b[to] * sign <= 0 {
                out.push(Move::take(sq, to, b[to] != 0));
            }
        }
    };
    match t {
        6 => KING.iter().for_each(|d| add(d.0, d.1)),
        5 => DIAG.iter().for_each(|d| add(d.0, d.1)),
        3 => ALFIL.iter().for_each(|d| add(d.0, d.1)),
        7 => {
            DIAG.iter().for_each(|d| add(d.0, d.1));
            add(fwd, 0);
        }
        2 => KNIGHT.iter().for_each(|d| add(d.0, d.1)),
        4 => {
            for (dr, dc) in ORTH {
                let mut k = 1;
                while let Some(to) = at(8, 8, r + dr * k, c + dc * k) {
                    add(dr * k, dc * k);
                    if b[to] != 0 {
                        break;
                    }
                    k += 1;
                }
            }
        }
        _ => {
            if at(8, 8, r + fwd, c).is_some_and(|x| b[x] == 0) {
                add(fwd, 0);
            }
            for dc in [-1, 1] {
                if at(8, 8, r + fwd, c + dc).is_some_and(|x| b[x] * sign < 0) {
                    add(fwd, dc);
                }
            }
        }
    }
}

pub fn attacked(b: &[i8], side: u8) -> bool {
    let own: i8 = if side == 0 { 6 } else { -6 };
    let Some(k) = b.iter().position(|&p| p == own) else { return true };
    let e: i8 = if side == 0 { -1 } else { 1 };
    let (r, c) = ((k / 8) as i32, (k % 8) as i32);
    let is = |dr: i32, dc: i32, t: i8| at(8, 8, r + dr, c + dc).is_some_and(|x| b[x] == e * t);
    let front = if side == 0 { -1 } else { 1 };
    KING.iter().any(|d| is(d.0, d.1, 6))
        || DIAG.iter().any(|d| is(d.0, d.1, 5) || is(d.0, d.1, 7))
        || ALFIL.iter().any(|d| is(d.0, d.1, 3))
        || is(front, 0, 7)
        || KNIGHT.iter().any(|d| is(d.0, d.1, 2))
        || ORTH.iter().any(|(dr, dc)| {
            let mut n = 1;
            while let Some(x) = at(8, 8, r + dr * n, c + dc * n) {
                if b[x] != 0 {
                    return b[x] == e * 4;
                }
                n += 1;
            }
            false
        })
        || is(front, -1, 1)
        || is(front, 1, 1)
}

fn apply(s: &State, m: &Move) -> Board {
    let mut b = s.board.clone();
    let mut p = b[m.from as usize];
    if p.abs() == 1 && m.to as usize / 8 == last_row(s.rules, s.side) {
        p *= 5;
    }
    b[m.to as usize] = p;
    b[m.from as usize] = 0;
    b
}

pub fn moves(s: &State) -> Vec<Move> {
    let mut out = vec![];
    for sq in 0..64 {
        if s.board[sq] * s.sign() > 0 {
            piece_moves(s, sq, &mut out);
        }
    }
    out.retain(|m| !attacked(&apply(s, m), s.side));
    out
}

pub fn over(s: &State) -> bool {
    match s.rules {
        Makruk => counted_out(s),
        Shatranj => bare(s),
        _ => false,
    }
}

fn bare(s: &State) -> bool {
    let sign = s.sign();
    let own = s.board.iter().filter(|&&p| p * sign > 0).count();
    if own != 1 {
        return false;
    }
    let their = s.board.iter().filter(|&&p| p * sign < 0).count();
    !(their == 2
        && moves(s).iter().any(|m| {
            let p = s.board[m.to as usize];
            p != 0 && p.abs() != 6
        }))
}

fn counted_out(s: &State) -> bool {
    let b = &s.board;
    if b.iter().any(|p| p.abs() == 1) {
        return false;
    }
    let men = |sign: i8| b.iter().filter(|&&p| p * sign > 0 && p.abs() != 6).count() as u32;
    let (white, black) = (men(1), men(-1));
    if white + black == 0 {
        return true;
    }
    if white > 0 && black > 0 {
        return s.quiet >= 128;
    }
    let sign: i8 = if white > 0 { 1 } else { -1 };
    let n = |t: i8| b.iter().filter(|&&p| p == sign * t).count();
    let limit = match (n(4), n(7), n(2)) {
        (2.., _, _) => 8,
        (1, _, _) => 16,
        (_, 2.., _) => 22,
        (_, _, 2..) => 32,
        (_, 1, _) => 44,
        _ => 64u32,
    };
    s.quiet >= 2 * limit.saturating_sub(white + black + 2)
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    n.board = apply(s, m);
    let calm = s.board[m.to as usize] == 0 && s.board[m.from as usize].abs() != 1;
    n.quiet = if calm { s.quiet + 1 } else { 0 };
    n
}

pub fn san(s: &State, m: &Move) -> String {
    let (from, to) = (m.from as usize, m.to as usize);
    let p = s.board[from];
    let x = if s.board[to] != 0 { "x" } else { "" };
    let name = s.rules.square_name(to);
    let mut t = if p.abs() == 1 {
        let file = if x.is_empty() { String::new() } else { s.rules.square_name(from)[..1].into() };
        let promo = match (to / 8 == last_row(s.rules, s.side), s.rules) {
            (false, _) => "",
            (_, Makruk) => "=M",
            _ => "=F",
        };
        format!("{file}{x}{name}{promo}")
    } else {
        let mut twins = vec![];
        if !over(s) {
            let mut buf = vec![];
            for sq in 0..64 {
                if sq != from && s.board[sq] == p {
                    buf.clear();
                    piece_moves(s, sq, &mut buf);
                    if buf.iter().any(|m| m.to as usize == to && !attacked(&apply(s, m), s.side)) {
                        twins.push(sq);
                    }
                }
            }
        }
        let l = if s.rules == Makruk && p.abs() == 5 { "M" } else { LETTERS[p.unsigned_abs() as usize] };
        format!("{l}{}{x}{name}", origin(s.rules, from, &twins))
    };
    let after = play(s, m);
    if attacked(&after.board, after.side) {
        t.push(if after.legal().is_empty() { '#' } else { '+' });
    }
    t
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    let t = token.trim_end_matches(['+', '#', '!', '?']);
    let t = t.split('=').next()?;
    if !t.is_ascii() || t.len() < 2 {
        return None;
    }
    let b = t.as_bytes();
    // UCI may name the new piece after the square ("b7b8q").
    let end = if b[b.len() - 1].is_ascii_digit() { b.len() } else { b.len() - 1 };
    let to = s.rules.square(t.get(end.checked_sub(2)?..end)?)?;
    let kind = match b[0] {
        b'N' => 2,
        b'A' | b'B' | b'E' => 3,
        b'R' => 4,
        b'F' | b'Q' | b'M' => 5,
        b'K' => 6,
        b'S' => 7,
        _ => 1,
    };
    let (mut file, mut rank) = (None, None);
    for &ch in b.get(usize::from(kind != 1)..end - 2)? {
        match ch {
            b'a'..=b'h' => file = Some((ch - b'a') as usize),
            b'1'..=b'8' => rank = Some(7 - (ch - b'1') as usize),
            b'x' | b'-' => {}
            _ => return None,
        }
    }
    let any = kind == 1 && file.is_some() && rank.is_some();
    let mut buf = vec![];
    for sq in 0..64 {
        let p = s.board[sq] * s.sign();
        if p <= 0
            || (!any && p != kind)
            || file.is_some_and(|f| sq % 8 != f)
            || rank.is_some_and(|r| sq / 8 != r)
        {
            continue;
        }
        buf.clear();
        piece_moves(s, sq, &mut buf);
        for m in buf.drain(..) {
            if m.to as usize == to && !attacked(&apply(s, &m), s.side) {
                return Some(m);
            }
        }
    }
    None
}

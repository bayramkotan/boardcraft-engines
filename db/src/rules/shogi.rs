// Shogi. Pieces: 1 king, 2 rook, 3 bishop, 4 gold, 5 silver, 6 knight,
// 7 lance, 8 pawn; promoted = + 8.

use super::*;

pub fn initial() -> State {
    let mut s = State::empty(Shogi);
    for (c, p) in [7, 6, 5, 4, 1, 4, 5, 6, 7].into_iter().enumerate() {
        s.board[c] = -p;
        s.board[72 + c] = p;
        s.board[18 + c] = -8;
        s.board[54 + c] = 8;
    }
    s.board[10] = -2;
    s.board[16] = -3;
    s.board[64] = 3;
    s.board[70] = 2;
    s
}

#[inline]
fn on(r: i32, c: i32) -> Option<usize> {
    at(9, 9, r, c)
}

fn base(t: u8) -> u8 {
    if t > 8 { t - 8 } else { t }
}

pub fn promotable(t: u8) -> bool {
    matches!(t, 2 | 3 | 5..=8)
}

pub fn may_promote(side: u8, from: usize, to: usize) -> bool {
    let zone = |sq: usize| if side == 0 { sq / 9 <= 2 } else { sq / 9 >= 6 };
    zone(from) || zone(to)
}

pub fn must_promote(t: u8, side: u8, to: usize) -> bool {
    let rel = if side == 0 { to / 9 } else { 8 - to / 9 };
    match t {
        7 | 8 => rel == 0,
        6 => rel <= 1,
        _ => false,
    }
}

const GOLD: [(i32, i32); 6] = [(-1, 0), (-1, -1), (-1, 1), (0, -1), (0, 1), (1, 0)];
const SILVER: [(i32, i32); 5] = [(-1, 0), (-1, -1), (-1, 1), (1, -1), (1, 1)];

/// Calls `f` with every square the piece on `sq` attacks (own pieces left
/// out).
fn targets(b: &[i8], sq: usize, mut f: impl FnMut(usize)) {
    let p = b[sq];
    let flip = if p > 0 { 1 } else { -1 };
    let sign = p.signum();
    let (r, c) = ((sq / 9) as i32, (sq % 9) as i32);
    let mut step = |d: (i32, i32)| {
        if let Some(to) = on(r + d.0 * flip, c + d.1) {
            if b[to] * sign <= 0 {
                f(to);
            }
        }
    };
    let t = p.abs();
    match t {
        1 => KING.into_iter().for_each(&mut step),
        4 | 13..=16 => GOLD.into_iter().for_each(&mut step),
        5 => SILVER.into_iter().for_each(&mut step),
        6 => [(-2, -1), (-2, 1)].into_iter().for_each(&mut step),
        8 => step((-1, 0)),
        10 => DIAG.into_iter().for_each(&mut step),
        11 => ORTH.into_iter().for_each(&mut step),
        _ => {}
    }
    let slides: &[(i32, i32)] = match t {
        2 | 10 => &ORTH,
        3 | 11 => &DIAG,
        7 => &[(-1, 0)],
        _ => &[],
    };
    for d in slides {
        let mut k = 1;
        while let Some(to) = on(r + d.0 * flip * k, c + d.1 * k) {
            if b[to] * sign <= 0 {
                f(to);
            }
            if b[to] != 0 {
                break;
            }
            k += 1;
        }
    }
}

fn attacked(b: &[i8], sq: usize, by: u8) -> bool {
    let sign: i8 = if by == 0 { 1 } else { -1 };
    let (r, c) = ((sq / 9) as i32, (sq % 9) as i32);
    for (dr, dc) in KING {
        let mut k = 1;
        while let Some(x) = on(r + dr * k, c + dc * k) {
            if b[x] != 0 {
                if b[x] * sign > 0 {
                    let mut hit = false;
                    targets(b, x, |t| hit |= t == sq);
                    if hit {
                        return true;
                    }
                }
                break;
            }
            k += 1;
        }
    }
    let kr = r + if by == 0 { 2 } else { -2 };
    [c - 1, c + 1].into_iter().any(|kc| on(kr, kc).is_some_and(|x| b[x] == sign * 6))
}

pub fn king_attacked(b: &[i8], side: u8) -> bool {
    let own: i8 = if side == 0 { 1 } else { -1 };
    b.iter().position(|&p| p == own).is_none_or(|k| attacked(b, k, side ^ 1))
}

fn board_moves(s: &State, sq: usize, out: &mut Vec<Move>) {
    let t = s.board[sq].unsigned_abs();
    targets(&s.board, sq, |to| {
        let m = Move::take(sq, to, s.board[to] != 0);
        if promotable(t) && may_promote(s.side, sq, to) {
            out.push(Move { promote: true, ..m.clone() });
            if must_promote(t, s.side, to) {
                return;
            }
        }
        out.push(m);
    });
}

fn may_drop(s: &State, t: u8, to: usize) -> bool {
    s.hands[s.side as usize][t as usize] > 0
        && s.board[to] == 0
        && !must_promote(t, s.side, to)
        && !(t == 8 && (0..9).any(|r| s.board[r * 9 + to % 9] == s.sign() * 8))
}

fn pseudo(s: &State) -> Vec<Move> {
    let mut out = Vec::with_capacity(96);
    for sq in 0..81 {
        if s.board[sq] * s.sign() > 0 {
            board_moves(s, sq, &mut out);
        }
    }
    for t in 2..=8u8 {
        for to in 0..81 {
            if may_drop(s, t, to) {
                out.push(Move { drop: t, ..Move::stone(to) });
            }
        }
    }
    out
}

fn legal(s: &State, m: &Move) -> bool {
    let n = play(s, m);
    if king_attacked(&n.board, s.side) {
        return false;
    }
    // A pawn drop may not give mate.
    !(m.drop == 8
        && king_attacked(&n.board, n.side)
        && pseudo(&n).iter().all(|x| king_attacked(&play(&n, x).board, n.side)))
}

pub fn moves(s: &State) -> Vec<Move> {
    let mut out = pseudo(s);
    out.retain(|m| legal(s, m));
    out
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    let side = s.side as usize;
    let to = m.to as usize;
    if m.drop != 0 {
        n.board[to] = s.sign() * m.drop as i8;
        n.hands[side][m.drop as usize] -= 1;
        return n;
    }
    let taken = s.board[to];
    if taken != 0 {
        n.hands[side][base(taken.unsigned_abs()) as usize] += 1;
    }
    let p = s.board[m.from as usize];
    n.board[to] = if m.promote { p + s.sign() * 8 } else { p };
    n.board[m.from as usize] = 0;
    n
}

const USI: [u8; 9] = *b" KRBGSNLP";

pub fn usi(m: &Move) -> String {
    let to = Shogi.square_name(m.to as usize);
    if m.drop != 0 {
        return format!("{}*{to}", USI[m.drop as usize] as char);
    }
    let plus = if m.promote { "+" } else { "" };
    format!("{}{to}{plus}", Shogi.square_name(m.from as usize))
}

/// The legal move from `from` (or dropping `drop`) to `to`.
pub fn find(s: &State, from: Option<usize>, drop: u8, to: usize, promote: bool) -> Option<Move> {
    let m = match from {
        None => {
            if !(2..=8).contains(&drop) || !may_drop(s, drop, to) {
                return None;
            }
            Move { drop, ..Move::stone(to) }
        }
        Some(from) => {
            if s.board[from] * s.sign() <= 0 {
                return None;
            }
            let mut v = vec![];
            board_moves(s, from, &mut v);
            v.into_iter().find(|m| m.to as usize == to && m.promote == promote)?
        }
    };
    legal(s, &m).then_some(m)
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    if !token.is_ascii() || token.len() < 4 {
        return None;
    }
    let to = Shogi.square(&token[2..4])?;
    if token.as_bytes()[1] == b'*' {
        let l = token.as_bytes()[0].to_ascii_uppercase();
        let t = USI.iter().position(|&x| x == l)?;
        return find(s, None, t as u8, to, false);
    }
    let from = Shogi.square(&token[..2])?;
    match &token[4..] {
        "" => find(s, Some(from), 0, to, false),
        "+" => find(s, Some(from), 0, to, true),
        _ => None,
    }
}

pub fn sfen(s: &State) -> String {
    let mut o = String::new();
    for r in 0..9 {
        if r > 0 {
            o.push('/');
        }
        let mut gap = 0;
        for c in 0..9 {
            let p = s.board[r * 9 + c];
            if p == 0 {
                gap += 1;
                continue;
            }
            if gap > 0 {
                o += &gap.to_string();
                gap = 0;
            }
            let t = p.unsigned_abs();
            if t > 8 {
                o.push('+');
            }
            let l = USI[base(t) as usize] as char;
            o.push(if p > 0 { l } else { l.to_ascii_lowercase() });
        }
        if gap > 0 {
            o += &gap.to_string();
        }
    }
    o += if s.side == 0 { " b " } else { " w " };
    let mut any = false;
    for side in 0..2 {
        for t in 2..=8 {
            let n = s.hands[side][t];
            if n > 0 {
                any = true;
                if n > 1 {
                    o += &n.to_string();
                }
                let l = USI[t] as char;
                o.push(if side == 0 { l } else { l.to_ascii_lowercase() });
            }
        }
    }
    if !any {
        o.push('-');
    }
    o + &format!(" {}", s.ply + 1)
}

pub fn from_sfen(text: &str) -> Option<State> {
    let text = text.trim().trim_start_matches("sfen ");
    let parts: Vec<&str> = text.split_whitespace().collect();
    let rows: Vec<&str> = parts.first()?.split('/').collect();
    if rows.len() != 9 {
        return None;
    }
    let kind = |ch: u8| USI.iter().position(|&x| x == ch.to_ascii_uppercase()).filter(|&t| t > 0);
    let mut s = State::empty(Shogi);
    for (r, row) in rows.iter().enumerate() {
        let (mut c, mut plus) = (0, 0i8);
        for ch in row.bytes() {
            match ch {
                b'1'..=b'9' => c += (ch - b'0') as usize,
                b'+' => plus = 8,
                _ => {
                    let t = kind(ch)? as i8 + plus;
                    plus = 0;
                    if c > 8 || t == 9 || t == 12 {
                        return None;
                    }
                    s.board[r * 9 + c] = if ch.is_ascii_uppercase() { t } else { -t };
                    c += 1;
                }
            }
        }
        if c != 9 {
            return None;
        }
    }
    s.side = u8::from(parts.get(1) == Some(&"w"));
    let mut n = 0u32;
    for ch in parts.get(2).unwrap_or(&"-").bytes() {
        match ch {
            b'-' => {}
            b'0'..=b'9' => n = n * 10 + (ch - b'0') as u32,
            _ => {
                let t = kind(ch).filter(|&t| t > 1)?;
                s.hands[usize::from(ch.is_ascii_lowercase())][t] = n.clamp(1, 18) as u8;
                n = 0;
            }
        }
    }
    s.ply = parts.get(3).and_then(|x| x.parse::<u32>().ok()).unwrap_or(1).saturating_sub(1);
    Some(s)
}

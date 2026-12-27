// Xiangqi, 9 x 10 points. Pieces: 1 general, 2 advisor, 3 elephant,
// 4 horse, 5 chariot, 6 cannon, 7 soldier.

use super::*;

pub fn initial() -> State {
    let mut s = State::empty(Xiangqi);
    for (c, p) in [5, 4, 3, 2, 1, 2, 3, 4, 5].into_iter().enumerate() {
        s.board[c] = -p;
        s.board[81 + c] = p;
    }
    for c in [1, 7] {
        s.board[18 + c] = -6;
        s.board[63 + c] = 6;
    }
    for c in [0, 2, 4, 6, 8] {
        s.board[27 + c] = -7;
        s.board[54 + c] = 7;
    }
    s
}

#[inline]
fn on(r: i32, c: i32) -> Option<usize> {
    at(9, 10, r, c)
}

fn palace(r: i32, c: i32, side: u8) -> bool {
    (3..=5).contains(&c) && if side == 0 { r >= 7 } else { r <= 2 }
}

fn own_half(r: i32, side: u8) -> bool {
    if side == 0 { r >= 5 } else { r <= 4 }
}

fn piece_moves(s: &State, sq: usize, out: &mut Vec<Move>) {
    let b = &s.board;
    let sign = s.sign();
    let (r, c) = ((sq / 9) as i32, (sq % 9) as i32);
    let mut add = |r: i32, c: i32| {
        if let Some(to) = on(r, c) {
            if b[to] * sign <= 0 {
                out.push(Move::take(sq, to, b[to] != 0));
            }
        }
    };
    match b[sq].abs() {
        t @ (1 | 2) => {
            for (dr, dc) in if t == 1 { ORTH } else { DIAG } {
                if palace(r + dr, c + dc, s.side) {
                    add(r + dr, c + dc);
                }
            }
        }
        3 => {
            for (dr, dc) in DIAG {
                let (nr, nc) = (r + 2 * dr, c + 2 * dc);
                if on(nr, nc).is_some()
                    && own_half(nr, s.side)
                    && b[on(r + dr, c + dc).unwrap()] == 0
                {
                    add(nr, nc);
                }
            }
        }
        4 => {
            for (dr, dc) in ORTH {
                if !on(r + dr, c + dc).is_some_and(|x| b[x] == 0) {
                    continue;
                }
                for k in [-1, 1] {
                    if dr != 0 { add(r + 2 * dr, c + k) } else { add(r + k, c + 2 * dc) }
                }
            }
        }
        5 => {
            for (dr, dc) in ORTH {
                let mut k = 1;
                while let Some(x) = on(r + dr * k, c + dc * k) {
                    add(r + dr * k, c + dc * k);
                    if b[x] != 0 {
                        break;
                    }
                    k += 1;
                }
            }
        }
        6 => {
            for (dr, dc) in ORTH {
                let mut k = 1;
                while on(r + dr * k, c + dc * k).is_some_and(|x| b[x] == 0) {
                    add(r + dr * k, c + dc * k);
                    k += 1;
                }
                k += 1;
                while let Some(x) = on(r + dr * k, c + dc * k) {
                    if b[x] != 0 {
                        add(r + dr * k, c + dc * k);
                        break;
                    }
                    k += 1;
                }
            }
        }
        _ => {
            add(if s.side == 0 { r - 1 } else { r + 1 }, c);
            if !own_half(r, s.side) {
                add(r, c - 1);
                add(r, c + 1);
            }
        }
    }
}

pub fn exposed(b: &[i8], side: u8) -> bool {
    let own: i8 = if side == 0 { 1 } else { -1 };
    let Some(k) = b.iter().position(|&p| p == own) else { return true };
    let e = -own;
    let (r, c) = ((k / 9) as i32, (k % 9) as i32);
    for (dr, dc) in ORTH {
        let mut screens = 0;
        let mut n = 1;
        while let Some(x) = on(r + dr * n, c + dc * n) {
            let p = b[x];
            if p != 0 {
                if screens == 0 {
                    if p == e * 5 || (p == e && dc == 0) {
                        return true;
                    }
                } else if p == e * 6 {
                    return true;
                }
                screens += 1;
                if screens > 1 {
                    break;
                }
            }
            n += 1;
        }
    }
    for (dr, dc) in KNIGHT {
        let (hr, hc) = (r + dr, c + dc);
        if !on(hr, hc).is_some_and(|x| b[x] == e * 4) {
            continue;
        }
        let leg = if dr.abs() == 2 { (hr - dr.signum(), hc) } else { (hr, hc - dc.signum()) };
        if b[on(leg.0, leg.1).unwrap()] == 0 {
            return true;
        }
    }
    let fwd = if e == 1 { -1 } else { 1 };
    [(r - fwd, c), (r, c - 1), (r, c + 1)]
        .into_iter()
        .any(|(x, y)| on(x, y).is_some_and(|x| b[x] == e * 7))
}

fn legal(s: &State, m: &Move) -> bool {
    let mut b = s.board.clone();
    b[m.to as usize] = b[m.from as usize];
    b[m.from as usize] = 0;
    !exposed(&b, s.side)
}

pub fn moves(s: &State) -> Vec<Move> {
    let mut out = vec![];
    for sq in 0..90 {
        if s.board[sq] * s.sign() > 0 {
            piece_moves(s, sq, &mut out);
        }
    }
    out.retain(|m| legal(s, m));
    out
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    n.quiet = if s.board[m.to as usize] != 0 { 0 } else { s.quiet + 1 };
    n.board[m.to as usize] = n.board[m.from as usize];
    n.board[m.from as usize] = 0;
    n
}

/// WXF notation ("C2=5", "+R+3").
pub fn wxf(s: &State, m: &Move) -> String {
    let (from, to) = (m.from as usize, m.to as usize);
    let p = s.board[from];
    let t = p.unsigned_abs() as usize;
    let red = p > 0;
    let file = |sq: usize| if red { 9 - sq % 9 } else { sq % 9 + 1 };
    let (fr, tr) = (from / 9, to / 9);
    let dir = if fr == tr {
        '='
    } else if (tr < fr) == red {
        '+'
    } else {
        '-'
    };
    let straight = matches!(t, 1 | 5 | 6 | 7);
    let target = if straight && dir != '=' { tr.abs_diff(fr) } else { file(to) };
    let mut twins: Vec<usize> = (0..10).map(|r| r * 9 + from % 9).filter(|&x| s.board[x] == p).collect();
    let l = ["", "K", "A", "E", "H", "R", "C", "P"][t];
    let head = if twins.len() >= 2 && t != 2 && t != 3 {
        if !red {
            twins.reverse();
        }
        let i = twins.iter().position(|&x| x == from).unwrap();
        let mark = if i == 0 {
            '+'
        } else if i == twins.len() - 1 {
            '-'
        } else {
            '='
        };
        format!("{mark}{l}")
    } else {
        format!("{l}{}", file(from))
    };
    format!("{head}{dir}{target}")
}

fn norm(x: &str) -> String {
    x.to_uppercase()
        .chars()
        .map(|c| match c {
            'G' => 'K',
            'B' => 'E',
            'N' => 'H',
            '.' => '=',
            c => c,
        })
        .collect()
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    if !token.is_ascii() {
        return None;
    }
    let b = token.as_bytes();
    let iccs = match b.len() {
        5 if b[2] == b'-' => Some((&token[..2], &token[3..])),
        4 => Some((&token[..2], &token[2..])),
        _ => None,
    };
    if let Some((f, t)) = iccs {
        if let (Some(from), Some(to)) = (Xiangqi.square(f), Xiangqi.square(t)) {
            if s.board[from] * s.sign() > 0 {
                let mut v = vec![];
                piece_moves(s, from, &mut v);
                if let Some(m) = v.into_iter().find(|m| m.to as usize == to && legal(s, m)) {
                    return Some(m);
                }
            }
            return None;
        }
    }
    let want = norm(token);
    moves(s).into_iter().find(|m| {
        let mine = norm(&wxf(s, m));
        if mine == want {
            return true;
        }
        let c: Vec<char> = mine.chars().collect();
        if c.len() == 4 && "+-=".contains(c[0]) && c[1].is_ascii_uppercase() {
            let from = m.from as usize;
            let file = if s.board[from] > 0 { 9 - from % 9 } else { from % 9 + 1 };
            let (a, l, d, n) = (c[0], c[1], c[2], c[3]);
            return want == format!("{a}{l}{file}{d}{n}")
                || want == format!("{l}{a}{d}{n}")
                || want == format!("{l}{file}{d}{n}");
        }
        false
    })
}

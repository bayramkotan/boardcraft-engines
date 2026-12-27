// Janggi (Korean chess), 9 x 10 points. Pieces: 1 general, 2 guard,
// 3 elephant, 4 horse, 5 chariot, 6 cannon, 7 soldier.

use super::*;

pub fn initial() -> State {
    let mut s = State::empty(Janggi);
    for (c, p) in [5, 4, 3, 2, 0, 2, 3, 4, 5].into_iter().enumerate() {
        s.board[c] = -p;
        s.board[81 + c] = p;
    }
    s.board[13] = -1;
    s.board[76] = 1;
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

fn any_palace(r: i32, c: i32) -> bool {
    (3..=5).contains(&c) && (r <= 2 || r >= 7)
}

fn palace(r: i32, c: i32, side: u8) -> bool {
    (3..=5).contains(&c) && if side == 0 { r >= 7 } else { r <= 2 }
}

fn on_diagonal(r: i32, c: i32) -> bool {
    any_palace(r, c) && {
        let pr = if r <= 2 { r } else { r - 7 };
        (pr == 1) == (c == 4)
    }
}

/// The palace diagonals from (r, c) that follow the drawn lines.
fn diagonals(r: i32, c: i32) -> impl Iterator<Item = (i32, i32)> {
    DIAG.into_iter().filter(move |(dr, dc)| {
        on_diagonal(r, c)
            && on(r + dr, c + dc).is_some()
            && on_diagonal(r + dr, c + dc)
            && (r <= 2) == (r + dr <= 2)
    })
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
        1 | 2 => {
            for (dr, dc) in ORTH.into_iter().chain(diagonals(r, c)) {
                if palace(r + dr, c + dc, s.side) {
                    add(r + dr, c + dc);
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
        3 => {
            for (dr, dc) in ORTH {
                let (ar, ac) = (r + dr, c + dc);
                if !on(ar, ac).is_some_and(|x| b[x] == 0) {
                    continue;
                }
                for k in [-1, 1] {
                    let (sr, sc) = if dr != 0 { (dr, k) } else { (k, dc) };
                    if on(ar + sr, ac + sc).is_some_and(|x| b[x] == 0) {
                        add(ar + 2 * sr, ac + 2 * sc);
                    }
                }
            }
        }
        t @ (5 | 6) => {
            let lines = ORTH.into_iter().map(|d| (d, false)).chain(diagonals(r, c).map(|d| (d, true)));
            for ((dr, dc), inside) in lines {
                let on = |k: i32| {
                    on(r + dr * k, c + dc * k)
                        .filter(|_| !inside || any_palace(r + dr * k, c + dc * k))
                };
                let mut k = 1;
                if t == 6 {
                    while on(k).is_some_and(|x| b[x] == 0) {
                        k += 1;
                    }
                    if !on(k).is_some_and(|x| b[x].abs() != 6) {
                        continue;
                    }
                    k += 1;
                }
                while let Some(x) = on(k) {
                    if b[x] == 0 || t == 5 || b[x].abs() != 6 {
                        add(r + dr * k, c + dc * k);
                    }
                    if b[x] != 0 {
                        break;
                    }
                    k += 1;
                }
            }
        }
        _ => {
            let fwd = if s.side == 0 { -1 } else { 1 };
            add(r + fwd, c);
            add(r, c - 1);
            add(r, c + 1);
            for (dr, dc) in diagonals(r, c) {
                if dr == fwd && palace(r + dr, c + dc, s.side ^ 1) {
                    add(r + dr, c + dc);
                }
            }
        }
    }
}

pub fn exposed(b: &[i8], side: u8) -> bool {
    let own: i8 = if side == 0 { 1 } else { -1 };
    let Some(king) = b.iter().position(|&p| p == own) else { return true };
    let e = -own;
    let (r, c) = ((king / 9) as i32, (king % 9) as i32);
    let get = |x: i32, y: i32| on(x, y).map_or(0, |i| b[i]);
    let line = |dr: i32, dc: i32, inside: bool| {
        let on = |k: i32| {
            on(r + dr * k, c + dc * k).filter(|_| !inside || any_palace(r + dr * k, c + dc * k))
        };
        let mut k = 1;
        while on(k).is_some_and(|x| b[x] == 0) {
            k += 1;
        }
        let Some(first) = on(k) else { return false };
        if b[first] == e * 5 {
            return true;
        }
        if b[first].abs() == 6 {
            return false;
        }
        k += 1;
        while on(k).is_some_and(|x| b[x] == 0) {
            k += 1;
        }
        on(k).is_some_and(|x| b[x] == e * 6)
    };
    if ORTH.into_iter().any(|(dr, dc)| line(dr, dc, false))
        || diagonals(r, c).any(|(dr, dc)| line(dr, dc, true))
    {
        return true;
    }
    for (dy, dx) in KNIGHT {
        let (hr, hc) = (r - dy, c - dx);
        if get(hr, hc) == e * 4 {
            let (lr, lc) = if dy.abs() == 2 { (hr + dy.signum(), hc) } else { (hr, hc + dx.signum()) };
            if get(lr, lc) == 0 {
                return true;
            }
        }
    }
    for (dy, dx) in
        [(3i32, 2i32), (3, -2), (-3, 2), (-3, -2), (2, 3), (-2, 3), (2, -3), (-2, -3)]
    {
        let (er, ec) = (r - dy, c - dx);
        if get(er, ec) != e * 3 {
            continue;
        }
        let (sy, sx) = (dy.signum(), dx.signum());
        let (a, m) = if dy.abs() == 3 {
            ((er + sy, ec), (er + 2 * sy, ec + sx))
        } else {
            ((er, ec + sx), (er + sy, ec + 2 * sx))
        };
        if get(a.0, a.1) == 0 && get(m.0, m.1) == 0 {
            return true;
        }
    }
    let fwd = if e == 1 { -1 } else { 1 };
    if get(r - fwd, c) == e * 7 || get(r, c - 1) == e * 7 || get(r, c + 1) == e * 7 {
        return true;
    }
    [-1, 1].into_iter().any(|dc| {
        let (sr, sc) = (r - fwd, c - dc);
        get(sr, sc) == e * 7 && diagonals(sr, sc).any(|d| d == (fwd, dc))
    })
}

/// The generals face each other with nothing between.
fn facing(b: &[i8]) -> bool {
    let pos = |g: i8| b.iter().position(|&p| p == g);
    let (Some(a), Some(z)) = (pos(1), pos(-1)) else { return false };
    a % 9 == z % 9 && (a.min(z) + 9..a.max(z)).step_by(9).all(|x| b[x] == 0)
}

pub fn over(s: &State) -> bool {
    s.passes >= 2 || (s.flag && facing(&s.board))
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
    if !exposed(&s.board, s.side) {
        out.push(Move::pass());
    }
    out
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    n.flag = facing(&s.board);
    n.quiet += 1;
    if m.is_pass() {
        n.passes += 1;
        return n;
    }
    n.passes = 0;
    if s.board[m.to as usize] != 0 {
        n.quiet = 0;
    }
    n.board[m.to as usize] = n.board[m.from as usize];
    n.board[m.from as usize] = 0;
    n
}

pub fn text(s: &State, m: &Move) -> String {
    if m.is_pass() {
        return "pass".into();
    }
    let t = s.board[m.from as usize].unsigned_abs() as usize;
    format!(
        "{}{}{}{}",
        ["", "K", "A", "E", "H", "R", "C", "P"][t],
        Janggi.square_name(m.from as usize),
        if s.board[m.to as usize] != 0 { 'x' } else { '-' },
        Janggi.square_name(m.to as usize)
    )
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    let t = token.trim_end_matches(['+', '#', '!', '?']);
    let pass = || (!exposed(&s.board, s.side)).then(Move::pass);
    if matches!(t.to_lowercase().as_str(), "pass" | "0000" | "@@@@" | "--") {
        return pass();
    }
    if !t.is_ascii() || t.is_empty() {
        return None;
    }
    let t = t.trim_start_matches(|c: char| c.is_ascii_uppercase());
    // Two squares, with or without a mark between them.
    let cut = t.get(1..)?.find(|c: char| !c.is_ascii_digit())? + 1;
    let from = Janggi.square(&t[..cut])?;
    let to = Janggi.square(t[cut..].trim_start_matches(['-', 'x']))?;
    if from == to {
        return pass();
    }
    if s.board[from] * s.sign() <= 0 {
        return None;
    }
    let mut v = vec![];
    piece_moves(s, from, &mut v);
    v.into_iter().find(|m| m.to as usize == to && legal(s, m))
}

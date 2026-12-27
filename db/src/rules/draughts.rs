// Turkish draughts, checkers and international draughts. Pieces: 1 man,
// 2 king.

use super::*;

pub fn initial(rules: Rules) -> State {
    let mut s = State::empty(rules);
    let w = rules.width();
    for sq in 0..w * w {
        let (r, c) = (sq / w, sq % w);
        if rules == TurkishDraughts {
            s.board[sq] = match r {
                1 | 2 => -1,
                5 | 6 => 1,
                _ => 0,
            };
        } else if (r + c) % 2 == 1 {
            let rows = if w == 10 { 4 } else { 3 };
            if r < rows {
                s.board[sq] = -1;
            } else if r >= w - rows {
                s.board[sq] = 1;
            }
        }
    }
    s
}

struct Jumps<'a> {
    s: &'a State,
    w: usize,
    origin: usize,
    king: bool,
    path: Vec<i16>,
    caps: Vec<i16>,
    out: Vec<Move>,
}

fn dirs(rules: Rules) -> [(i32, i32); 4] {
    if rules == TurkishDraughts { [(-1, 0), (0, -1), (0, 1), (1, 0)] } else { DIAG }
}

fn man_dirs(s: &State) -> [(i32, i32); 3] {
    let f = if s.side == 0 { -1 } else { 1 };
    if s.rules == TurkishDraughts {
        [(f, 0), (0, -1), (0, 1)]
    } else {
        [(f, -1), (f, 1), (0, 0)]
    }
}

impl Jumps<'_> {
    fn go(&mut self, b: &Board, sq: usize, last: Option<(i32, i32)>) {
        let (w, rules) = (self.w, self.s.rules);
        let sign = self.s.sign();
        let (r, c) = ((sq / w) as i32, (sq % w) as i32);
        let flying = self.king && rules != Checkers;
        let mut extended = false;
        let all = dirs(rules);
        let men = man_dirs(self.s);
        let ways: &[(i32, i32)] =
            if self.king || rules == InternationalDraughts { &all } else { &men };
        for &(dr, dc) in ways {
            if (dr, dc) == (0, 0)
                || (self.king && rules == TurkishDraughts && last == Some((-dr, -dc)))
            {
                continue;
            }
            let on = |k: i32| at(w, w, r + dr * k, c + dc * k);
            let mut k = 1;
            while flying && on(k).is_some_and(|x| b[x] == 0) {
                k += 1;
            }
            let Some(over) = on(k) else { continue };
            if b[over] * sign >= 0 || self.caps.contains(&(over as i16)) {
                continue;
            }
            k += 1;
            while let Some(land) = on(k).filter(|&x| b[x] == 0) {
                extended = true;
                self.caps.push(over as i16);
                self.path.push(land as i16);
                let crowned = !self.king
                    && rules == Checkers
                    && land / w == if self.s.side == 0 { 0 } else { w - 1 };
                if crowned {
                    self.finish(land);
                } else if rules == TurkishDraughts {
                    let mut n = b.clone();
                    n[over] = 0;
                    self.go(&n, land, Some((dr, dc)));
                } else {
                    self.go(b, land, Some((dr, dc)));
                }
                self.caps.pop();
                self.path.pop();
                if !flying {
                    break;
                }
                k += 1;
            }
        }
        if !extended && !self.caps.is_empty() {
            self.finish(sq);
        }
    }

    fn finish(&mut self, to: usize) {
        self.out.push(Move {
            path: self.path.clone(),
            captured: self.caps.clone(),
            ..Move::take(self.origin, to, true)
        });
    }
}

pub fn moves(s: &State) -> Vec<Move> {
    let w = s.rules.width();
    let sign = s.sign();
    let mut j =
        Jumps { s, w, origin: 0, king: false, path: vec![], caps: vec![], out: vec![] };
    for sq in 0..w * w {
        if s.board[sq] * sign > 0 {
            j.origin = sq;
            j.king = s.board[sq].abs() == 2;
            let mut b = s.board.clone();
            b[sq] = 0;
            j.go(&b, sq, None);
        }
    }
    let mut caps = j.out;
    if !caps.is_empty() {
        if s.rules != Checkers {
            let most = caps.iter().map(|m| m.captured.len()).max().unwrap();
            caps.retain(|m| m.captured.len() == most);
        }
        // The same start, end and pieces by different ways count once.
        let mut seen: Vec<(i16, i16, Vec<i16>)> = vec![];
        caps.retain(|m| {
            let mut c = m.captured.clone();
            c.sort_unstable();
            let k = (m.from, m.to, c);
            let new = !seen.contains(&k);
            if new {
                seen.push(k);
            }
            new
        });
        return caps;
    }
    let mut out = vec![];
    for sq in 0..w * w {
        let p = s.board[sq] * sign;
        if p <= 0 {
            continue;
        }
        let (r, c) = ((sq / w) as i32, (sq % w) as i32);
        if p == 1 {
            for (dr, dc) in man_dirs(s) {
                if (dr, dc) != (0, 0) {
                    if let Some(to) = at(w, w, r + dr, c + dc).filter(|&x| s.board[x] == 0) {
                        out.push(Move::new(sq, to));
                    }
                }
            }
            continue;
        }
        for (dr, dc) in dirs(s.rules) {
            let mut k = 1;
            while let Some(to) = at(w, w, r + dr * k, c + dc * k).filter(|&x| s.board[x] == 0) {
                out.push(Move::new(sq, to));
                if s.rules == Checkers {
                    break;
                }
                k += 1;
            }
        }
    }
    out
}

pub fn play(s: &State, m: &Move) -> State {
    let w = s.rules.width();
    let mut n = s.next();
    let p = s.board[m.from as usize];
    n.board[m.from as usize] = 0;
    for &c in &m.captured {
        n.board[c as usize] = 0;
    }
    let last = if s.side == 0 { 0 } else { w - 1 };
    let to = m.to as usize;
    n.board[to] = if p.abs() == 1 && to / w == last { p * 2 } else { p };
    n.quiet = if p.abs() == 2 && m.captured.is_empty() { s.quiet + 1 } else { 0 };
    n
}

pub fn text(rules: Rules, m: &Move) -> String {
    let name = |x: i16| rules.square_name(x as usize);
    if m.captured.is_empty() {
        return format!("{}-{}", name(m.from), name(m.to));
    }
    let mut t = name(m.from);
    for &p in &m.path {
        t.push('x');
        t += &name(p);
    }
    t
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    let sq: Vec<i16> = token
        .split(['-', 'x', ':', 'X'])
        .map(|p| s.rules.square(p).map(|x| x as i16))
        .collect::<Option<_>>()?;
    if sq.len() < 2 || s.board[sq[0] as usize] * s.sign() <= 0 {
        return None;
    }
    let (from, to) = (sq[0], sq[sq.len() - 1]);
    let mid = &sq[1..sq.len() - 1];
    let hits: Vec<Move> =
        moves(s).into_iter().filter(|m| m.from == from && m.to == to).collect();
    // The whole way as written first, then any way through its squares.
    let exact = hits.iter().position(|m| m.path == sq[1..] || (m.path.is_empty() && mid.is_empty()));
    let i = exact.or_else(|| hits.iter().position(|m| mid.iter().all(|x| m.path.contains(x))))?;
    hits.into_iter().nth(i)
}

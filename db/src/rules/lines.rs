// The games on the points of a drawn board: alquerque, fox and geese,
// fanorona and nine men's morris.

use super::*;
use std::sync::OnceLock;

const DIRS: [(i32, i32); 8] =
    [(-1, 0), (-1, 1), (0, 1), (1, 1), (1, 0), (1, -1), (0, -1), (-1, -1)];

/// step[d][sq]: the point next to sq in direction d, or -1.
type Steps = [[i16; 49]; 8];

pub fn valid(rules: Rules, sq: usize) -> bool {
    let (r, c) = (sq / 7, sq % 7);
    match rules {
        FoxGeese | FoxGeese17 => (2..=4).contains(&r) || (2..=4).contains(&c),
        Morris => match r {
            3 => c != 3,
            _ => {
                let k = r.min(6 - r);
                c == k || c == 3 || c == 6 - k
            }
        },
        _ => true,
    }
}

fn steps(rules: Rules) -> &'static Steps {
    static T: OnceLock<[Steps; 4]> = OnceLock::new();
    let all = T.get_or_init(|| [Alquerque, Fanorona, FoxGeese, Morris].map(build));
    &all[match rules {
        Alquerque => 0,
        Fanorona => 1,
        Morris => 3,
        _ => 2,
    }]
}

fn build(rules: Rules) -> Steps {
    let (w, h) = (rules.width(), rules.height());
    let mut t = [[-1; 49]; 8];
    for sq in 0..w * h {
        if !valid(rules, sq) {
            continue;
        }
        let (r, c) = ((sq / w) as i32, (sq % w) as i32);
        for (d, (dr, dc)) in DIRS.into_iter().enumerate() {
            if d % 2 == 1 && (rules == Morris || (r + c) % 2 == 1) {
                continue;
            }
            let mut k = 1;
            while let Some(x) = at(w, h, r + dr * k, c + dc * k) {
                if rules == Morris && x == 24 {
                    break;
                }
                if valid(rules, x) {
                    t[d][sq] = x as i16;
                    break;
                }
                if rules != Morris {
                    break;
                }
                k += 1;
            }
        }
    }
    t
}

fn step(t: &Steps, d: usize, sq: usize) -> Option<usize> {
    let x = t[d][sq];
    (x >= 0).then_some(x as usize)
}

pub fn initial(rules: Rules) -> State {
    let mut s = State::empty(rules);
    match rules {
        Alquerque => {
            for sq in 0..10 {
                s.board[sq] = -1;
                s.board[24 - sq] = 1;
            }
            s.board[10] = -1;
            s.board[11] = -1;
            s.board[13] = 1;
            s.board[14] = 1;
        }
        Fanorona => s.board[..45].copy_from_slice(&FANORONA),
        Morris => s.hands = [[9, 0, 0, 0, 0, 0, 0, 0, 0]; 2],
        _ => {
            for sq in 28..35 {
                s.board[sq] = 1;
            }
            for r in [5, 6] {
                for c in 2..=4 {
                    s.board[r * 7 + c] = 1;
                }
            }
            if rules == FoxGeese17 {
                for sq in [21, 22, 26, 27] {
                    s.board[sq] = 1;
                }
                s.board[24] = -1;
            } else {
                s.board[3] = -1;
            }
        }
    }
    s
}

const FANORONA: [i8; 45] = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, //
    -1, -1, -1, -1, -1, -1, -1, -1, -1, //
    -1, 1, -1, 1, 0, -1, 1, -1, 1, //
    1, 1, 1, 1, 1, 1, 1, 1, 1, //
    1, 1, 1, 1, 1, 1, 1, 1, 1,
];

/// Jump chains over enemy men; `complete`: only those that cannot go on.
#[allow(clippy::too_many_arguments)]
fn jumps(
    t: &Steps,
    b: &[i8],
    from: usize,
    at: usize,
    enemy: i8,
    complete: bool,
    path: &mut Vec<i16>,
    taken: &mut Vec<i16>,
    out: &mut Vec<Move>,
) {
    let mut further = false;
    let make = |path: &[i16], taken: &[i16]| Move {
        path: path.to_vec(),
        captured: taken.to_vec(),
        ..Move::take(from, path[path.len() - 1] as usize, true)
    };
    for d in 0..8 {
        let Some(over) = step(t, d, at) else { continue };
        let Some(land) = step(t, d, over) else { continue };
        if b[over] != enemy
            || taken.contains(&(over as i16))
            || b[land] != 0
            || path.contains(&(land as i16))
        {
            continue;
        }
        further = true;
        path.push(land as i16);
        taken.push(over as i16);
        if !complete {
            out.push(make(path, taken));
        }
        jumps(t, b, from, land, enemy, complete, path, taken, out);
        path.pop();
        taken.pop();
    }
    if complete && !further && !path.is_empty() {
        out.push(make(path, taken));
    }
}

pub fn moves(s: &State) -> Vec<Move> {
    let t = steps(s.rules);
    let own = s.sign();
    let b = &s.board;
    let mut out = vec![];
    match s.rules {
        Alquerque => {
            for sq in 0..25 {
                if b[sq] == own {
                    jumps(t, b, sq, sq, -own, true, &mut vec![], &mut vec![], &mut out);
                }
            }
            if out.is_empty() {
                let ways: [usize; 5] = if s.side == 0 { [0, 1, 2, 6, 7] } else { [2, 3, 4, 5, 6] };
                walk(t, b, own, &ways, &mut out);
            }
        }
        FoxGeese | FoxGeese17 => {
            if s.side == 0 {
                let win = if s.rules == FoxGeese17 { 8 } else { 4 };
                if b.iter().filter(|&&p| p == 1).count() > win {
                    walk(t, b, 1, &[0, 1, 2, 6, 7], &mut out);
                }
            } else if let Some(fox) = b.iter().position(|&p| p == -1) {
                jumps(t, b, fox, fox, 1, false, &mut vec![], &mut vec![], &mut out);
                walk(t, b, -1, &[0, 1, 2, 3, 4, 5, 6, 7], &mut out);
            }
        }
        Fanorona => fanorona(s, t, &mut out),
        _ => morris(s, t, &mut out),
    }
    out
}

fn walk(t: &Steps, b: &[i8], own: i8, ways: &[usize], out: &mut Vec<Move>) {
    for sq in 0..b.len() {
        if b[sq] == own {
            for &d in ways {
                if let Some(to) = step(t, d, sq).filter(|&x| b[x] == 0) {
                    out.push(Move::new(sq, to));
                }
            }
        }
    }
}

struct Chain<'a> {
    t: &'a Steps,
    own: i8,
    from: usize,
    first: bool,
    path: Vec<i16>,
    taken: Vec<i16>,
    seen: std::collections::HashSet<String>,
    out: Vec<Move>,
}

impl Chain<'_> {
    fn go(&mut self, b: &Board, at: usize, last: usize, visited: u64) {
        for d in 0..8 {
            if d == last {
                continue;
            }
            let Some(to) = step(self.t, d, at).filter(|&x| b[x] == 0 && visited >> x & 1 == 0)
            else {
                continue;
            };
            let back = (d + 4) % 8;
            for (start, way) in [(step(self.t, d, to), d), (step(self.t, back, at), back)] {
                let mut x = start;
                let mut n = b.clone();
                let count = self.taken.len();
                while let Some(q) = x.filter(|&q| b[q] == -self.own) {
                    self.taken.push(q as i16);
                    n[q] = 0;
                    x = step(self.t, way, q);
                }
                if self.taken.len() == count {
                    continue;
                }
                n[to] = self.own;
                n[at] = 0;
                self.path.push(to as i16);
                let m = Move {
                    path: self.path.clone(),
                    captured: self.taken.clone(),
                    ..Move::take(self.from, to, true)
                };
                if self.seen.insert(m.id()) {
                    self.out.push(m);
                }
                if !self.first {
                    self.go(&n, to, d, visited | 1 << to);
                }
                self.path.pop();
                self.taken.truncate(count);
            }
        }
    }
}

fn fanorona(s: &State, t: &Steps, out: &mut Vec<Move>) {
    let first = s.side == 0 && s.board[..] == FANORONA;
    let mut c = Chain {
        t,
        own: s.sign(),
        from: 0,
        first,
        path: vec![],
        taken: vec![],
        seen: Default::default(),
        out: vec![],
    };
    for sq in 0..45 {
        if s.board[sq] == c.own {
            c.from = sq;
            c.go(&s.board, sq, 99, 1 << sq);
        }
    }
    *out = c.out;
    if out.is_empty() {
        walk(t, &s.board, s.sign(), &[0, 1, 2, 3, 4, 5, 6, 7], out);
    }
}

/// The rows of three through each point.
fn mills() -> &'static [[usize; 3]; 16] {
    static M: OnceLock<[[usize; 3]; 16]> = OnceLock::new();
    M.get_or_init(|| {
        let mut out = [[0; 3]; 16];
        let mut n = 0;
        for turn in [false, true] {
            for a in 0..7 {
                let row: Vec<usize> = (0..7)
                    .map(|b| if turn { b * 7 + a } else { a * 7 + b })
                    .filter(|&x| valid(Morris, x))
                    .collect();
                for m in row.chunks(3) {
                    out[n].copy_from_slice(m);
                    n += 1;
                }
            }
        }
        out
    })
}

fn in_mill(b: &[i8], sq: usize) -> bool {
    mills().iter().any(|m| m.contains(&sq) && m.iter().all(|&x| b[x] == b[sq]))
}

fn morris(s: &State, t: &Steps, out: &mut Vec<Move>) {
    let own = s.sign();
    let b = &s.board;
    let hand = s.hands[s.side as usize][0];
    let men = b.iter().filter(|&&p| p == own).count();
    if hand == 0 && men < 3 {
        return;
    }
    let mut add = |from: Option<usize>, to: usize| {
        let mut n = b.clone();
        if let Some(f) = from {
            n[f] = 0;
        }
        n[to] = own;
        let m = from.map_or_else(|| Move::stone(to), |f| Move::new(f, to));
        if in_mill(&n, to) {
            let all: Vec<usize> = (0..49).filter(|&x| n[x] == -own).collect();
            let free: Vec<usize> = all.iter().copied().filter(|&x| !in_mill(&n, x)).collect();
            let takes = if free.is_empty() { all } else { free };
            if !takes.is_empty() {
                for x in takes {
                    out.push(Move { captured: vec![x as i16], capture: true, ..m.clone() });
                }
                return;
            }
        }
        out.push(m);
    };
    let empty = |x: &usize| valid(Morris, *x) && b[*x] == 0;
    if hand > 0 {
        (0..49).filter(empty).for_each(|x| add(None, x));
        return;
    }
    for from in 0..49 {
        if b[from] != own {
            continue;
        }
        if men == 3 {
            (0..49).filter(empty).for_each(|x| add(Some(from), x));
        } else {
            for d in 0..8 {
                if let Some(to) = step(t, d, from).filter(|&x| b[x] == 0) {
                    add(Some(from), to);
                }
            }
        }
    }
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    if m.from >= 0 {
        n.board[m.from as usize] = 0;
    } else {
        n.hands[s.side as usize][0] = n.hands[s.side as usize][0].saturating_sub(1);
    }
    for &c in &m.captured {
        n.board[c as usize] = 0;
    }
    n.board[m.to as usize] = s.sign();
    n.quiet = if m.captured.is_empty() { s.quiet + 1 } else { 0 };
    n
}

/// "a1-b2", "c1-e3-c5xd2xd4", "d4", "d2-d3xa7".
pub fn text(rules: Rules, m: &Move) -> String {
    let name = |x: i16| rules.square_name(x as usize);
    let mut t = String::new();
    if m.from >= 0 {
        t += &name(m.from);
        t.push('-');
    }
    if m.path.is_empty() {
        t += &name(m.to);
    } else {
        t += &m.path.iter().map(|&p| name(p)).collect::<Vec<_>>().join("-");
    }
    for &c in &m.captured {
        t.push('x');
        t += &name(c);
    }
    t
}

/// The games written as squares and what is taken (these, konane, tafl).
pub fn parse(s: &State, token: &str) -> Option<Move> {
    let t = token.to_lowercase();
    let all = s.moves();
    if let Some(m) = all.iter().find(|m| s.text(m) == t) {
        return Some(m.clone());
    }
    // Without the captures, or with squares left out on the way.
    let mut parts = t.split('x');
    let way: Vec<i16> = parts
        .next()?
        .split('-')
        .map(|p| s.rules.square(p).map(|x| x as i16))
        .collect::<Option<_>>()?;
    let caps: Vec<i16> =
        parts.map(|p| s.rules.square(p).map(|x| x as i16)).collect::<Option<_>>()?;
    let to = *way.last()?;
    let fits = |m: &&Move| {
        m.to == to
            && (if way.len() > 1 { m.from == way[0] } else { m.from < 0 })
            && way[1..].iter().all(|x| *x == to || m.path.contains(x))
            && caps.iter().all(|x| m.captured.contains(x))
    };
    let mut hits = all.iter().filter(fits);
    let one = hits.next()?.clone();
    // More than one way: the record does not say which.
    hits.next().is_none().then_some(one)
}

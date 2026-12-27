// Konane, the mancala games, the tafl games and gomoku.

use super::*;

pub fn initial(rules: Rules) -> State {
    let mut s = State::empty(rules);
    match rules {
        Konane => {
            for sq in 0..64 {
                s.board[sq] = if (sq / 8 + sq % 8) % 2 == 0 { 1 } else { -1 };
            }
        }
        Mangala | Kalah | Oware => {
            s.board.fill(4);
            s.board[6] = 0;
            s.board[13] = 0;
        }
        _ => tafl_start(&mut s),
    }
    s
}

pub fn moves(s: &State) -> Vec<Move> {
    match s.rules {
        Konane => konane(s),
        Mangala | Kalah | Oware => mancala(s),
        Hnefatafl | Tablut | Brandubh => tafl(s),
        _ if s.flag => vec![],
        _ => (0..225).filter(|&x| s.board[x] == 0).map(Move::stone).collect(),
    }
}

pub fn play(s: &State, m: &Move) -> State {
    match s.rules {
        Mangala | Kalah | Oware => return sow_play(s, m),
        Gomoku | GomokuStd => {
            let mut n = s.next();
            n.board[m.to as usize] = s.sign();
            n.flag = five(&n.board, m.to as usize, s.rules == GomokuStd);
            return n;
        }
        _ => {}
    }
    let mut n = s.next();
    if m.from >= 0 {
        n.board[m.to as usize] = n.board[m.from as usize];
        n.board[m.from as usize] = 0;
    }
    n.flag = false;
    for &c in &m.captured {
        n.flag |= n.board[c as usize] == -2;
        n.board[c as usize] = 0;
    }
    n
}

// ---------------------------------------------------------------- konane

const AROUND: [(i32, i32); 4] = [(-1, 0), (0, 1), (1, 0), (0, -1)];

fn konane(s: &State) -> Vec<Move> {
    let b = &s.board;
    let own = s.sign();
    let lift = |sq: usize| Move { captured: vec![sq as i16], capture: true, ..Move::stone(sq) };
    let holes: Vec<usize> = (0..64).filter(|&x| b[x] == 0).collect();
    match holes[..] {
        [] => return [0, 27, 36, 63].into_iter().filter(|&x| b[x] == own).map(lift).collect(),
        [h] => {
            return AROUND
                .into_iter()
                .filter_map(|(dr, dc)| at(8, 8, (h / 8) as i32 + dr, (h % 8) as i32 + dc))
                .filter(|&x| b[x] == own)
                .map(lift)
                .collect()
        }
        _ => {}
    }
    let mut out = vec![];
    for from in 0..64 {
        if b[from] != own {
            continue;
        }
        let (r, c) = ((from / 8) as i32, (from % 8) as i32);
        for (dr, dc) in AROUND {
            let (mut path, mut taken) = (vec![], vec![]);
            let mut k = 0;
            while let (Some(over), Some(land)) = (
                at(8, 8, r + dr * (k + 1), c + dc * (k + 1)),
                at(8, 8, r + dr * (k + 2), c + dc * (k + 2)),
            ) {
                if b[over] != -own || b[land] != 0 {
                    break;
                }
                taken.push(over as i16);
                path.push(land as i16);
                out.push(Move {
                    path: path.clone(),
                    captured: taken.clone(),
                    ..Move::take(from, land, true)
                });
                k += 2;
            }
        }
    }
    out
}

// --------------------------------------------------------------- mancala

fn store(side: u8) -> usize {
    if side == 0 { 6 } else { 13 }
}

fn pits(side: u8) -> std::ops::Range<usize> {
    if side == 0 { 0..6 } else { 7..13 }
}

fn row(b: &[i8], side: u8) -> i32 {
    b[pits(side)].iter().map(|&n| n as i32).sum()
}

/// The board after sowing pit `pit` and its captures, the last place and
/// the stones taken.
fn sow(s: &State, pit: usize) -> (Board, usize, i32) {
    let side = s.side;
    let mut b = s.board.clone();
    let n = b[pit];
    b[pit] = 0;
    let mut left = n;
    let mut last = pit;
    if s.rules == Mangala && n > 1 {
        b[pit] = 1;
        left -= 1;
    }
    let mut i = pit;
    while left > 0 {
        i = (i + 1) % 14;
        if i == store(side ^ 1) || (s.rules == Oware && (i == store(side) || i == pit)) {
            continue;
        }
        b[i] += 1;
        last = i;
        left -= 1;
    }
    let own = store(side);
    let mut took = 0;
    let across = |b: &mut Board| {
        let o = 12 - last;
        if b[o] == 0 {
            return 0;
        }
        let t = b[o] + 1;
        b[own] += t;
        b[o] = 0;
        b[last] = 0;
        t as i32
    };
    let mine = pits(side).contains(&last);
    let theirs = pits(side ^ 1).contains(&last);
    match s.rules {
        Mangala if theirs && b[last] % 2 == 0 => {
            took = b[last] as i32;
            b[own] += b[last];
            b[last] = 0;
        }
        Mangala | Kalah if mine && b[last] == 1 => took = across(&mut b),
        Oware if theirs => {
            let first = pits(side ^ 1).start;
            let mut from = last + 1;
            while from > first && matches!(b[from - 1], 2 | 3) {
                from -= 1;
            }
            let sum: i32 = b[from..=last].iter().map(|&n| n as i32).sum();
            if from <= last && sum < row(&b, side ^ 1) {
                b[from..=last].fill(0);
                b[own] += sum as i8;
                took = sum;
            }
        }
        _ => {}
    }
    (b, last, took)
}

fn mancala(s: &State) -> Vec<Move> {
    let b = &s.board;
    let oware = s.rules == Oware;
    if !oware && (row(b, 0) == 0 || row(b, 1) == 0) {
        return vec![];
    }
    let starving = oware && row(b, s.side ^ 1) == 0;
    let mut out = vec![];
    for pit in pits(s.side) {
        if b[pit] == 0 {
            continue;
        }
        let (n, last, took) = sow(s, pit);
        if starving && row(&n, s.side ^ 1) == 0 {
            continue;
        }
        let (x, y) = (row(&n, 0), row(&n, 1));
        let sweep = if oware || (x > 0 && y > 0) { 0 } else { x + y };
        out.push(Move::take(pit, last, took > 0 || sweep > 0));
    }
    out
}

pub fn oware_over(s: &State) -> bool {
    s.board[6] > 24 || s.board[13] > 24 || s.quiet >= 200
}

fn sow_play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    let (b, last, took) = sow(s, m.from as usize);
    n.board = b;
    if s.rules == Oware {
        n.quiet = if took > 0 { 0 } else { s.quiet + 1 };
        return n;
    }
    if row(&n.board, 0) == 0 || row(&n.board, 1) == 0 {
        for side in 0..2u8 {
            let to = store(if s.rules == Kalah { side } else { side ^ 1 });
            let sum = row(&n.board, side) as i8;
            n.board[to] += sum;
            n.board[pits(side)].fill(0);
        }
    } else if last == store(s.side) {
        n.side = s.side;
    }
    n
}

pub fn mancala_text(s: &State, m: &Move) -> String {
    let mut t = s.rules.square_name(m.from as usize);
    if m.capture {
        t.push('x');
    }
    if s.rules != Oware && m.to as usize == store(s.side) {
        t.push('+');
    }
    t
}

pub fn mancala_parse(s: &State, token: &str) -> Option<Move> {
    let k: usize = token.trim_end_matches(['x', '+']).parse().ok()?;
    if !(1..=6).contains(&k) {
        return None;
    }
    let pit = pits(s.side).start + k - 1;
    mancala(s).into_iter().find(|m| m.from as usize == pit)
}

// ------------------------------------------------------------------ tafl

fn tafl_start(s: &mut State) {
    let n = s.rules.width();
    let m = n / 2;
    let mut put = |r: usize, c: usize, p: i8| s.board[r * n + c] = p;
    let arm = match n {
        11 => 2,
        9 => 1,
        _ => 0,
    };
    for k in m - arm..=m + arm {
        put(0, k, 1);
        put(n - 1, k, 1);
        put(k, 0, 1);
        put(k, n - 1, 1);
    }
    put(1, m, 1);
    put(n - 2, m, 1);
    put(m, 1, 1);
    put(m, n - 2, 1);
    let reach = if n == 7 { 1 } else { 2 };
    for k in 1..=reach {
        put(m - k, m, -1);
        put(m + k, m, -1);
        put(m, m - k, -1);
        put(m, m + k, -1);
    }
    if n == 11 {
        for (r, c) in [(4, 4), (4, 6), (6, 4), (6, 6)] {
            put(r, c, -1);
        }
    }
    put(m, m, -2);
}

fn tafl(s: &State) -> Vec<Move> {
    let n = s.rules.width();
    let b = &s.board;
    let corners = [0, n - 1, n * (n - 1), n * n - 1];
    let throne = n * n / 2;
    if s.flag || corners.iter().any(|&c| b[c] == -2) || !b.contains(&-2) {
        return vec![];
    }
    let mut out = vec![];
    for from in 0..n * n {
        let p = b[from];
        if p * s.sign() <= 0 {
            continue;
        }
        let (r, c) = ((from / n) as i32, (from % n) as i32);
        for (dr, dc) in AROUND {
            let mut k = 1;
            while let Some(to) = at(n, n, r + dr * k, c + dc * k).filter(|&x| b[x] == 0) {
                if p != -2 && (to == throne || corners.contains(&to)) {
                    break;
                }
                out.push(tafl_move(b, n, from, to, &corners));
                k += 1;
            }
        }
    }
    out
}

fn tafl_move(b: &Board, n: usize, from: usize, to: usize, corners: &[usize; 4]) -> Move {
    let mut b = b.clone();
    let throne = n * n / 2;
    let sign = b[from].signum();
    b[to] = b[from];
    b[from] = 0;
    let (r, c) = ((to / n) as i32, (to % n) as i32);
    let mut caps = vec![];
    for (dr, dc) in AROUND {
        let Some(victim) = at(n, n, r + dr, c + dc) else { continue };
        let v = b[victim];
        if v * sign >= 0 {
            continue;
        }
        if v == -2 {
            let (kr, kc) = ((victim / n) as i32, (victim % n) as i32);
            let held = AROUND.into_iter().all(|(dr, dc)| {
                at(n, n, kr + dr, kc + dc)
                    .is_some_and(|x| b[x] == 1 || (x == throne && b[x] == 0))
            });
            if held {
                caps.push(victim as i16);
            }
            continue;
        }
        let Some(far) = at(n, n, r + dr * 2, c + dc * 2) else { continue };
        let hostile =
            if b[far] != 0 { b[far] * v < 0 } else { corners.contains(&far) || far == throne };
        if hostile {
            caps.push(victim as i16);
        }
    }
    Move { capture: !caps.is_empty(), captured: caps, ..Move::new(from, to) }
}

// ---------------------------------------------------------------- gomoku

pub fn five(b: &[i8], sq: usize, exact: bool) -> bool {
    let (r, c) = ((sq / 15) as i32, (sq % 15) as i32);
    [(0, 1), (1, 0), (1, 1), (1, -1)].into_iter().any(|(dr, dc)| {
        let mut n = 1;
        for k in [1, -1] {
            let mut i = k;
            while at(15, 15, r + dr * i, c + dc * i).is_some_and(|x| b[x] == b[sq]) {
                n += 1;
                i += k;
            }
        }
        if exact { n == 5 } else { n >= 5 }
    })
}

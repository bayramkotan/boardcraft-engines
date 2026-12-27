// Chess and its variants (Chess960, Capablanca, Crazyhouse, Three-check,
// King of the Hill, Atomic, Antichess, Horde, Racing Kings), with the
// rules lichess and Fairy-Stockfish play. Pieces: 1 pawn, 2 knight,
// 3 bishop, 4 rook, 5 queen, 6 king, 7 archbishop, 8 chancellor. Castling
// is the king taking its own rook.

use super::*;

const PAWN: i8 = 1;
const ROOK: i8 = 4;
const KING_: i8 = 6;
pub const LETTERS: [&str; 9] = ["", "", "N", "B", "R", "Q", "K", "A", "C"];

pub fn initial(rules: Rules) -> State {
    let mut s = State::empty(rules);
    let w = rules.width();
    if rules == RacingKings {
        let r2 = [-6, -4, -3, -2, 2, 3, 4, 6];
        let r1 = [-5, -4, -3, -2, 2, 3, 4, 5];
        s.board[48..56].copy_from_slice(&r2);
        s.board[56..64].copy_from_slice(&r1);
        return s;
    }
    let back: &[i8] =
        if rules == Capablanca { &[4, 2, 7, 3, 5, 6, 3, 8, 2, 4] } else { &[4, 2, 3, 5, 6, 3, 2, 4] };
    for c in 0..w {
        s.board[c] = -back[c];
        s.board[w + c] = -PAWN;
        if rules != Horde {
            s.board[6 * w + c] = PAWN;
            s.board[7 * w + c] = back[c];
        }
    }
    let k = w as i8 - 1;
    if rules == Horde {
        for sq in 32..64 {
            s.board[sq] = PAWN;
        }
        for c in [1, 2, 5, 6] {
            s.board[24 + c] = PAWN;
        }
        s.castle = [-1, -1, k, 0];
    } else if rules != Antichess {
        s.castle = [k, 0, k, 0];
    }
    s
}

fn king_of(b: &[i8], side: u8) -> Option<usize> {
    let k = if side == 0 { KING_ } else { -KING_ };
    b.iter().position(|&p| p == k)
}

fn attacked_by(rules: Rules, b: &[i8], sq: usize, by: u8) -> bool {
    let w = rules.width();
    let e: i8 = if by == 0 { 1 } else { -1 };
    let (r, c) = ((sq / w) as i32, (sq % w) as i32);
    let pr = if by == 0 { r + 1 } else { r - 1 };
    for dc in [-1, 1] {
        if at(w, 8, pr, c + dc).is_some_and(|x| b[x] == e * PAWN) {
            return true;
        }
    }
    for (dr, dc) in KNIGHT {
        if at(w, 8, r + dr, c + dc).is_some_and(|x| matches!(b[x] * e, 2 | 7 | 8)) {
            return true;
        }
    }
    if rules != Atomic {
        for (dr, dc) in KING {
            if at(w, 8, r + dr, c + dc).is_some_and(|x| b[x] == e * KING_) {
                return true;
            }
        }
    }
    let ray = |dirs: &[(i32, i32)], kinds: [i8; 3]| {
        dirs.iter().any(|&(dr, dc)| {
            let (mut nr, mut nc) = (r + dr, c + dc);
            while let Some(x) = at(w, 8, nr, nc) {
                if b[x] != 0 {
                    return kinds.contains(&(b[x] * e));
                }
                nr += dr;
                nc += dc;
            }
            false
        })
    };
    ray(&DIAG, [3, 5, 7]) || ray(&ORTH, [4, 5, 8])
}

fn adjacent(w: usize, a: usize, b: usize) -> bool {
    (a / w).abs_diff(b / w) <= 1 && (a % w).abs_diff(b % w) <= 1
}

fn king_attacked(rules: Rules, b: &[i8], side: u8) -> bool {
    if rules == Antichess {
        return false;
    }
    let Some(k) = king_of(b, side) else { return false };
    if rules == Atomic && king_of(b, side ^ 1).is_some_and(|o| adjacent(8, k, o)) {
        return false;
    }
    attacked_by(rules, b, k, side ^ 1)
}

pub fn in_check(s: &State) -> bool {
    king_attacked(s.rules, &s.board, s.side)
}

fn white_arrived(b: &[i8]) -> bool {
    king_of(b, 0).is_some_and(|k| k < 8)
}

/// A rule of the variant has ended the game.
fn rule_end(s: &State) -> bool {
    let b = &s.board;
    match s.rules {
        ThreeCheck => s.checks.iter().any(|&n| n >= 3),
        KingOfTheHill => {
            king_of(b, s.side ^ 1).is_some_and(|k| matches!(k, 27 | 28 | 35 | 36))
        }
        Atomic => king_of(b, 0).is_none() || king_of(b, 1).is_none(),
        Horde => !b.iter().any(|&p| p > 0),
        RacingKings => {
            king_of(b, 1).is_some_and(|k| k < 8) || (white_arrived(b) && s.side == 0)
        }
        _ => false,
    }
}

fn is_castle(s: &State, m: &Move) -> bool {
    m.drop == 0 && m.from >= 0 && {
        let p = s.board[m.from as usize];
        p.abs() == KING_ && s.board[m.to as usize] == p.signum() * ROOK
    }
}

fn castle_target(w: usize, m: &Move) -> usize {
    let row = m.from as usize / w;
    row * w + if m.to > m.from { w - 2 } else { 2 }
}

fn promotions(rules: Rules) -> &'static [u8] {
    match rules {
        Capablanca => &[5, 8, 7, 4, 3, 2],
        Antichess => &[5, 4, 3, 2, 6],
        _ => &[5, 4, 3, 2],
    }
}

fn pawn_to(s: &State, from: usize, to: usize, capture: bool, out: &mut Vec<Move>) {
    let last = if s.side == 0 { 0 } else { 7 };
    if to / s.rules.width() == last {
        for &promo in promotions(s.rules) {
            out.push(Move { promo, ..Move::take(from, to, capture) });
        }
    } else {
        out.push(Move::take(from, to, capture));
    }
}

/// The moves of the piece on `sq`, checks aside (no castling).
fn piece_moves(s: &State, sq: usize, out: &mut Vec<Move>) {
    let w = s.rules.width();
    let b = &s.board;
    let sign = s.sign();
    let (r, c) = ((sq / w) as i32, (sq % w) as i32);
    let t = b[sq].abs();
    let step = |dr: i32, dc: i32, out: &mut Vec<Move>| {
        if let Some(to) = at(w, 8, r + dr, c + dc) {
            let x = b[to] * sign;
            if x > 0 || (x < 0 && t == KING_ && s.rules == Atomic) {
                return;
            }
            out.push(Move::take(sq, to, x < 0));
        }
    };
    if t == PAWN {
        let fwd = if s.side == 0 { -1 } else { 1 };
        if let Some(to) = at(w, 8, r + fwd, c).filter(|&x| b[x] == 0) {
            pawn_to(s, sq, to, false, out);
            let two = r == if s.side == 0 { 6 } else { 1 }
                || (s.rules == Horde && s.side == 0 && r == 7);
            if two {
                if let Some(to) = at(w, 8, r + 2 * fwd, c).filter(|&x| b[x] == 0) {
                    out.push(Move::new(sq, to));
                }
            }
        }
        for dc in [-1, 1] {
            let Some(to) = at(w, 8, r + fwd, c + dc) else { continue };
            if b[to] * sign < 0 {
                pawn_to(s, sq, to, true, out);
            } else if b[to] == 0 && to as i16 == s.ep {
                out.push(Move::take(sq, to, true));
            }
        }
        return;
    }
    if matches!(t, 2 | 7 | 8) {
        for (dr, dc) in KNIGHT {
            step(dr, dc, out);
        }
    }
    if t == KING_ {
        for (dr, dc) in KING {
            step(dr, dc, out);
        }
    }
    let mut slide = |dirs: &[(i32, i32)]| {
        for &(dr, dc) in dirs {
            let (mut nr, mut nc) = (r + dr, c + dc);
            while let Some(to) = at(w, 8, nr, nc) {
                if b[to] != 0 {
                    if b[to] * sign < 0 {
                        out.push(Move::take(sq, to, true));
                    }
                    break;
                }
                out.push(Move::new(sq, to));
                nr += dr;
                nc += dc;
            }
        }
    };
    if matches!(t, 3 | 5 | 7) {
        slide(&DIAG);
    }
    if matches!(t, 4 | 5 | 8) {
        slide(&ORTH);
    }
}

fn castling(s: &State, out: &mut Vec<Move>) {
    if matches!(s.rules, Antichess | RacingKings) {
        return;
    }
    let base = s.side as usize * 2;
    if s.castle[base] < 0 && s.castle[base + 1] < 0 {
        return;
    }
    let w = s.rules.width();
    let row = if s.side == 0 { 7 } else { 0 };
    let Some(k) = king_of(&s.board, s.side).filter(|k| k / w == row) else { return };
    if in_check(s) {
        return;
    }
    for wing in 0..2 {
        let f = s.castle[base + wing];
        if f < 0 {
            continue;
        }
        let rook = row * w + f as usize;
        if s.board[rook] != s.sign() * ROOK {
            continue;
        }
        let king_to = row * w + if wing == 0 { w - 2 } else { 2 };
        let rook_to = row * w + if wing == 0 { w - 3 } else { 3 };
        let lo = k.min(rook).min(king_to).min(rook_to);
        let hi = k.max(rook).max(king_to).max(rook_to);
        if (lo..=hi).any(|x| x != k && x != rook && s.board[x] != 0) {
            continue;
        }
        let (a, z) = (k.min(king_to), k.max(king_to));
        if (a..=z).any(|x| x != k && attacked_by(s.rules, &s.board, x, s.side ^ 1)) {
            continue;
        }
        out.push(Move::new(k, rook));
    }
}

fn drops(s: &State, out: &mut Vec<Move>) {
    if s.rules != Crazyhouse {
        return;
    }
    for t in 1..=5u8 {
        if s.hands[s.side as usize][t as usize] == 0 {
            continue;
        }
        for sq in 0..64 {
            if s.board[sq] == 0 && !(t == 1 && (sq < 8 || sq >= 56)) {
                out.push(Move { drop: t, ..Move::stone(sq) });
            }
        }
    }
}

fn legal_after(s: &State, b: &[i8]) -> bool {
    if s.rules == Antichess || (s.rules == Horde && s.side == 0) {
        return true;
    }
    let Some(own) = king_of(b, s.side) else { return false };
    if s.rules == Atomic {
        match king_of(b, s.side ^ 1) {
            None => return true,
            Some(o) if adjacent(8, own, o) => return true,
            _ => {}
        }
    }
    if attacked_by(s.rules, b, own, s.side ^ 1) {
        return false;
    }
    if s.rules == RacingKings {
        if let Some(o) = king_of(b, s.side ^ 1) {
            return !attacked_by(s.rules, b, o, s.side);
        }
    }
    true
}

fn is_legal(s: &State, m: &Move) -> bool {
    legal_after(s, &apply(s, m).board)
        && !(s.rules == RacingKings
            && s.side == 1
            && white_arrived(&s.board)
            && !(s.board[m.from as usize] == -KING_ && m.to < 8))
}

pub fn moves(s: &State) -> Vec<Move> {
    if rule_end(s) {
        return vec![];
    }
    let mut out = Vec::with_capacity(48);
    let sign = s.sign();
    for sq in 0..s.board.len() {
        if s.board[sq] * sign > 0 {
            piece_moves(s, sq, &mut out);
        }
    }
    castling(s, &mut out);
    drops(s, &mut out);
    if s.rules == Antichess {
        if out.iter().any(|m| m.capture) {
            out.retain(|m| m.capture);
        }
        return out;
    }
    out.retain(|m| is_legal(s, m));
    out
}

fn apply(s: &State, m: &Move) -> State {
    let w = s.rules.width();
    let mut n = s.next();
    let sign = s.sign();
    let side = s.side as usize;
    n.ep = -1;
    n.quiet += 1;
    let zh = s.rules == Crazyhouse;
    let to = m.to as usize;
    if m.drop != 0 {
        n.board[to] = sign * m.drop as i8;
        n.hands[side][m.drop as usize] -= 1;
    } else if is_castle(s, m) {
        let from = m.from as usize;
        let king_to = castle_target(w, m);
        let rook_to = from / w * w + if to > from { w - 3 } else { 3 };
        n.board[from] = 0;
        n.board[to] = 0;
        n.board[king_to] = sign * KING_;
        n.board[rook_to] = sign * ROOK;
        n.castle[side * 2] = -1;
        n.castle[side * 2 + 1] = -1;
    } else {
        let from = m.from as usize;
        let p = s.board[from];
        let t = p.abs();
        let mut cap_sq = to;
        if t == PAWN && s.board[to] == 0 && from % w != to % w {
            cap_sq = if s.side == 0 { to + w } else { to - w };
        }
        let captured = s.board[cap_sq];
        if captured != 0 {
            n.board[cap_sq] = 0;
            n.quiet = 0;
            if zh {
                let bit = 1u64 << cap_sq;
                let back = if n.promoted & bit != 0 { 1 } else { captured.unsigned_abs() as usize };
                n.promoted &= !bit;
                n.hands[side][back] += 1;
            }
        }
        n.board[to] = if m.promo != 0 { sign * m.promo as i8 } else { p };
        n.board[from] = 0;
        if zh {
            let bit = 1u64 << from;
            if n.promoted & bit != 0 || m.promo != 0 {
                n.promoted = n.promoted & !bit | 1u64 << to;
            }
        }
        if t == PAWN {
            n.quiet = 0;
            if (to / w).abs_diff(from / w) == 2 && !(s.rules == Horde && s.side == 0 && from / w == 7)
            {
                let c = to % w;
                if (c > 0 && n.board[to - 1] == -sign * PAWN)
                    || (c + 1 < w && n.board[to + 1] == -sign * PAWN)
                {
                    n.ep = ((from + to) / 2) as i16;
                }
            }
        }
        if t == KING_ {
            n.castle[side * 2] = -1;
            n.castle[side * 2 + 1] = -1;
        }
        let mut touched = [from, to, usize::MAX, usize::MAX, usize::MAX, usize::MAX, usize::MAX,
            usize::MAX, usize::MAX, usize::MAX];
        if captured != 0 && s.rules == Atomic {
            n.board[to] = 0;
            for (i, (dr, dc)) in KING.into_iter().enumerate() {
                if let Some(x) = at(w, 8, (to / w) as i32 + dr, (to % w) as i32 + dc) {
                    if n.board[x].abs() > PAWN {
                        n.board[x] = 0;
                        touched[2 + i] = x;
                    }
                }
            }
        }
        for i in 0..4 {
            if n.castle[i] >= 0 {
                let rook = if i < 2 { 7 * w } else { 0 } + n.castle[i] as usize;
                if touched.contains(&rook) {
                    n.castle[i] = -1;
                }
            }
        }
    }
    if n.castle != [-1; 4] {
        for i in 0..4 {
            if n.castle[i] >= 0 {
                let rook = if i < 2 { 7 * w } else { 0 } + n.castle[i] as usize;
                if n.board[rook] != if i < 2 { ROOK } else { -ROOK } {
                    n.castle[i] = -1;
                }
            }
        }
        for side in 0..2usize {
            let row = if side == 0 { 7 } else { 0 };
            if !king_of(&n.board, side as u8).is_some_and(|k| k / w == row) {
                n.castle[side * 2] = -1;
                n.castle[side * 2 + 1] = -1;
            }
        }
    }
    n
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = apply(s, m);
    if s.rules == ThreeCheck {
        if let Some(k) = king_of(&n.board, n.side) {
            if attacked_by(s.rules, &n.board, k, s.side) {
                n.checks[s.side as usize] += 1;
            }
        }
    }
    n
}

/// Squares of the same pieces as `from`'s that could legally go to `to`.
fn twins(s: &State, from: usize, to: usize) -> Vec<usize> {
    let p = s.board[from];
    let mut out = vec![];
    let mut buf = vec![];
    for sq in 0..s.board.len() {
        if sq == from || s.board[sq] != p {
            continue;
        }
        buf.clear();
        piece_moves(s, sq, &mut buf);
        if buf.iter().any(|m| m.to as usize == to && (s.rules == Antichess || is_legal(s, m))) {
            out.push(sq);
        }
    }
    out
}

pub fn san(s: &State, m: &Move) -> String {
    let mut t = san_plain(s, m);
    if s.rules != Antichess {
        let after = play(s, m);
        if in_check(&after) {
            t.push(if !rule_end(&after) && moves(&after).is_empty() { '#' } else { '+' });
        }
    }
    t
}

fn san_plain(s: &State, m: &Move) -> String {
    let name = |sq: i16| s.rules.square_name(sq as usize);
    if m.drop != 0 {
        let l = if m.drop == 1 { "P" } else { LETTERS[m.drop as usize] };
        return format!("{l}@{}", name(m.to));
    }
    if is_castle(s, m) {
        return if m.to > m.from { "O-O".into() } else { "O-O-O".into() };
    }
    let t = s.board[m.from as usize].abs();
    let x = if m.capture { "x" } else { "" };
    if t == PAWN {
        let file = if m.capture { name(m.from)[..1].to_string() } else { String::new() };
        let promo =
            if m.promo != 0 { format!("={}", LETTERS[m.promo as usize]) } else { String::new() };
        return format!("{file}{x}{}{promo}", name(m.to));
    }
    let o = origin(s.rules, m.from as usize, &twins(s, m.from as usize, m.to as usize));
    format!("{}{o}{x}{}", LETTERS[t as usize], name(m.to))
}

fn letter(ch: u8) -> Option<u8> {
    Some(match ch {
        b'P' => 1,
        b'N' => 2,
        b'B' => 3,
        b'R' => 4,
        b'Q' => 5,
        b'K' => 6,
        b'A' => 7,
        b'C' => 8,
        _ => return None,
    })
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    if rule_end(s) || !token.is_ascii() {
        return None;
    }
    let t = token.trim_end_matches(['+', '#', '!', '?']);
    let b = t.as_bytes();
    if b.len() < 2 {
        return None;
    }
    let must_take = || {
        s.rules == Antichess && {
            let mut v = vec![];
            for sq in 0..64 {
                if s.board[sq] * s.sign() > 0 {
                    piece_moves(s, sq, &mut v);
                }
            }
            v.iter().any(|m| m.capture)
        }
    };
    if matches!(b[0], b'O' | b'0' | b'o') {
        let wings = t.bytes().filter(|c| matches!(c, b'O' | b'0' | b'o')).count();
        let mut v = vec![];
        castling(s, &mut v);
        return v
            .into_iter()
            .find(|m| (m.to > m.from) == (wings == 2) && wings <= 3 && is_legal(s, m));
    }
    let w = s.rules.width();
    if let Some(i) = t.find('@') {
        let k = if i == 0 { 1 } else { letter(b[0].to_ascii_uppercase())? };
        let to = s.rules.square(&t[i + 1..])?;
        let ok = s.rules == Crazyhouse
            && k <= 5
            && s.hands[s.side as usize][k as usize] > 0
            && s.board[to] == 0
            && !(k == 1 && (to < 8 || to >= 56));
        let m = Move { drop: k, ..Move::stone(to) };
        return (ok && is_legal(s, &m)).then_some(m);
    }
    // [piece][file][rank][x|-][square][=piece]
    let mut end = b.len();
    let mut promo = 0;
    if !b[end - 1].is_ascii_digit() {
        promo = letter(b[end - 1].to_ascii_uppercase())?;
        end -= 1;
        if end > 0 && matches!(b[end - 1], b'=' | b'/') {
            end -= 1;
        }
    }
    if end < 2 {
        return None;
    }
    let to = s.rules.square(std::str::from_utf8(&b[end - 2..end]).ok()?)?;
    let (kind, mut i) = match letter(b[0]) {
        Some(k) => (k, 1),
        None => (1, 0),
    };
    let (mut file, mut rank) = (None, None);
    while i < end - 2 {
        match b[i] {
            b'x' | b'-' | b':' => {}
            c @ b'a'..=b'j' => file = Some((c - b'a') as usize),
            c @ b'1'..=b'8' => rank = Some(7 - (c - b'1') as usize),
            _ => return None,
        }
        i += 1;
    }
    // Coordinates only ("e2e4"): any piece.
    let any = letter(b[0]).is_none() && file.is_some() && rank.is_some();
    let sign = s.sign();
    let mut hit = None;
    let mut buf = vec![];
    let takes = must_take();
    for sq in 0..s.board.len() {
        let p = s.board[sq] * sign;
        if p <= 0
            || (!any && p != kind as i8)
            || file.is_some_and(|f| sq % w != f)
            || rank.is_some_and(|r| sq / w != r)
        {
            continue;
        }
        buf.clear();
        piece_moves(s, sq, &mut buf);
        for m in buf.drain(..) {
            if m.to as usize != to || m.promo != promo || (takes && !m.capture) {
                continue;
            }
            if s.rules != Antichess && !is_legal(s, &m) {
                continue;
            }
            if hit.is_none() {
                hit = Some(m);
            }
        }
        if any && p == KING_ {
            let mut v = vec![];
            castling(s, &mut v);
            if let Some(m) =
                v.into_iter().find(|m| m.to as usize == to || castle_target(w, m) == to)
            {
                if hit.is_none() || sq.abs_diff(to) > 1 {
                    hit = Some(m).filter(|m| is_legal(s, m)).or(hit);
                }
            }
        }
    }
    hit
}

const FEN: &[u8] = b" pnbrqkac";

pub fn fen(s: &State) -> String {
    let w = s.rules.width();
    let mut o = String::new();
    for r in 0..8 {
        if r > 0 {
            o.push('/');
        }
        let mut gap = 0;
        for c in 0..w {
            let p = s.board[r * w + c];
            if p == 0 {
                gap += 1;
                continue;
            }
            if gap > 0 {
                o += &gap.to_string();
                gap = 0;
            }
            let l = FEN[p.unsigned_abs() as usize] as char;
            o.push(if p > 0 { l.to_ascii_uppercase() } else { l });
            if w == 8 && s.promoted >> (r * w + c) & 1 == 1 {
                o.push('~');
            }
        }
        if gap > 0 {
            o += &gap.to_string();
        }
    }
    if s.rules == Crazyhouse {
        o.push('[');
        for side in 0..2 {
            for t in [5, 4, 3, 2, 1] {
                let l = FEN[t] as char;
                for _ in 0..s.hands[side][t] {
                    o.push(if side == 0 { l.to_ascii_uppercase() } else { l });
                }
            }
        }
        o.push(']');
    }
    o += if s.side == 0 { " w " } else { " b " };
    let mut any = false;
    for i in 0..4 {
        if s.castle[i] < 0 {
            continue;
        }
        any = true;
        let l = if s.rules == Chess960 {
            (b'A' + s.castle[i] as u8) as char
        } else if i % 2 == 0 {
            'K'
        } else {
            'Q'
        };
        o.push(if i < 2 { l } else { l.to_ascii_lowercase() });
    }
    if !any {
        o.push('-');
    }
    o.push(' ');
    if s.ep >= 0 {
        o += &s.rules.square_name(s.ep as usize);
    } else {
        o.push('-');
    }
    if s.rules == ThreeCheck {
        o += &format!(" {}+{}", 3 - s.checks[0].min(3), 3 - s.checks[1].min(3));
    }
    o + &format!(" {} {}", s.quiet, s.ply / 2 + 1)
}

pub fn from_fen(rules: Rules, fen: &str) -> Option<State> {
    let parts: Vec<&str> = fen.split_whitespace().collect();
    let w = rules.width();
    let mut s = State::empty(rules);
    let mut placement = *parts.first()?;
    let mut hand = None;
    if let Some(i) = placement.find('[') {
        hand = Some(placement[i + 1..].trim_end_matches(']'));
        placement = &placement[..i];
    }
    let mut rows: Vec<&str> = placement.split('/').collect();
    if rows.len() == 9 && hand.is_none() {
        hand = rows.pop();
    }
    if rows.len() != 8 {
        return None;
    }
    let kind = |ch: u8| FEN.iter().position(|&x| x == ch.to_ascii_lowercase()).filter(|&t| t > 0);
    for (r, row) in rows.iter().enumerate() {
        let (mut c, mut digits) = (0usize, 0usize);
        for ch in row.bytes() {
            if ch.is_ascii_digit() {
                digits = digits * 10 + (ch - b'0') as usize;
                continue;
            }
            c += digits;
            digits = 0;
            if ch == b'~' {
                if c > 0 && w == 8 {
                    s.promoted |= 1 << (r * w + c - 1);
                }
                continue;
            }
            let t = kind(ch)? as i8;
            if c >= w {
                return None;
            }
            s.board[r * w + c] = if ch.is_ascii_uppercase() { t } else { -t };
            c += 1;
        }
        if c + digits != w {
            return None;
        }
    }
    if rules == Crazyhouse {
        for ch in hand.unwrap_or("").bytes() {
            if let Some(t) = kind(ch).filter(|&t| t <= 5) {
                s.hands[usize::from(ch.is_ascii_lowercase())][t] += 1;
            }
        }
    } else {
        s.promoted = 0;
    }
    s.side = u8::from(parts.get(1) == Some(&"b"));
    if let Some(c) = parts.get(2).filter(|c| **c != "-" && !matches!(rules, Antichess | RacingKings))
    {
        for ch in c.bytes() {
            let side = usize::from(ch.is_ascii_lowercase());
            let row = if side == 0 { 7 } else { 0 };
            let sign = if side == 0 { 1 } else { -1 };
            let Some(k) = (0..w).find(|&c| s.board[row * w + c] == sign * KING_) else { continue };
            let rook = |c: &usize| s.board[row * w + *c] == sign * ROOK;
            let file = match ch.to_ascii_uppercase() {
                b'K' => (k + 1..w).rev().find(rook),
                b'Q' => (0..k).find(rook),
                l => Some(l.wrapping_sub(b'A') as usize).filter(|&f| f < w),
            };
            if let Some(f) = file {
                s.castle[side * 2 + usize::from(f < k)] = f as i8;
            }
        }
    }
    if let Some(sq) = parts.get(3).and_then(|e| rules.square(e)) {
        let row = sq / w + if s.side == 0 { 1 } else { 0 };
        let row = if s.side == 0 { row } else { (sq / w).wrapping_sub(1) };
        let c = sq % w;
        let can = row < 8
            && ((c > 0 && s.board[row * w + c - 1] == s.sign())
                || (c + 1 < w && s.board[row * w + c + 1] == s.sign()));
        if can {
            s.ep = sq as i16;
        }
    }
    let mut i = 4;
    if let Some((a, b)) = parts.get(4).and_then(|p| p.split_once('+')) {
        if let (Ok(a), Ok(b)) = (a.parse::<u8>(), b.parse::<u8>()) {
            s.checks = [3 - a.min(3), 3 - b.min(3)];
            i = 5;
        }
    }
    s.quiet = parts.get(i).and_then(|x| x.parse().ok()).unwrap_or(0);
    let number: u32 = parts.get(i + 1).and_then(|x| x.parse().ok()).unwrap_or(1);
    s.ply = number.saturating_sub(1).min(100_000) * 2 + s.side as u32;
    if let Some(l) = parts.last().and_then(|l| l.strip_prefix('+')) {
        if let Some((a, b)) = l.split_once('+') {
            if let (Ok(a), Ok(b)) = (a.parse::<u8>(), b.parse::<u8>()) {
                s.checks = [a.min(3), b.min(3)];
            }
        }
    }
    if rules != ThreeCheck {
        s.checks = [0; 2];
    }
    Some(s)
}

// Go on 9 x 9, 13 x 13 or 19 x 19 points: Black 1, White -1. The rules
// checked are those every rule set shares: an empty point and no suicide.
// Ko is left to the record (rule sets differ about long cycles).

use super::*;

fn neighbours(n: usize, x: usize) -> impl Iterator<Item = usize> {
    let (r, c) = ((x / n) as i32, (x % n) as i32);
    ORTH.into_iter().filter_map(move |(dr, dc)| at(n, n, r + dr, c + dc))
}

/// The chain on `x`, when it has no liberty left.
fn dead(b: &[i8], n: usize, x: usize) -> Option<Vec<usize>> {
    let colour = b[x];
    let mut seen = [false; 361];
    seen[x] = true;
    let mut chain = vec![x];
    let mut i = 0;
    while i < chain.len() {
        for y in neighbours(n, chain[i]) {
            if b[y] == 0 {
                return None;
            }
            if b[y] == colour && !seen[y] {
                seen[y] = true;
                chain.push(y);
            }
        }
        i += 1;
    }
    Some(chain)
}

fn place(b: &mut Board, n: usize, x: usize, colour: i8) -> bool {
    if b[x] != 0 {
        return false;
    }
    b[x] = colour;
    let mut took = false;
    for y in neighbours(n, x) {
        if b[y] == -colour {
            if let Some(chain) = dead(b, n, y) {
                took = true;
                for z in chain {
                    b[z] = 0;
                }
            }
        }
    }
    took || dead(b, n, x).is_none()
}

pub fn moves(s: &State) -> Vec<Move> {
    let n = s.rules.width();
    let mut out: Vec<Move> = (0..n * n)
        .filter(|&x| {
            s.board[x] == 0
                && (neighbours(n, x).any(|y| s.board[y] == 0)
                    || place(&mut s.board.clone(), n, x, s.sign()))
        })
        .map(Move::stone)
        .collect();
    out.push(Move::pass());
    out
}

pub fn play(s: &State, m: &Move) -> State {
    let mut n = s.next();
    if m.is_pass() {
        n.passes += 1;
        return n;
    }
    n.passes = 0;
    place(&mut n.board, s.rules.width(), m.to as usize, s.sign());
    n
}

pub fn parse(s: &State, token: &str) -> Option<Move> {
    if token.eq_ignore_ascii_case("pass") {
        return Some(Move::pass());
    }
    let x = s.rules.square(token)?;
    place(&mut s.board.clone(), s.rules.width(), x, s.sign()).then(|| Move::stone(x))
}

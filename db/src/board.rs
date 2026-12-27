// A position drawn with letters, for the command line.

use crate::rules::{Move, Rules, State};
use Rules::*;

fn letters(r: Rules) -> &'static str {
    match r {
        Xiangqi | Janggi => " KABNRCP",
        Shatranj | Chaturanga => " PNBRFKS",
        Makruk => " PNBRMKS",
        Shogi => " KRBGSNLP",
        _ => " PNBRQKAC",
    }
}

fn glyph(s: &State, sq: usize) -> String {
    let p = s.board[sq];
    let t = p.unsigned_abs() as usize;
    let first = p > 0;
    let r = s.rules;
    if p == 0 {
        let w = r.width();
        let star = r.is_go() && {
            let (e, n) = (if w == 9 { 2 } else { 3 }, w);
            let on = |x: usize| x == e || x == n - 1 - e || (x == n / 2 && w != 9);
            let (a, b) = (sq / w, sq % w);
            (on(a) && on(b)) || (a == n / 2 && b == n / 2)
        };
        let gone = match r {
            Morris | FoxGeese | FoxGeese17 => !crate::rules::lines::valid(r, sq),
            Checkers | InternationalDraughts => (sq / w + sq % w) % 2 == 0,
            _ => false,
        };
        return if gone { " " } else if star { "+" } else { "." }.into();
    }
    let side = |lower: bool| {
        let (a, b) = r.game().sides;
        let c = if first { a } else { b }.chars().next().unwrap_or('x');
        if lower { c.to_ascii_lowercase().to_string() } else { c.to_string() }
    };
    match r {
        Go9 | Go13 | Go19 | Gomoku | GomokuStd => if first { "X" } else { "O" }.into(),
        TurkishDraughts | Checkers | InternationalDraughts => side(t == 1),
        Hnefatafl | Tablut | Brandubh if t == 2 => "K".into(),
        _ if r.is_chess() || matches!(r, Shatranj | Makruk | Chaturanga | Xiangqi | Janggi | Shogi) => {
            let (plus, t) = if r == Shogi && t > 8 { ("+", t - 8) } else { ("", t) };
            let l = letters(r).as_bytes()[t.min(letters(r).len() - 1)] as char;
            format!("{plus}{}", if first { l } else { l.to_ascii_lowercase() })
        }
        _ => side(false),
    }
}

/// The board with its coordinates; the squares of `last` are marked.
pub fn draw(s: &State, last: Option<&Move>) -> String {
    let r = s.rules;
    let (w, h) = (r.width(), r.height());
    if r.is_mancala() {
        let b = &s.board;
        let top: Vec<String> = (7..13).rev().map(|i| format!("{:>3}", b[i])).collect();
        let low: Vec<String> = (0..6).map(|i| format!("{:>3}", b[i])).collect();
        return format!(
            "        6  5  4  3  2  1   Second\n      {}\n {:>3} {} {:<3}\n      {}\n        1  2  3  4  5  6   First\n",
            top.join(""),
            b[13],
            " ".repeat(19),
            b[6],
            low.join("")
        );
    }
    let marked = |sq: usize| {
        last.is_some_and(|m| m.to == sq as i16 || (m.from == sq as i16 && m.from >= 0))
    };
    let mut o = String::new();
    for row in 0..h {
        let label = match r {
            Shogi => ((b'a' + row as u8) as char).to_string(),
            Xiangqi => (9 - row).to_string(),
            Checkers | InternationalDraughts => String::new(),
            _ => (h - row).to_string(),
        };
        o += &format!("{label:>3} ");
        for c in 0..w {
            let sq = row * w + c;
            let g = glyph(s, sq);
            let (a, z) = if marked(sq) { ('[', ']') } else { (' ', ' ') };
            if g.len() > 1 {
                // "+P" takes the place before the letter.
                o += &format!("{g}{z}");
            } else {
                o += &format!("{a}{g}{z}");
            }
        }
        while o.ends_with(' ') {
            o.pop();
        }
        o.push('\n');
    }
    if !matches!(r, Checkers | InternationalDraughts) {
        o += "    ";
        for c in 0..w {
            let l = match r {
                Shogi => ((b'9' - c as u8) as char).to_string(),
                _ if r.is_go() => r.square_name(c)[..1].to_string(),
                _ => ((b'a' + c as u8) as char).to_string(),
            };
            o += &format!(" {l} ");
        }
        o.truncate(o.trim_end().len());
        o.push('\n');
    }
    if matches!(r, Shogi | Crazyhouse) {
        for (i, name) in [r.game().sides.0, r.game().sides.1].into_iter().enumerate() {
            let v: Vec<String> = (1..9)
                .filter(|&t| s.hands[i][t] > 0)
                .map(|t| {
                    let n = s.hands[i][t];
                    let l = letters(r).as_bytes()[t] as char;
                    if n > 1 { format!("{l}{n}") } else { l.to_string() }
                })
                .collect();
            o += &format!("    {name} in hand: {}\n", if v.is_empty() { "-".into() } else { v.join(" ") });
        }
    }
    if r == Morris && (s.hands[0][0] > 0 || s.hands[1][0] > 0) {
        o += &format!("    men to place: {} and {}\n", s.hands[0][0], s.hands[1][0]);
    }
    if r == ThreeCheck {
        o += &format!("    checks given: White {}, Black {}\n", s.checks[0], s.checks[1]);
    }
    o
}

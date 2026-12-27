// The rules against the counts of positions other programs publish, and
// against themselves: what is written has to read back the same.

use bc_db::records::{read, write, Format};
use bc_db::rules::{Rules, State, ALL_RULES};
use bc_db::{position, records::Record};
use Rules::*;

fn perft(s: &State, n: u32) -> u64 {
    let m = s.moves();
    if n == 1 {
        return m.len() as u64;
    }
    m.iter().map(|m| perft(&s.play(m), n - 1)).sum()
}

#[test]
fn known_counts() {
    let start: [(Rules, &[u64]); 14] = [
        (Chess, &[20, 400, 8902, 197281]),
        (Crazyhouse, &[20, 400, 8902, 197281]),
        (Atomic, &[20, 400, 8902, 197326]),
        (Antichess, &[20, 400, 8067, 153299]),
        (Horde, &[8, 128, 1274, 23310]),
        (RacingKings, &[21, 421, 11264]),
        (Capablanca, &[28, 784, 25228]),
        (Makruk, &[23, 529, 12012]),
        (Xiangqi, &[44, 1920, 79666]),
        (Janggi, &[32, 1024, 0]),
        (Shogi, &[30, 900, 25470]),
        (Checkers, &[7, 49, 302, 1469, 7361, 36768]),
        (InternationalDraughts, &[9, 81, 658, 4265, 27117]),
        (Go9, &[82]),
    ];
    for (r, counts) in start {
        for (i, &n) in counts.iter().enumerate().filter(|x| *x.1 > 0) {
            assert_eq!(perft(&r.initial(), i as u32 + 1), n, "{} depth {}", r.id(), i + 1);
        }
    }
    let kiwipete = "r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R w KQkq - 0 1";
    let ends = "8/2p5/3p4/KP5r/1R3p1k/8/4P1P1/8 w - - 0 1";
    let promo = "r3k2r/Pppp1ppp/1b3nbN/nP6/BBP1P3/q4N2/Pp1P2PP/R2Q1RK1 w kq - 0 1";
    for (fen, n, count) in [(kiwipete, 3, 97862), (ends, 4, 43238), (promo, 3, 9467)] {
        assert_eq!(perft(&position::read(Chess, fen).unwrap(), n), count, "{fen}");
    }
}

struct Rand(u64);

impl Rand {
    fn below(&mut self, n: usize) -> usize {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        (self.0 % n as u64) as usize
    }
}

#[test]
fn games_read_back() {
    let mut r = Rand(0x1234_5678_9abc);
    for rules in ALL_RULES {
        for g in 0..12 {
            let mut s = rules.initial();
            // Every third game starts from a position on the way.
            let mut rec = Record { rules: rules as u8, first: "A".into(), second: "B".into(), ..Default::default() };
            let skip = if g % 3 == 0 && !rules.is_go() { r.below(12) } else { 0 };
            for i in 0..120 {
                let l = s.moves();
                if l.is_empty() {
                    break;
                }
                let m = l[r.below(l.len())].clone();
                let t = s.text(&m);
                let back = s.parse(&t).unwrap_or_else(|| panic!("{} {t}", rules.id()));
                assert_eq!(back.id(), m.id(), "{} {t} at {}", rules.id(), position::fen(&s));
                assert_eq!(position::read(rules, &position::fen(&s)).unwrap().key(), s.key(), "{}", position::fen(&s));
                if i == skip && skip > 0 {
                    rec.start = Some(position::fen(&s));
                }
                if i >= skip {
                    rec.moves.push(t);
                }
                s = s.play(&m);
            }
            if rec.moves.is_empty() {
                continue;
            }
            rec.result = (g % 4) as u8;
            let format = if rules == Shogi { Format::Kif } else if rules.is_go() { Format::Sgf } else { Format::Pgn };
            let text = write(&rec).unwrap();
            let b = read(&text, format, None, false, &mut |_, _, _| {}).unwrap_or_else(|x| panic!("{x}\n{text}"));
            assert_eq!((b.rules, &b.moves, b.result), (rec.rules, &rec.moves, rec.result), "{text}");
            assert_eq!(b.first_state().unwrap().key(), rec.first_state().unwrap().key(), "{text}");
        }
    }
}

#[test]
fn shogi_in_every_notation() {
    let moves = ["7g7f", "3c3d", "8h2b+", "3a2b", "B*4e"];
    let kif = "手合割：平手\n先手：甲\n後手：乙\n手数----指手---------消費時間--\n   1 ７六歩(77)\n   2 ３四歩(33)\n   3 ２二角成(88)\n   4 同　銀(31)\n   5 ４五角打\n   6 投了\n";
    let csa = "V2.2\nN+a\nN-b\nPI\n+\n+7776FU\n-3334FU\n+8822UM\n-3122GI\n+0045KA\n%TORYO\n";
    let ki2 = "先手：a\n▲７六歩 △３四歩 ▲２二角成 △同 銀 ▲４五角打\nまで5手で先手の勝ち\n";
    let usi = "position startpos moves 7g7f 3c3d 8h2b+ 3a2b B*4e resign";
    for (t, f) in [(kif, Format::Kif), (csa, Format::Csa), (ki2, Format::Kif), (usi, Format::Usi)] {
        let r = read(t, f, None, false, &mut |_, _, _| {}).unwrap();
        assert_eq!((r.moves.iter().map(String::as_str).collect::<Vec<_>>(), r.result), (moves.to_vec(), 1), "{t}");
    }
}

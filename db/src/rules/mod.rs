// The rules of the 18 games (36 rule sets): the positions, their legal
// moves and the way moves are written. They play exactly as BoardCraft
// does; a square is row * width + column, row 0 at the top (the second
// player's side), pieces of the first player are positive.

pub mod chess;
pub mod draughts;
pub mod go;
pub mod janggi;
pub mod lines;
pub mod small;
pub mod shatranj;
pub mod shogi;
pub mod xiangqi;

use std::ops::{Deref, DerefMut};

/// A game as BoardCraft lists them.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Game {
    pub id: &'static str,
    pub name: &'static str,
    /// Its rule sets, the usual one first.
    pub rules: &'static [Rules],
    /// The two players, the one who moves first first.
    pub sides: (&'static str, &'static str),
    /// Extension of its record files.
    pub ext: &'static str,
}

use Rules::*;

#[derive(Clone, Copy, PartialEq, Eq, Debug, Hash)]
#[repr(u8)]
pub enum Rules {
    Chess = 0,
    Chess960,
    Capablanca,
    Crazyhouse,
    ThreeCheck,
    KingOfTheHill,
    Atomic,
    Antichess,
    Horde,
    RacingKings,
    Shatranj,
    Makruk,
    Chaturanga,
    Go9,
    Go13,
    Go19,
    Shogi,
    Xiangqi,
    Janggi,
    TurkishDraughts,
    Checkers,
    InternationalDraughts,
    Mangala,
    Kalah,
    Oware,
    Morris,
    Hnefatafl,
    Tablut,
    Brandubh,
    Alquerque,
    Fanorona,
    FoxGeese,
    FoxGeese17,
    Konane,
    Gomoku,
    GomokuStd,
}

pub const ALL_RULES: [Rules; 36] = [
    Chess, Chess960, Capablanca, Crazyhouse, ThreeCheck, KingOfTheHill, Atomic, Antichess, Horde,
    RacingKings, Shatranj, Makruk, Chaturanga, Go9, Go13, Go19, Shogi, Xiangqi, Janggi,
    TurkishDraughts, Checkers, InternationalDraughts, Mangala, Kalah, Oware, Morris, Hnefatafl,
    Tablut, Brandubh, Alquerque, Fanorona, FoxGeese, FoxGeese17, Konane, Gomoku, GomokuStd,
];

const fn game(
    id: &'static str,
    name: &'static str,
    rules: &'static [Rules],
    sides: (&'static str, &'static str),
    ext: &'static str,
) -> Game {
    Game { id, name, rules, sides, ext }
}

const WB: (&str, &str) = ("White", "Black");

pub const GAMES: [Game; 18] = [
    game("chess", "Chess", &[Chess], WB, "pgn"),
    game(
        "chessvariants",
        "Chess variants",
        &[
            Chess960, Capablanca, Crazyhouse, ThreeCheck, KingOfTheHill, Atomic, Antichess, Horde,
            RacingKings,
        ],
        WB,
        "pgn",
    ),
    game("shatranj", "Shatranj", &[Shatranj, Makruk, Chaturanga], WB, "pgn"),
    game("go", "Go", &[Go19, Go13, Go9], ("Black", "White"), "sgf"),
    game("shogi", "Shogi", &[Shogi], ("Sente", "Gote"), "kif"),
    game("xiangqi", "Xiangqi", &[Xiangqi], ("Red", "Black"), "pgn"),
    game("janggi", "Janggi", &[Janggi], ("Cho", "Han"), "pgn"),
    game("tr-draughts", "Turkish draughts", &[TurkishDraughts], WB, "pdn"),
    game("checkers", "Checkers", &[Checkers], ("Black", "White"), "pdn"),
    game("intl-draughts", "International draughts", &[InternationalDraughts], WB, "pdn"),
    game("mangala", "Mangala", &[Mangala, Kalah, Oware], ("First", "Second"), "pgn"),
    game("morris", "Nine men's morris", &[Morris], WB, "pgn"),
    game("hnefatafl", "Hnefatafl", &[Hnefatafl, Tablut, Brandubh], ("Attackers", "Defenders"), "pgn"),
    game("alquerque", "Alquerque", &[Alquerque], WB, "pgn"),
    game("fanorona", "Fanorona", &[Fanorona], WB, "pgn"),
    game("foxgeese", "Fox and geese", &[FoxGeese, FoxGeese17], ("Geese", "Fox"), "pgn"),
    game("konane", "Konane", &[Konane], ("Black", "White"), "pgn"),
    game("gomoku", "Gomoku", &[Gomoku, GomokuStd], ("Black", "White"), "pgn"),
];

impl Game {
    pub fn by_id(id: &str) -> Option<&'static Game> {
        let k = id.to_lowercase();
        GAMES.iter().find(|g| g.id == k || g.name.to_lowercase() == k)
    }
}

impl Rules {
    pub fn id(self) -> &'static str {
        match self {
            Chess => "chess",
            Chess960 => "chess960",
            Capablanca => "capablanca",
            Crazyhouse => "crazyhouse",
            ThreeCheck => "3check",
            KingOfTheHill => "kingofthehill",
            Atomic => "atomic",
            Antichess => "antichess",
            Horde => "horde",
            RacingKings => "racingkings",
            Shatranj => "shatranj",
            Makruk => "makruk",
            Chaturanga => "chaturanga",
            Go9 => "go9",
            Go13 => "go13",
            Go19 => "go19",
            Shogi => "shogi",
            Xiangqi => "xiangqi",
            Janggi => "janggi",
            TurkishDraughts => "tr-draughts",
            Checkers => "checkers",
            InternationalDraughts => "intl-draughts",
            Mangala => "mangala",
            Kalah => "kalah",
            Oware => "oware",
            Morris => "morris",
            Hnefatafl => "hnefatafl",
            Tablut => "tablut",
            Brandubh => "brandubh",
            Alquerque => "alquerque",
            Fanorona => "fanorona",
            FoxGeese => "foxgeese",
            FoxGeese17 => "foxgeese17",
            Konane => "konane",
            Gomoku => "gomoku",
            GomokuStd => "gomokustd",
        }
    }

    pub fn from_id(id: &str) -> Option<Rules> {
        let k = id.to_lowercase();
        ALL_RULES.into_iter().find(|r| r.id() == k)
    }

    pub fn from_index(i: u8) -> Option<Rules> {
        ALL_RULES.get(i as usize).copied()
    }

    pub fn game(self) -> &'static Game {
        GAMES.iter().find(|g| g.rules.contains(&self)).unwrap()
    }

    /// Name in the Variant tag of a PGN.
    pub fn pgn_name(self) -> String {
        match self {
            Chess => "Standard".into(),
            ThreeCheck => "Three-check".into(),
            KingOfTheHill => "King of the Hill".into(),
            RacingKings => "Racing Kings".into(),
            _ => {
                let s = self.id();
                s[..1].to_uppercase() + &s[1..]
            }
        }
    }

    pub fn is_chess(self) -> bool {
        (self as u8) <= RacingKings as u8
    }

    pub fn is_go(self) -> bool {
        matches!(self, Go9 | Go13 | Go19)
    }

    pub fn is_draughts(self) -> bool {
        matches!(self, TurkishDraughts | Checkers | InternationalDraughts)
    }

    pub fn is_mancala(self) -> bool {
        matches!(self, Mangala | Kalah | Oware)
    }

    pub fn width(self) -> usize {
        match self {
            Capablanca | InternationalDraughts => 10,
            Go9 | Shogi | Xiangqi | Janggi | Tablut | Fanorona => 9,
            Go13 => 13,
            Go19 => 19,
            Mangala | Kalah | Oware | Morris | Brandubh | FoxGeese | FoxGeese17 => 7,
            Hnefatafl => 11,
            Alquerque => 5,
            Gomoku | GomokuStd => 15,
            _ => 8,
        }
    }

    pub fn height(self) -> usize {
        match self {
            Capablanca => 8,
            Xiangqi | Janggi => 10,
            Mangala | Kalah | Oware => 2,
            Fanorona => 5,
            _ => self.width(),
        }
    }

    /// The usual start.
    pub fn initial(self) -> State {
        match self {
            r if r.is_chess() => chess::initial(r),
            Shatranj | Makruk | Chaturanga => shatranj::initial(self),
            Shogi => shogi::initial(),
            Xiangqi => xiangqi::initial(),
            Janggi => janggi::initial(),
            TurkishDraughts | Checkers | InternationalDraughts => draughts::initial(self),
            Morris | Alquerque | Fanorona | FoxGeese | FoxGeese17 => lines::initial(self),
            Konane | Mangala | Kalah | Oware | Hnefatafl | Tablut | Brandubh => small::initial(self),
            _ => State::empty(self),
        }
    }

    /// Name of a square ("e4", "7f", "32", "Q16").
    pub fn square_name(self, sq: usize) -> String {
        let (w, h) = (self.width(), self.height());
        let (r, c) = (sq / w, sq % w);
        let file = (b'a' + c as u8) as char;
        match self {
            Go9 | Go13 | Go19 => {
                format!("{}{}", b"ABCDEFGHJKLMNOPQRST"[c] as char, h - r)
            }
            Shogi => format!("{}{}", 9 - c, (b'a' + r as u8) as char),
            Xiangqi => format!("{file}{}", 9 - r),
            Checkers => format!("{}", 32 - (r * 4 + c / 2)),
            InternationalDraughts => format!("{}", r * 5 + c / 2 + 1),
            Mangala | Kalah | Oware => match sq {
                6 => "S1".into(),
                13 => "S2".into(),
                _ => format!("{}", if sq < 6 { sq + 1 } else { sq - 6 }),
            },
            _ => format!("{file}{}", h - r),
        }
    }

    /// The square called `name` (letters in either case).
    pub fn square(self, name: &str) -> Option<usize> {
        let (w, h) = (self.width(), self.height());
        let b = name.as_bytes();
        match self {
            Checkers | InternationalDraughts => {
                let n: usize = name.parse().ok()?;
                let per = w / 2;
                if n < 1 || n > per * h {
                    return None;
                }
                let k = if self == Checkers { 32 - n } else { n - 1 };
                let r = k / per;
                Some(r * w + (k % per) * 2 + usize::from(r % 2 == 0))
            }
            Shogi => {
                if b.len() != 2 || !(b'1'..=b'9').contains(&b[0]) {
                    return None;
                }
                let r = b[1].to_ascii_lowercase().wrapping_sub(b'a') as usize;
                (r < 9).then(|| r * 9 + 9 - (b[0] - b'0') as usize)
            }
            _ => {
                let l = b.first()?.to_ascii_lowercase();
                if !l.is_ascii_lowercase() {
                    return None;
                }
                let mut c = (l - b'a') as usize;
                if self.is_go() {
                    if l == b'i' {
                        return None;
                    }
                    if l > b'i' {
                        c -= 1;
                    }
                }
                let rest = &b[1..];
                if rest.is_empty() || !rest.iter().all(u8::is_ascii_digit) {
                    return None;
                }
                let n: usize = name[1..].parse().ok()?;
                let n = if self == Xiangqi { n + 1 } else { n };
                (c < w && n >= 1 && n <= h).then(|| (h - n) * w + c)
            }
        }
    }
}

/// A board of up to 361 places.
#[derive(Clone)]
pub struct Board {
    len: u16,
    cells: [i8; 362],
}

impl Board {
    pub fn new(len: usize) -> Board {
        Board { len: len as u16, cells: [0; 362] }
    }
}

impl Deref for Board {
    type Target = [i8];
    #[inline]
    fn deref(&self) -> &[i8] {
        &self.cells[..self.len as usize]
    }
}

impl DerefMut for Board {
    #[inline]
    fn deref_mut(&mut self) -> &mut [i8] {
        &mut self.cells[..self.len as usize]
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct Move {
    /// -1 for a drop, a stone or a pass.
    pub from: i16,
    /// -1 for a pass.
    pub to: i16,
    /// The landing squares of a move of several steps, ending with `to`.
    pub path: Vec<i16>,
    pub captured: Vec<i16>,
    /// Piece type dropped from the hand.
    pub drop: u8,
    /// The piece a chess pawn becomes.
    pub promo: u8,
    /// Shogi: the piece promotes.
    pub promote: bool,
    pub capture: bool,
}

impl Move {
    pub fn new(from: usize, to: usize) -> Move {
        Move {
            from: from as i16,
            to: to as i16,
            path: vec![],
            captured: vec![],
            drop: 0,
            promo: 0,
            promote: false,
            capture: false,
        }
    }

    pub fn take(from: usize, to: usize, capture: bool) -> Move {
        Move { capture, ..Move::new(from, to) }
    }

    pub fn stone(to: usize) -> Move {
        Move { from: -1, ..Move::new(0, to) }
    }

    pub fn pass() -> Move {
        Move { from: -1, to: -1, ..Move::new(0, 0) }
    }

    pub fn is_pass(&self) -> bool {
        self.from < 0 && self.to < 0 && self.drop == 0
    }

    /// The text form BoardCraft keeps moves in.
    pub fn id(&self) -> String {
        if self.is_pass() {
            return "pass".into();
        }
        if self.drop != 0 {
            return format!("d{}@{}", self.drop, self.to);
        }
        let mut s = format!("{}", self.from);
        if self.path.is_empty() {
            s += &format!("-{}", self.to);
        }
        for p in &self.path {
            s += &format!("-{p}");
        }
        if !self.captured.is_empty() {
            let mut c = self.captured.clone();
            c.sort_unstable();
            let c: Vec<String> = c.iter().map(i16::to_string).collect();
            s += &format!("x{}", c.join("."));
        }
        if self.promote {
            s.push('+');
        }
        if self.promo != 0 {
            s += &format!("={}", self.promo);
        }
        s
    }
}

/// A position of any of the games; the fields a game does not use stay at
/// their defaults.
#[derive(Clone)]
pub struct State {
    pub rules: Rules,
    pub board: Board,
    /// 0: the first player moves, 1: the second.
    pub side: u8,
    pub ply: u32,
    /// Pieces in hand by type (shogi, crazyhouse); morris: [side][0] men
    /// still to be placed.
    pub hands: [[u8; 9]; 2],
    /// Files of the castling rooks (White's king side, queen side,
    /// Black's), -1 when the right is gone.
    pub castle: [i8; 4],
    pub ep: i16,
    pub checks: [u8; 2],
    /// Crazyhouse: the promoted pieces.
    pub promoted: u64,
    /// Plies since something was taken (or as the game counts them).
    pub quiet: u32,
    pub passes: u8,
    /// Janggi: the generals faced each other before this move; tafl: the
    /// king was taken; gomoku: somebody made five.
    pub flag: bool,
}

const fn mix(n: u64) -> u64 {
    let mut z = n.wrapping_mul(0x9E37_79B9_7F4A_7C15).wrapping_add(0xB0A2_DC51_7E3D_0F27);
    z = (z ^ (z >> 30)).wrapping_mul(0xBF58_476D_1CE4_E5B9);
    z = (z ^ (z >> 27)).wrapping_mul(0x94D0_49BB_1331_11EB);
    z ^ (z >> 31)
}

impl State {
    pub fn empty(rules: Rules) -> State {
        State {
            rules,
            board: Board::new(rules.width() * rules.height()),
            side: 0,
            ply: 0,
            hands: [[0; 9]; 2],
            castle: [-1; 4],
            ep: -1,
            checks: [0; 2],
            promoted: 0,
            quiet: 0,
            passes: 0,
            flag: false,
        }
    }

    #[inline]
    pub fn sign(&self) -> i8 {
        if self.side == 0 { 1 } else { -1 }
    }

    /// The position with the other side to move, one ply later.
    pub(crate) fn next(&self) -> State {
        let mut s = self.clone();
        s.side ^= 1;
        s.ply += 1;
        s
    }

    /// 48-bit identity of the position: equal however it was reached. It is
    /// stored in the databases, so it must never change.
    pub fn key(&self) -> u64 {
        let mut h = mix(0x7000_0000 + self.rules as u64);
        for (sq, &p) in self.board.iter().enumerate() {
            if p != 0 {
                h ^= mix((sq as u64) << 8 | p as u8 as u64);
            }
        }
        if self.side == 1 {
            h ^= mix(0x7100_0000);
        }
        let extra = |i: u64, v: u64| if v == 0 { 0 } else { mix(0x7200_0000 + (i << 8) + v) };
        for s in 0..2 {
            for t in 0..9 {
                h ^= extra((s * 9 + t) as u64, self.hands[s][t] as u64);
            }
        }
        if self.rules.is_chess() {
            for i in 0..4 {
                h ^= extra(20 + i as u64, (self.castle[i] + 1) as u64);
            }
            if self.ep_counts() {
                h ^= extra(24, (self.ep + 1) as u64);
            }
            h ^= extra(25, self.checks[0] as u64) ^ extra(26, self.checks[1] as u64);
            if self.promoted != 0 {
                h ^= mix(self.promoted ^ 0x7300_0000_0000_0000);
            }
        }
        h >> 16
    }

    /// A pawn stands where it could take en passant: only then is the
    /// square part of the position.
    fn ep_counts(&self) -> bool {
        if self.ep < 0 {
            return false;
        }
        let w = self.rules.width();
        let (r, c) = (self.ep as usize / w, (self.ep as usize % w) as i32);
        let r = r as i32 + if self.side == 0 { 1 } else { -1 };
        [c - 1, c + 1]
            .into_iter()
            .any(|c| at(w, self.rules.height(), r, c).is_some_and(|x| self.board[x] == self.sign()))
    }

    /// Legal moves as BoardCraft plays: none once a rule ended the game.
    pub fn legal(&self) -> Vec<Move> {
        if self.over() { vec![] } else { self.moves() }
    }

    /// A rule that not every program applies ended the game (counting, the
    /// points of janggi, two passes, a bare king).
    pub fn over(&self) -> bool {
        match self.rules {
            Shatranj | Makruk | Chaturanga => shatranj::over(self),
            Janggi => janggi::over(self),
            Oware => small::oware_over(self),
            Go9 | Go13 | Go19 => self.passes >= 2,
            _ => false,
        }
    }

    /// The moves the pieces have, that kind of end aside: records of other
    /// programs may go on.
    pub fn moves(&self) -> Vec<Move> {
        match self.rules {
            r if r.is_chess() => chess::moves(self),
            Shatranj | Makruk | Chaturanga => shatranj::moves(self),
            Shogi => shogi::moves(self),
            Xiangqi => xiangqi::moves(self),
            Janggi => janggi::moves(self),
            Go9 | Go13 | Go19 => go::moves(self),
            TurkishDraughts | Checkers | InternationalDraughts => draughts::moves(self),
            Morris | Alquerque | Fanorona | FoxGeese | FoxGeese17 => lines::moves(self),
            _ => small::moves(self),
        }
    }

    pub fn play(&self, m: &Move) -> State {
        match self.rules {
            r if r.is_chess() => chess::play(self, m),
            Shatranj | Makruk | Chaturanga => shatranj::play(self, m),
            Shogi => shogi::play(self, m),
            Xiangqi => xiangqi::play(self, m),
            Janggi => janggi::play(self, m),
            Go9 | Go13 | Go19 => go::play(self, m),
            TurkishDraughts | Checkers | InternationalDraughts => draughts::play(self, m),
            Morris | Alquerque | Fanorona | FoxGeese | FoxGeese17 => lines::play(self, m),
            _ => small::play(self, m),
        }
    }

    /// The move as the databases keep it and as records write it: SAN for
    /// the chess family, ICCS for xiangqi, USI for shogi, else the game's
    /// own notation.
    pub fn text(&self, m: &Move) -> String {
        match self.rules {
            r if r.is_chess() => chess::san(self, m),
            Shatranj | Makruk | Chaturanga => shatranj::san(self, m),
            Shogi => shogi::usi(m),
            Xiangqi => format!(
                "{}-{}",
                self.rules.square_name(m.from as usize),
                self.rules.square_name(m.to as usize)
            )
            .to_uppercase(),
            Janggi => janggi::text(self, m),
            Go9 | Go13 | Go19 if m.is_pass() => "pass".into(),
            Go9 | Go13 | Go19 | Gomoku | GomokuStd => self.rules.square_name(m.to as usize),
            TurkishDraughts | Checkers | InternationalDraughts => draughts::text(self.rules, m),
            Mangala | Kalah | Oware => small::mancala_text(self, m),
            Konane if m.from < 0 => format!("x{}", self.rules.square_name(m.to as usize)),
            _ => lines::text(self.rules, m),
        }
    }

    /// The legal move `token` stands for, in any spelling the game's
    /// records use.
    pub fn parse(&self, token: &str) -> Option<Move> {
        match self.rules {
            r if r.is_chess() => chess::parse(self, token),
            Shatranj | Makruk | Chaturanga => shatranj::parse(self, token),
            Shogi => shogi::parse(self, token),
            Xiangqi => xiangqi::parse(self, token),
            Janggi => janggi::parse(self, token),
            Go9 | Go13 | Go19 => go::parse(self, token),
            TurkishDraughts | Checkers | InternationalDraughts => draughts::parse(self, token),
            Gomoku | GomokuStd => {
                let sq = self.rules.square(token)?;
                (self.board[sq] == 0 && !self.flag).then(|| Move::stone(sq))
            }
            Mangala | Kalah | Oware => small::mancala_parse(self, token),
            _ => lines::parse(self, token),
        }
    }

    pub fn in_check(&self) -> bool {
        match self.rules {
            r if r.is_chess() => chess::in_check(self),
            Shatranj | Makruk | Chaturanga => shatranj::attacked(&self.board, self.side),
            Shogi => shogi::king_attacked(&self.board, self.side),
            Xiangqi => xiangqi::exposed(&self.board, self.side),
            Janggi => janggi::exposed(&self.board, self.side),
            _ => false,
        }
    }
}

pub(crate) const ORTH: [(i32, i32); 4] = [(-1, 0), (1, 0), (0, -1), (0, 1)];
pub(crate) const DIAG: [(i32, i32); 4] = [(-1, -1), (-1, 1), (1, -1), (1, 1)];
pub(crate) const KING: [(i32, i32); 8] =
    [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)];
pub(crate) const KNIGHT: [(i32, i32); 8] =
    [(-2, -1), (-2, 1), (2, -1), (2, 1), (-1, -2), (1, -2), (-1, 2), (1, 2)];

/// The square (r, c) of a w x h board, if there is one.
#[inline]
pub(crate) fn at(w: usize, h: usize, r: i32, c: i32) -> Option<usize> {
    (r >= 0 && c >= 0 && (r as usize) < h && (c as usize) < w).then(|| r as usize * w + c as usize)
}

/// Algebraic disambiguation: what to write of `from` when the pieces on
/// `twins` could go there too.
pub(crate) fn origin(rules: Rules, from: usize, twins: &[usize]) -> String {
    if twins.is_empty() {
        return String::new();
    }
    let w = rules.width();
    let name = rules.square_name(from);
    if twins.iter().all(|x| x % w != from % w) {
        name[..1].into()
    } else if twins.iter().all(|x| x / w != from / w) {
        name[1..].into()
    } else {
        name
    }
}

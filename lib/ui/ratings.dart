// How strong the engines are: the public chess list and BoardCraft's own
// measurements. The comparison page and each engine's page read them.

import 'dart:math' as math;

/// A rating: the engine id, what is rated and the number.
class Rating {
  const Rating(
    this.id,
    this.label,
    this.elo, {
    this.game = 'chess',
    this.note = '',
  });

  final String id;
  final String label;
  final int elo;
  final String game;
  final String note;
}

/// CCRL Blitz (2'+1"), best versions, 5 December 2026. Multi-core
/// versions where the list has them; Lc0 there runs on a graphics card.
const List<Rating> chessRatings = [
  Rating('stockfish', 'Stockfish', 3804),
  Rating('obsidian', 'Obsidian', 3775),
  Rating('berserk', 'Berserk', 3760),
  Rating('caissa', 'Caissa', 3749),
  Rating('stormphrax', 'Stormphrax', 3746),
  Rating('rubichess', 'RubiChess', 3728),
  Rating('ethereal', 'Ethereal', 3723),
  Rating('lc0', 'Leela Chess Zero', 3697, note: 'gpu'),
  Rating('koivisto', 'Koivisto', 3682),
];

/// The first measured version of every BoardCraft engine.
const int ownStart = 1500;

/// BoardCraft's own engines on their own scale ([ownStart] = the first
/// measured version), from matches against the version before
/// (tool/match.py). Without a label it is the game itself.
const List<Rating> ownRatings = [
  Rating('bc-mancala', 'Oware', 2381, game: 'mangala'),
  Rating('bc-shatranj', '', 2024, game: 'shatranj'),
  Rating('bc-shatranj', 'Makruk', 1962, game: 'shatranj'),
  Rating('bc-shatranj', 'Chaturanga', 1958, game: 'shatranj'),
  Rating('bc-draughts', '', 1795, game: 'tr-draughts'),
  Rating('bc-classics', '', 1775, game: 'gomoku'),
  Rating('bc-draughts', '', 1773, game: 'intl-draughts'),
  Rating('bc-draughts', '', 1744, game: 'checkers'),
  Rating('bc-classics', '', 1731, game: 'fanorona'),
  Rating('bc-classics', '', 1715, game: 'morris'),
  Rating('bc-classics', '', 1668, game: 'konane'),
  Rating('bc-mancala', 'Kalah', 1625, game: 'mangala'),
  Rating('bc-classics', '', 1608, game: 'foxgeese'),
  Rating('bc-classics', 'Tablut', 1593, game: 'hnefatafl'),
  Rating('bc-classics', '', 1584, game: 'hnefatafl'),
  Rating('bc-classics', '', 1582, game: 'alquerque'),
  Rating('bc-mancala', '', 1581, game: 'mangala'),
];

/// The score [d] Elo predicts for the stronger side (0..1).
double expectedScore(int d) => 1 / (1 + math.pow(10, -d / 400));

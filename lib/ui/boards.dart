// The boards themselves: every game drawn as its own board, in its own
// material, with a few moves of real play. They name the games in the
// app: small ones on the shelf, a large living one on an engine's page.
//
// Nothing here is a picture file: boards and pieces are drawn, so they are
// sharp at every size. Positions are given in board coordinates (column,
// row from the top left; points for boards played on lines, squares for
// the others).

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// How the board is ruled.
enum _Rule { squares, lines, pits, morris, cross, star }

/// What a board is made of.
class BoardMaterial {
  const BoardMaterial({
    required this.base,
    required this.ink,
    this.second,
    required this.first,
    required this.firstEdge,
    required this.other,
    required this.otherEdge,
  });

  /// The board and its lines; [second] is the other colour of a chequered
  /// board.
  final Color base, ink;
  final Color? second;

  /// The two sides' pieces and their edges.
  final Color first, firstEdge, other, otherEdge;
}

class _Man {
  const _Man(this.kind, this.x, this.y, this.side, {this.hidden = false});

  /// Chess: K Q R B N P. Shatranj: k f e r n p (plain Arab pieces). Shogi,
  /// xiangqi and janggi: the character. 'o': a stone or a man; 'h': the
  /// hnefatafl king; 'x': the fox.
  final String kind;
  final double x, y;
  final int side;
  final bool hidden;
}

/// One move of the little game: men that go somewhere, men taken off, men
/// put on.
class _Step {
  const _Step({this.go = const {}, this.off = const [], this.on = const []});

  final Map<int, (double, double)> go;
  final List<int> off, on;
}

class _Scene {
  const _Scene({
    required this.rule,
    required this.cols,
    required this.rows,
    required this.material,
    required this.men,
    this.steps = const [],
    this.look,
    this.marks = const [],
  });

  final _Rule rule;
  final int cols, rows;
  final BoardMaterial material;
  final List<_Man> men;
  final List<_Step> steps;

  /// The game whose board this is, for positions made by [PositionBoard].
  final String? look;

  /// Places of the last move, marked under the men.
  final List<(double, double)> marks;

  bool looksLike(String game) => look == game || identical(this, _scenes[game]);

  /// Width / height of the drawn board.
  double get aspect => switch (rule) {
    _Rule.squares => cols / rows,
    _Rule.pits => 2.1,
    _Rule.lines || _Rule.star => (cols - 1 + 1.3) / (rows - 1 + 1.3),
    _ => 1,
  };
}

const _ivory = Color(0xFFF3EAD3);

const _chessWood = BoardMaterial(
  base: Color(0xFFF0E7D0),
  second: Color(0xFF437F87),
  ink: Color(0xFF1B3F46),
  first: Color(0xFFFDF4DD),
  firstEdge: Color(0xFF4A3420),
  other: Color(0xFF33241F),
  otherEdge: Color(0xFFE9D3AE),
);

final Map<String, _Scene> _scenes = {
  // Morphy's Opera Game, the last moves: Qb8+ Nxb8, Rd8 mate.
  'chess': const _Scene(
    rule: _Rule.squares,
    cols: 8,
    rows: 8,
    material: _chessWood,
    men: [
      _Man('Q', 1, 5, 0),
      _Man('N', 3, 1, 1),
      _Man('R', 3, 7, 0),
      _Man('K', 2, 7, 0),
      _Man('B', 6, 3, 0),
      _Man('P', 0, 6, 0),
      _Man('P', 1, 6, 0),
      _Man('P', 2, 6, 0),
      _Man('P', 4, 4, 0),
      _Man('P', 5, 6, 0),
      _Man('P', 6, 6, 0),
      _Man('P', 7, 6, 0),
      _Man('K', 4, 0, 1),
      _Man('Q', 4, 2, 1),
      _Man('B', 5, 0, 1),
      _Man('R', 7, 0, 1),
      _Man('P', 0, 1, 1),
      _Man('P', 4, 3, 1),
      _Man('P', 5, 1, 1),
      _Man('P', 6, 1, 1),
      _Man('P', 7, 1, 1),
    ],
    steps: [
      _Step(go: {0: (1, 0)}),
      _Step(go: {1: (1, 0)}, off: [0]),
      _Step(go: {2: (3, 0)}),
    ],
  ),
  // King of the hill: the king walks to the middle.
  'chessvariants': const _Scene(
    rule: _Rule.squares,
    cols: 8,
    rows: 8,
    material: BoardMaterial(
      base: Color(0xFFDCE4EC),
      second: Color(0xFF54779B),
      ink: Color(0xFFE2B14F),
      first: Color(0xFFFBFAF5),
      firstEdge: Color(0xFF2B3A4A),
      other: Color(0xFF1F2B38),
      otherEdge: Color(0xFFD5DFEA),
    ),
    men: [
      _Man('K', 4, 6, 0),
      _Man('N', 6, 5, 0),
      _Man('N', 1, 0, 1),
      _Man('P', 0, 6, 0),
      _Man('P', 1, 5, 0),
      _Man('R', 0, 7, 0),
      _Man('B', 2, 6, 0),
      _Man('P', 6, 6, 0),
      _Man('P', 7, 6, 0),
      _Man('K', 6, 0, 1),
      _Man('R', 3, 0, 1),
      _Man('B', 6, 1, 1),
      _Man('P', 0, 1, 1),
      _Man('P', 1, 2, 1),
      _Man('P', 5, 1, 1),
      _Man('P', 7, 1, 1),
    ],
    steps: [
      _Step(go: {0: (4, 5)}),
      _Step(go: {2: (2, 2)}),
      _Step(go: {0: (4, 4)}),
    ],
  ),
  // The gold in front of the king, held by a pawn: the first mate every
  // shogi player learns.
  'shogi': const _Scene(
    rule: _Rule.squares,
    cols: 9,
    rows: 9,
    material: BoardMaterial(
      base: Color(0xFFE6BD72),
      ink: Color(0xFF6B4516),
      first: Color(0xFFF8E3B4),
      firstEdge: Color(0xFF7A5120),
      other: Color(0xFFF8E3B4),
      otherEdge: Color(0xFF7A5120),
    ),
    men: [
      _Man('歩', 4, 3, 0),
      _Man('金', 4, 1, 0, hidden: true),
      _Man('玉', 4, 0, 1),
      _Man('銀', 3, 0, 1),
      _Man('桂', 7, 0, 1),
      _Man('香', 8, 0, 1),
      _Man('歩', 0, 2, 1),
      _Man('歩', 6, 2, 1),
      _Man('歩', 8, 2, 1),
      _Man('飛', 1, 1, 1),
      _Man('玉', 7, 7, 0),
      _Man('金', 6, 7, 0),
      _Man('銀', 7, 6, 0),
      _Man('歩', 6, 6, 0),
      _Man('歩', 8, 6, 0),
      _Man('歩', 0, 6, 0),
      _Man('歩', 2, 5, 0),
      _Man('香', 8, 8, 0),
      _Man('桂', 1, 8, 0),
      _Man('角', 2, 7, 0),
    ],
    steps: [
      _Step(go: {0: (4, 2)}),
      _Step(go: {3: (3, 1)}),
      _Step(on: [1]),
    ],
  ),
  // The central cannon and the horses that answer it.
  'xiangqi': const _Scene(
    rule: _Rule.lines,
    cols: 9,
    rows: 10,
    material: BoardMaterial(
      base: Color(0xFFF1D9A6),
      ink: Color(0xFF8E3B22),
      first: Color(0xFFFFF4DC),
      firstEdge: Color(0xFFB8322A),
      other: Color(0xFFFFF4DC),
      otherEdge: Color(0xFF1F3A34),
    ),
    men: [
      _Man('炮', 7, 7, 0),
      _Man('馬', 7, 0, 1),
      _Man('馬', 7, 9, 0),
      _Man('車', 0, 9, 0),
      _Man('馬', 1, 9, 0),
      _Man('相', 2, 9, 0),
      _Man('仕', 3, 9, 0),
      _Man('帥', 4, 9, 0),
      _Man('仕', 5, 9, 0),
      _Man('相', 6, 9, 0),
      _Man('車', 8, 9, 0),
      _Man('炮', 1, 7, 0),
      _Man('兵', 0, 6, 0),
      _Man('兵', 2, 6, 0),
      _Man('兵', 4, 6, 0),
      _Man('兵', 6, 6, 0),
      _Man('兵', 8, 6, 0),
      _Man('車', 0, 0, 1),
      _Man('馬', 1, 0, 1),
      _Man('象', 2, 0, 1),
      _Man('士', 3, 0, 1),
      _Man('將', 4, 0, 1),
      _Man('士', 5, 0, 1),
      _Man('象', 6, 0, 1),
      _Man('車', 8, 0, 1),
      _Man('砲', 1, 2, 1),
      _Man('砲', 7, 2, 1),
      _Man('卒', 0, 3, 1),
      _Man('卒', 2, 3, 1),
      _Man('卒', 4, 3, 1),
      _Man('卒', 6, 3, 1),
      _Man('卒', 8, 3, 1),
    ],
    steps: [
      _Step(go: {0: (4, 7)}),
      _Step(go: {1: (6, 2)}),
      _Step(go: {2: (6, 7)}),
    ],
  ),
  'janggi': const _Scene(
    rule: _Rule.lines,
    cols: 9,
    rows: 10,
    material: BoardMaterial(
      base: Color(0xFFE3C893),
      ink: Color(0xFF5B4326),
      first: Color(0xFFFBF1DA),
      firstEdge: Color(0xFF1E5AA8),
      other: Color(0xFFFBF1DA),
      otherEdge: Color(0xFFB52B2B),
    ),
    men: [
      _Man('馬', 2, 9, 0),
      _Man('馬', 6, 0, 1),
      _Man('包', 1, 7, 0),
      _Man('楚', 4, 8, 0),
      _Man('漢', 4, 1, 1),
      _Man('車', 0, 9, 0),
      _Man('象', 1, 9, 0),
      _Man('士', 3, 9, 0),
      _Man('士', 5, 9, 0),
      _Man('象', 6, 9, 0),
      _Man('馬', 7, 9, 0),
      _Man('車', 8, 9, 0),
      _Man('包', 7, 7, 0),
      _Man('卒', 0, 6, 0),
      _Man('卒', 2, 6, 0),
      _Man('卒', 4, 6, 0),
      _Man('卒', 6, 6, 0),
      _Man('卒', 8, 6, 0),
      _Man('車', 0, 0, 1),
      _Man('象', 1, 0, 1),
      _Man('馬', 2, 0, 1),
      _Man('士', 3, 0, 1),
      _Man('士', 5, 0, 1),
      _Man('象', 7, 0, 1),
      _Man('車', 8, 0, 1),
      _Man('包', 1, 2, 1),
      _Man('包', 7, 2, 1),
      _Man('兵', 0, 3, 1),
      _Man('兵', 2, 3, 1),
      _Man('兵', 4, 3, 1),
      _Man('兵', 6, 3, 1),
      _Man('兵', 8, 3, 1),
    ],
    steps: [
      _Step(go: {0: (3, 7)}),
      _Step(go: {1: (5, 2)}),
      _Step(go: {2: (4, 7)}),
    ],
  ),
  // A stone in atari, and the capture.
  'go': const _Scene(
    rule: _Rule.star,
    cols: 9,
    rows: 9,
    material: BoardMaterial(
      base: Color(0xFFE2B660),
      ink: Color(0xFF6A4A17),
      first: Color(0xFF1F2023),
      firstEdge: Color(0xFF000000),
      other: Color(0xFFF7F5EF),
      otherEdge: Color(0xFFB9B3A4),
    ),
    men: [
      _Man('o', 4, 4, 1),
      _Man('o', 4, 5, 0, hidden: true),
      _Man('o', 5, 5, 1, hidden: true),
      _Man('o', 3, 6, 0, hidden: true),
      _Man('o', 4, 3, 0),
      _Man('o', 3, 4, 0),
      _Man('o', 5, 4, 0),
      _Man('o', 2, 2, 0),
      _Man('o', 6, 2, 1),
      _Man('o', 6, 3, 1),
      _Man('o', 5, 2, 1),
      _Man('o', 2, 5, 1),
      _Man('o', 2, 6, 1),
      _Man('o', 6, 5, 1),
      _Man('o', 6, 6, 0),
      _Man('o', 5, 6, 0),
      _Man('o', 1, 3, 1),
      _Man('o', 7, 4, 0),
    ],
    steps: [
      _Step(on: [1], off: [0]),
      _Step(on: [2]),
      _Step(on: [3]),
    ],
  ),
  'gomoku': const _Scene(
    rule: _Rule.lines,
    cols: 9,
    rows: 9,
    material: BoardMaterial(
      base: Color(0xFFCBB37A),
      ink: Color(0xFF57482A),
      first: Color(0xFF1F2023),
      firstEdge: Color(0xFF000000),
      other: Color(0xFFF7F5EF),
      otherEdge: Color(0xFFA9A18C),
    ),
    men: [
      _Man('o', 5, 3, 0, hidden: true),
      _Man('o', 1, 7, 1, hidden: true),
      _Man('o', 6, 2, 0, hidden: true),
      _Man('o', 2, 6, 0),
      _Man('o', 3, 5, 0),
      _Man('o', 4, 4, 0),
      _Man('o', 4, 3, 1),
      _Man('o', 3, 3, 1),
      _Man('o', 5, 5, 1),
      _Man('o', 4, 5, 1),
      _Man('o', 3, 4, 0),
      _Man('o', 5, 4, 0),
      _Man('o', 2, 4, 1),
      _Man('o', 6, 5, 0),
      _Man('o', 5, 6, 1),
    ],
    steps: [
      _Step(on: [0]),
      _Step(on: [1]),
      _Step(on: [2]),
    ],
  ),
  // The plain board of the caliphs: no chequers, abstract pieces.
  'shatranj': const _Scene(
    rule: _Rule.squares,
    cols: 8,
    rows: 8,
    material: BoardMaterial(
      base: Color(0xFFD98E5F),
      ink: Color(0xFF7C3A1E),
      first: Color(0xFFF6E7C8),
      firstEdge: Color(0xFF7C3A1E),
      other: Color(0xFF17626B),
      otherEdge: Color(0xFFBFE3DD),
    ),
    men: [
      _Man('n', 6, 7, 0),
      _Man('p', 4, 1, 1),
      _Man('r', 7, 7, 0),
      _Man('r', 0, 7, 0),
      _Man('n', 1, 7, 0),
      _Man('e', 2, 7, 0),
      _Man('k', 3, 7, 0),
      _Man('f', 4, 7, 0),
      _Man('e', 5, 7, 0),
      _Man('p', 0, 6, 0),
      _Man('p', 1, 6, 0),
      _Man('p', 2, 6, 0),
      _Man('p', 3, 5, 0),
      _Man('p', 4, 5, 0),
      _Man('p', 5, 6, 0),
      _Man('p', 6, 6, 0),
      _Man('p', 7, 6, 0),
      _Man('r', 0, 0, 1),
      _Man('n', 1, 0, 1),
      _Man('e', 2, 0, 1),
      _Man('k', 3, 0, 1),
      _Man('f', 4, 0, 1),
      _Man('e', 5, 0, 1),
      _Man('n', 6, 0, 1),
      _Man('r', 7, 0, 1),
      _Man('p', 0, 1, 1),
      _Man('p', 1, 1, 1),
      _Man('p', 2, 1, 1),
      _Man('p', 3, 2, 1),
      _Man('p', 5, 1, 1),
      _Man('p', 6, 1, 1),
      _Man('p', 7, 1, 1),
    ],
    steps: [
      _Step(go: {0: (5, 5)}),
      _Step(go: {1: (4, 2)}),
      _Step(go: {2: (6, 7)}),
    ],
  ),
  // Four stones sown to the right, the last one in the treasury.
  'mangala': _Scene(
    rule: _Rule.pits,
    cols: 6,
    rows: 2,
    material: const BoardMaterial(
      base: Color(0xFF8A5A33),
      ink: Color(0xFF4B2D16),
      first: Color(0xFFF0DFC0),
      firstEdge: Color(0xFF6E5333),
      other: Color(0xFFE8A13A),
      otherEdge: Color(0xFF7A4B10),
    ),
    men: [
      for (var i = 0; i < 4; i++) _Man('o', 3, 1.0 + i / 100, i % 2),
      for (var r = 0; r < 2; r++)
        for (var c = 0; c < 6; c++)
          if (!(r == 1 && c == 3))
            for (var i = 0; i < 4; i++)
              _Man('o', c.toDouble(), r + i / 100, (c + i + r) % 2),
    ],
    steps: const [
      _Step(go: {3: (3, 1.0)}),
      _Step(go: {2: (4, 1.05)}),
      _Step(go: {1: (5, 1.05)}),
      _Step(go: {0: (6, 1.0)}),
    ],
  ),
  // A mill closes and takes a man.
  'morris': const _Scene(
    rule: _Rule.morris,
    cols: 7,
    rows: 7,
    material: BoardMaterial(
      base: Color(0xFF56606B),
      ink: Color(0xFFE9EDF0),
      first: Color(0xFFF4EFE2),
      firstEdge: Color(0xFF8F897A),
      other: Color(0xFFCC5B3C),
      otherEdge: Color(0xFF6E2A18),
    ),
    men: [
      _Man('o', 3, 1, 0),
      _Man('o', 3, 5, 1),
      _Man('o', 6, 6, 1),
      _Man('o', 0, 0, 0),
      _Man('o', 6, 0, 0),
      _Man('o', 1, 3, 0),
      _Man('o', 4, 4, 0),
      _Man('o', 1, 1, 1),
      _Man('o', 5, 3, 1),
      _Man('o', 2, 4, 1),
      _Man('o', 0, 6, 0),
    ],
    steps: [
      _Step(go: {0: (3, 0)}),
      _Step(off: [2]),
      _Step(go: {1: (3, 6)}),
    ],
  ),
  // The king slips to a corner.
  'hnefatafl': const _Scene(
    rule: _Rule.squares,
    cols: 9,
    rows: 9,
    material: BoardMaterial(
      base: Color(0xFFB98B55),
      ink: Color(0xFF4E3417),
      first: Color(0xFFEFE6D2),
      firstEdge: Color(0xFF5E4A2C),
      other: Color(0xFF2C3B47),
      otherEdge: Color(0xFFA9BCC9),
    ),
    men: [
      _Man('h', 4, 4, 0),
      _Man('o', 5, 1, 1),
      _Man('o', 4, 2, 0),
      _Man('o', 4, 3, 0),
      _Man('o', 2, 4, 0),
      _Man('o', 3, 4, 0),
      _Man('o', 5, 5, 0),
      _Man('o', 6, 4, 0),
      _Man('o', 4, 5, 0),
      _Man('o', 4, 6, 0),
      _Man('o', 3, 0, 1),
      _Man('o', 4, 0, 1),
      _Man('o', 4, 1, 1),
      _Man('o', 0, 3, 1),
      _Man('o', 0, 4, 1),
      _Man('o', 0, 5, 1),
      _Man('o', 1, 4, 1),
      _Man('o', 8, 3, 1),
      _Man('o', 8, 4, 1),
      _Man('o', 8, 5, 1),
      _Man('o', 7, 4, 1),
      _Man('o', 3, 8, 1),
      _Man('o', 4, 8, 1),
      _Man('o', 5, 8, 1),
      _Man('o', 4, 7, 1),
    ],
    steps: [
      _Step(go: {0: (5, 4)}),
      _Step(go: {1: (7, 1)}),
      _Step(go: {0: (5, 0)}),
      _Step(go: {13: (1, 3)}),
      _Step(go: {0: (8, 0)}),
    ],
  ),
  'alquerque': const _Scene(
    rule: _Rule.star,
    cols: 5,
    rows: 5,
    material: BoardMaterial(
      base: Color(0xFFD8BE94),
      ink: Color(0xFF7A5B33),
      first: Color(0xFFFAF3E3),
      firstEdge: Color(0xFF8A7146),
      other: Color(0xFF7B2E2A),
      otherEdge: Color(0xFFE7B7A0),
    ),
    men: [
      _Man('o', 1, 3, 0),
      _Man('o', 2, 1, 1),
      _Man('o', 3, 1, 1),
      _Man('o', 0, 3, 0),
      _Man('o', 0, 4, 0),
      _Man('o', 1, 4, 0),
      _Man('o', 2, 4, 0),
      _Man('o', 3, 4, 0),
      _Man('o', 4, 4, 0),
      _Man('o', 3, 3, 0),
      _Man('o', 4, 3, 0),
      _Man('o', 0, 0, 1),
      _Man('o', 1, 0, 1),
      _Man('o', 2, 0, 1),
      _Man('o', 4, 0, 1),
      _Man('o', 0, 1, 1),
      _Man('o', 4, 1, 1),
      _Man('o', 4, 2, 1),
      _Man('o', 0, 2, 1),
    ],
    steps: [
      _Step(go: {1: (2, 2)}),
      _Step(go: {0: (3, 1)}, off: [1, 2]),
      _Step(go: {13: (2, 1)}),
    ],
  ),
  // An approach that takes the whole line behind.
  'fanorona': const _Scene(
    rule: _Rule.star,
    cols: 9,
    rows: 5,
    material: BoardMaterial(
      base: Color(0xFFB5583A),
      ink: Color(0xFFF1D7B5),
      first: Color(0xFFF8EFDD),
      firstEdge: Color(0xFF6B2C1A),
      other: Color(0xFF26211F),
      otherEdge: Color(0xFFE2B08F),
    ),
    men: [
      _Man('o', 4, 3, 0),
      _Man('o', 4, 1, 1),
      _Man('o', 4, 0, 1),
      _Man('o', 5, 0, 1),
      _Man('o', 0, 4, 0),
      _Man('o', 1, 4, 0),
      _Man('o', 2, 4, 0),
      _Man('o', 3, 4, 0),
      _Man('o', 6, 4, 0),
      _Man('o', 7, 4, 0),
      _Man('o', 0, 3, 0),
      _Man('o', 2, 3, 0),
      _Man('o', 8, 3, 0),
      _Man('o', 7, 3, 0),
      _Man('o', 0, 0, 1),
      _Man('o', 1, 0, 1),
      _Man('o', 2, 0, 1),
      _Man('o', 7, 0, 1),
      _Man('o', 8, 0, 1),
      _Man('o', 1, 1, 1),
      _Man('o', 6, 1, 1),
      _Man('o', 8, 1, 1),
      _Man('o', 0, 2, 1),
      _Man('o', 3, 2, 0),
      _Man('o', 7, 2, 1),
    ],
    steps: [
      _Step(go: {0: (4, 2)}, off: [1, 2]),
      _Step(go: {3: (4, 0)}),
    ],
  ),
  'foxgeese': const _Scene(
    rule: _Rule.cross,
    cols: 7,
    rows: 7,
    material: BoardMaterial(
      base: Color(0xFFD5E2E8),
      ink: Color(0xFF5C7885),
      first: Color(0xFFE0661F),
      firstEdge: Color(0xFF7A2F08),
      other: Color(0xFFFFFFFF),
      otherEdge: Color(0xFF6E8792),
    ),
    men: [
      _Man('x', 3, 3, 0),
      _Man('o', 4, 2, 1),
      _Man('o', 2, 1, 1),
      _Man('o', 2, 0, 1),
      _Man('o', 3, 0, 1),
      _Man('o', 4, 0, 1),
      _Man('o', 3, 1, 1),
      _Man('o', 4, 1, 1),
      _Man('o', 0, 2, 1),
      _Man('o', 1, 2, 1),
      _Man('o', 2, 2, 1),
      _Man('o', 6, 2, 1),
      _Man('o', 0, 3, 1),
      _Man('o', 6, 3, 1),
    ],
    steps: [
      _Step(go: {0: (5, 1)}, off: [1]),
    ],
  ),
  // Black and white pebbles on lava rock: every move is a jump.
  'konane': _Scene(
    rule: _Rule.squares,
    cols: 6,
    rows: 6,
    material: const BoardMaterial(
      base: Color(0xFF3D3A40),
      ink: Color(0xFF222024),
      first: Color(0xFFEFE8DA),
      firstEdge: Color(0xFF8D8676),
      other: Color(0xFF17161A),
      otherEdge: Color(0xFF7C7884),
    ),
    men: [
      const _Man('o', 2, 4, 0),
      const _Man('o', 2, 3, 1),
      const _Man('o', 5, 2, 1),
      const _Man('o', 4, 2, 0),
      for (var r = 0; r < 6; r++)
        for (var c = 0; c < 6; c++)
          if (!(c == 2 && r >= 2 && r <= 4) &&
              !(r == 2 && c >= 3) &&
              !(r == 3 && c == 3))
            _Man('o', c.toDouble(), r.toDouble(), (r + c) % 2),
    ],
    steps: const [
      _Step(go: {0: (2, 2)}, off: [1]),
      _Step(go: {2: (3, 2)}, off: [3]),
    ],
  ),
  'intl-draughts': _Scene(
    rule: _Rule.squares,
    cols: 8,
    rows: 8,
    material: const BoardMaterial(
      base: Color(0xFFE9D9B8),
      second: Color(0xFF8A4B32),
      ink: Color(0xFF52271A),
      first: Color(0xFFFBF5E6),
      firstEdge: Color(0xFFA08A66),
      other: Color(0xFF2A1E1B),
      otherEdge: Color(0xFF9A7A68),
    ),
    men: [
      const _Man('o', 2, 5, 0),
      const _Man('o', 5, 2, 1),
      const _Man('o', 3, 6, 0),
      for (var r = 0; r < 8; r++)
        for (var c = 0; c < 8; c++)
          if ((r + c).isOdd &&
              (r < 3 || r > 4) &&
              !(r == 5 && c == 2) &&
              !(r == 2 && c == 5) &&
              !(r == 6 && c == 3))
            _Man('o', c.toDouble(), r.toDouble(), r < 3 ? 1 : 0),
    ],
    steps: const [
      _Step(go: {0: (3, 4)}),
      _Step(go: {1: (4, 3)}),
      _Step(go: {2: (2, 5)}),
    ],
  ),
};

/// Where the shelf looks at a board: the middle of the window (0..1 of
/// the board) and how many squares it shows.
final Map<_Scene, (double, double, double)> _focus = {
  for (final e in const {
    'chess': (1.0, 0.0, 4.0),
    'chessvariants': (0.5, 0.64, 4.0),
    'shogi': (1.0, 1.0, 4.0),
    'xiangqi': (0.5, 0.0, 4.6),
    'janggi': (0.5, 1.0, 4.6),
    'go': (0.5, 0.5, 6.0),
    'gomoku': (0.48, 0.5, 5.6),
    'shatranj': (0.44, 1.0, 4.0),
    'mangala': (0.0, 0.5, 4.0),
    'hnefatafl': (0.5, 0.5, 5.0),
    'fanorona': (0.45, 0.5, 5.3),
    'konane': (0.5, 0.5, 4.0),
    'intl-draughts': (1.0, 1.0, 4.0),
  }.entries)
    _scenes[e.key]!: e.value,
};

_Scene _sceneOf(String game) =>
    _scenes[game] ??
    _scenes[switch (game) {
      'tr-draughts' || 'checkers' => 'intl-draughts',
      _ => 'chess',
    }]!;

/// Games whose opening position the console can show, with the arrows of
/// the moves an engine is thinking about.
const Map<String, String> _starts = {
  'chess': 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR',
  'shatranj': 'rnekfenr/pppppppp/8/8/8/8/PPPPPPPP/RNEKFENR',
  'xiangqi':
      '車馬象士將士象馬車/9/1砲5砲1/卒1卒1卒1卒1卒/9/'
      '9/兵1兵1兵1兵1兵/1炮5炮1/9/俥傌相仕帥仕相傌俥',
};

bool hasStart(String game) => _starts.containsKey(game);

final Map<String, _Scene> _startScenes = {
  for (final e in _starts.entries) e.key: _fromStart(e.key, e.value),
};

_Scene _fromStart(String game, String fen) {
  final base = _scenes[game]!;
  final men = <_Man>[];
  final rows = fen.split('/');
  for (var y = 0; y < rows.length; y++) {
    var x = 0;
    for (final ch in rows[y].split('')) {
      final n = int.tryParse(ch);
      if (n != null) {
        x += n;
        continue;
      }
      final own = game == 'xiangqi' ? y > 4 : ch == ch.toUpperCase();
      final kind = switch (game) {
        'chess' => ch.toUpperCase(),
        'shatranj' => ch.toLowerCase(),
        _ => const {'俥': '車', '傌': '馬'}[ch] ?? ch,
      };
      men.add(_Man(kind, x.toDouble(), y.toDouble(), own ? 0 : 1));
      x++;
    }
  }
  return _Scene(
    rule: base.rule,
    cols: base.cols,
    rows: base.rows,
    material: base.material,
    men: men,
  );
}

/// From and to of a first move in coordinates ("e2e4", "h2e2"), as board
/// columns and rows; null for anything else. Engines count xiangqi's
/// ranks from 0 or from 1: the reading with a man of ours on the first
/// point is the right one.
(double, double, double, double)? _coordinates(String move, _Scene scene) {
  final m = RegExp(r'^([a-i])(\d{1,2})([a-i])(\d{1,2})').firstMatch(move);
  if (m == null) return null;
  final x = m[1]!.codeUnitAt(0) - 97.0, x2 = m[3]!.codeUnitAt(0) - 97.0;
  for (final zero in const [0, 1]) {
    final y = scene.rows - zero - double.parse(m[2]!);
    if (scene.men.any((q) => q.side == 0 && q.x == x && q.y == y)) {
      return (x, y, x2, scene.rows - zero - double.parse(m[4]!));
    }
  }
  return null;
}

/// The opening position with the first move of every line an engine
/// reports, the best one strongest.
class ThinkingBoard extends StatelessWidget {
  const ThinkingBoard(
    this.game, {
    super.key,
    required this.size,
    required this.moves,
    required this.colour,
  });

  final String game;
  final double size;
  final List<String> moves;
  final Color colour;

  @override
  Widget build(BuildContext context) {
    final scene = _startScenes[game]!;
    final a = scene.aspect;
    return SizedBox(
      width: a >= 1 ? size : size * a,
      height: a >= 1 ? size / a : size,
      child: CustomPaint(
        painter: _BoardPainter(scene, size * .045, false, null),
        foregroundPainter: _ArrowPainter(scene, moves, colour),
      ),
    );
  }
}

void _drawArrow(
  Canvas canvas,
  Offset a,
  Offset b,
  double u,
  bool best,
  Paint paint,
) {
  final d = b - a;
  if (d.distance < 1) return;
  final dir = d / d.distance, side = Offset(-dir.dy, dir.dx);
  final w = u * (best ? .13 : .085);
  final neck = b - dir * u * .42;
  canvas.drawPath(
    Path()..addPolygon([
      a + side * w,
      neck + side * w,
      neck + side * w * 2.6,
      b,
      neck - side * w * 2.6,
      neck - side * w,
      a - side * w,
    ], true),
    paint,
  );
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.scene, List<String> moves, this.colour)
    : moves = List.of(moves);

  final _Scene scene;
  final List<String> moves;
  final Color colour;

  @override
  bool shouldRepaint(_ArrowPainter o) =>
      o.colour != colour || o.moves.join() != moves.join();

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Grid(scene, Offset.zero & size);
    for (var i = moves.length - 1; i >= 0; i--) {
      final m = _coordinates(moves[i], scene);
      if (m == null) continue;
      final a = g.at(m.$1, m.$2), b = g.at(m.$3, m.$4);
      _drawArrow(
        canvas,
        a,
        b,
        g.u,
        i == 0,
        Paint()..color = colour.withAlpha(i == 0 ? 235 : 130),
      );
    }
  }
}

/// The colours of a game's board (engine marks use them).
BoardMaterial materialOf(String game) => _sceneOf(game).material;

/// Width / height of a game's board.
double boardAspect(String game) => _sceneOf(game).aspect;

/// A game's board. [live] plays its few moves in a loop (still for people
/// who turned animations off).
class GameBoard extends StatefulWidget {
  const GameBoard(
    this.game, {
    super.key,
    required this.size,
    this.live = false,
    this.radius,
    this.square = false,
  });

  final String game;

  /// The longer side.
  final double size;
  final bool live;
  final double? radius;

  /// Fills a square with the board's material (the shelf).
  final bool square;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  static const double _lead = 0.9, _each = 1.25, _hold = 2.6;

  void _set() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final n = _sceneOf(widget.game).steps.length;
    if (!widget.live || still || n == 0) {
      _c?.dispose();
      _c = null;
      return;
    }
    final d = Duration(
      milliseconds: ((_lead + _each * n + _hold) * 1000).round(),
    );
    final c = _c ??= AnimationController(vsync: this);
    if (c.duration != d) {
      c.duration = d;
      c.repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _set();
  }

  @override
  void didUpdateWidget(GameBoard old) {
    super.didUpdateWidget(old);
    if (old.game != widget.game) _c?.reset();
    _set();
    if (old.game != widget.game) _c?.repeat();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = _sceneOf(widget.game);
    final a = widget.square ? 1.0 : scene.aspect;
    final w = a >= 1 ? widget.size : widget.size * a;
    final h = a >= 1 ? widget.size / a : widget.size;
    final r = widget.radius ?? widget.size * 0.07;
    final c = _c;
    return RepaintBoundary(
      child: SizedBox(
        width: w,
        height: h,
        child: CustomPaint(
          painter: _BoardPainter(scene, r, widget.square, c),
          isComplex: true,
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  _BoardPainter(this.scene, this.radius, this.square, this.clock)
    : super(repaint: clock);

  final _Scene scene;
  final double radius;
  final bool square;
  final AnimationController? clock;

  BoardMaterial get m => scene.material;

  @override
  bool shouldRepaint(_BoardPainter o) =>
      o.scene != scene || o.radius != radius || o.clock != clock;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(outer, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(outer, Paint()..color = m.base);
    var area = outer;
    if (square) area = _close(size);
    final g = _Grid(scene, area);
    _ground(canvas, g, outer);
    _men(canvas, g);
    // A thin lit edge: the board has a thickness.
    canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x33FFFFFF),
    );
    canvas.restore();
  }

  /// On the shelf a board is seen from close: the part of it where the
  /// game is, large enough to tell a knight from a bishop. Returns where
  /// the whole board lies around that window.
  Rect _close(Size size) {
    final (fx, fy, cells) = _focus[scene] ?? (0.5, 0.5, 0.0);
    final wide = switch (scene.rule) {
      _Rule.pits => 8.5,
      _Rule.lines || _Rule.star => scene.cols + 0.3,
      _Rule.squares => scene.cols.toDouble(),
      _ => 7.4,
    };
    final w = size.width * (cells == 0 ? 1 : wide / cells);
    final h = w / scene.aspect;
    double place(double f, double board, double window) => board <= window
        ? (window - board) / 2
        : -(f * board - window / 2).clamp(0.0, board - window);
    return Rect.fromLTWH(
      place(fx, w, size.width),
      place(fy, h, size.height),
      w,
      h,
    );
  }

  // ------------------------------------------------------------ ground

  void _ground(Canvas canvas, _Grid g, Rect outer) {
    final u = g.u;
    final line = Paint()
      ..color = m.ink
      ..strokeWidth = math.max(0.7, u * 0.045)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    void seg(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(g.at(x1, y1), g.at(x2, y2), line);
    switch (scene.rule) {
      case _Rule.squares:
        final second = m.second;
        if (second != null) {
          final fill = Paint()..color = second;
          for (var r = 0; r < scene.rows; r++) {
            for (var c = (r + 1) % 2; c < scene.cols; c += 2) {
              canvas.drawRect(
                Rect.fromCenter(
                  center: g.at(c.toDouble(), r.toDouble()),
                  width: u + 0.4,
                  height: u + 0.4,
                ),
                fill,
              );
            }
          }
          // King of the hill: the hill.
          if (scene.looksLike('chessvariants')) {
            canvas.drawRect(
              Rect.fromPoints(g.at(2.5, 2.5), g.at(4.5, 4.5)),
              Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = u * 0.12
                ..color = m.ink,
            );
          }
        } else if (scene.looksLike('konane')) {
          // Hollows in the rock.
          for (var r = 0; r < scene.rows; r++) {
            for (var c = 0; c < scene.cols; c++) {
              canvas.drawCircle(
                g.at(c.toDouble(), r.toDouble()),
                u * 0.4,
                Paint()..color = m.ink,
              );
            }
          }
        } else {
          for (var i = 1; i < scene.cols; i++) {
            seg(i - 0.5, -0.5, i - 0.5, scene.rows - 0.5);
          }
          for (var i = 1; i < scene.rows; i++) {
            seg(-0.5, i - 0.5, scene.cols - 0.5, i - 0.5);
          }
          if (scene.looksLike('shogi')) {
            for (final (x, y) in const [
              (2.5, 2.5),
              (5.5, 2.5),
              (2.5, 5.5),
              (5.5, 5.5),
            ]) {
              canvas.drawCircle(g.at(x, y), u * 0.08, Paint()..color = m.ink);
            }
          }
          if (scene.looksLike('hnefatafl')) {
            final mark = Paint()..color = m.ink.withAlpha(70);
            final e = scene.cols - 1.0;
            for (final (x, y) in [
              (0.0, 0.0),
              (e, 0.0),
              (0.0, e),
              (e, e),
              (e / 2, e / 2),
            ]) {
              final c = g.at(x, y);
              canvas.drawRect(
                Rect.fromCenter(center: c, width: u, height: u),
                mark,
              );
              canvas.drawLine(
                c.translate(-u * .28, -u * .28),
                c.translate(u * .28, u * .28),
                line,
              );
              canvas.drawLine(
                c.translate(u * .28, -u * .28),
                c.translate(-u * .28, u * .28),
                line,
              );
            }
          }
        }
      case _Rule.lines:
      case _Rule.star:
        final cols = scene.cols, rows = scene.rows;
        final far = scene.rows == 10;
        for (var r = 0; r < rows; r++) {
          seg(0, r.toDouble(), cols - 1.0, r.toDouble());
        }
        for (var c = 0; c < cols; c++) {
          final x = c.toDouble();
          final river =
              far && c > 0 && c < cols - 1 && scene.looksLike('xiangqi');
          if (river) {
            seg(x, 0, x, 4);
            seg(x, 5, x, 9);
          } else {
            seg(x, 0, x, rows - 1.0);
          }
        }
        if (far) {
          for (final y in const [0.0, 7.0]) {
            seg(3, y, 5, y + 2);
            seg(5, y, 3, y + 2);
          }
        }
        if (scene.rule == _Rule.star) {
          if (scene.looksLike('go')) {
            final n = cols - 1.0, k = cols == 9 ? 2.0 : 3.0;
            for (final (x, y) in [
              (k, k),
              (n - k, k),
              (k, n - k),
              (n - k, n - k),
              (n / 2, n / 2),
              if (cols == 19) ...[
                (k, n / 2),
                (n - k, n / 2),
                (n / 2, k),
                (n / 2, n - k),
              ],
            ]) {
              canvas.drawCircle(g.at(x, y), u * 0.1, Paint()..color = m.ink);
            }
          } else {
            for (var r = 0; r < rows - 1; r++) {
              for (var c = 0; c < cols - 1; c++) {
                final x = c.toDouble(), y = r.toDouble();
                if ((r + c).isEven) {
                  seg(x, y, x + 1, y + 1);
                } else {
                  seg(x + 1, y, x, y + 1);
                }
              }
            }
          }
        }
      case _Rule.morris:
        for (final k in const [0.0, 1.0, 2.0]) {
          canvas.drawRect(
            Rect.fromPoints(g.at(k, k), g.at(6 - k, 6 - k)),
            line,
          );
        }
        seg(3, 0, 3, 2);
        seg(3, 4, 3, 6);
        seg(0, 3, 2, 3);
        seg(4, 3, 6, 3);
      case _Rule.cross:
        bool on(int x, int y) =>
            x >= 0 &&
            x < 7 &&
            y >= 0 &&
            y < 7 &&
            ((x >= 2 && x <= 4) || (y >= 2 && y <= 4));
        for (var y = 0; y < 7; y++) {
          for (var x = 0; x < 7; x++) {
            if (!on(x, y)) continue;
            final dx = x.toDouble(), dy = y.toDouble();
            if (on(x + 1, y)) seg(dx, dy, dx + 1, dy);
            if (on(x, y + 1)) seg(dx, dy, dx, dy + 1);
            if ((x + y).isEven) {
              if (on(x + 1, y + 1)) seg(dx, dy, dx + 1, dy + 1);
              if (on(x - 1, y + 1)) seg(dx, dy, dx - 1, dy + 1);
            }
            canvas.drawCircle(g.at(dx, dy), u * 0.09, Paint()..color = m.ink);
          }
        }
      case _Rule.pits:
        final fill = Paint()..color = m.ink;
        final lit = Paint()
          ..color = const Color(0x40FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.6, u * 0.03);
        for (var r = 0; r < 2; r++) {
          for (var c = 0; c < 6; c++) {
            final o = g.at(c.toDouble(), r.toDouble());
            canvas.drawCircle(o, u * 0.42, fill);
            canvas.drawArc(
              Rect.fromCircle(center: o, radius: u * 0.42),
              0.3,
              2.4,
              false,
              lit,
            );
          }
        }
        for (final x in const [-1.0, 6.0]) {
          final o = g.at(x, 0.5);
          final rr = RRect.fromRectAndRadius(
            Rect.fromCenter(center: o, width: u * 0.8, height: u * 1.84),
            Radius.circular(u * 0.4),
          );
          canvas.drawRRect(rr, fill);
          canvas.drawRRect(rr, lit);
        }
    }
  }

  // -------------------------------------------------------------- men

  void _men(Canvas canvas, _Grid g) {
    final n = scene.steps.length;
    final c = clock;
    // Seconds since the scene began; a still board shows the start.
    final secs = c == null || c.duration == null
        ? 0.0
        : c.value * c.duration!.inMilliseconds / 1000;
    final since = secs - _GameBoardState._lead;
    // The whole position fades out at the end and in again.
    final total = c?.duration == null
        ? 1.0
        : c!.duration!.inMilliseconds / 1000;
    final back = c == null ? 0.0 : ((secs - (total - 0.45)) / 0.45).clamp(0, 1);

    final pos = [for (final x in scene.men) (x.x, x.y)];
    final seen = [for (final x in scene.men) x.hidden ? 0.0 : 1.0];
    final lift = List<double>.filled(scene.men.length, 0);
    var last = const <int>[];
    var lastStrength = 0.0;
    if (c != null) {
      for (var i = 0; i < n; i++) {
        final t = ((since - i * _GameBoardState._each) / 0.62).clamp(0.0, 1.0);
        if (t <= 0) break;
        final e = Curves.easeInOutCubic.transform(t);
        final s = scene.steps[i];
        s.go.forEach((k, to) {
          final (fx, fy) = pos[k];
          pos[k] = (fx + (to.$1 - fx) * e, fy + (to.$2 - fy) * e);
          lift[k] = math.sin(math.pi * t);
        });
        for (final k in s.off) {
          seen[k] = 1 - Curves.easeIn.transform(((t - 0.7) / 0.3).clamp(0, 1));
        }
        for (final k in s.on) {
          seen[k] = Curves.easeOutBack.transform(t).clamp(0.0, 1.1);
        }
        last = [...s.go.keys, ...s.on];
        lastStrength = t;
      }
    }
    // The last move is marked under its man.
    for (final k in last) {
      if (scene.rule == _Rule.pits) break;
      canvas.drawCircle(
        g.at(pos[k].$1, pos[k].$2),
        g.u * 0.56,
        Paint()
          ..color = const Color(0xFFF2C14E)
              .withAlpha((150 * lastStrength * (1 - back)).round()),
      );
    }
    for (final (x, y) in scene.marks) {
      canvas.drawCircle(
        g.at(x, y),
        g.u * 0.5,
        Paint()..color = const Color(0x8CF2C14E),
      );
    }
    // Lifted men are drawn over the others.
    final order = [
      for (var i = 0; i < scene.men.length; i++)
        if (lift[i] == 0) i,
      for (var i = 0; i < scene.men.length; i++)
        if (lift[i] != 0) i,
    ];
    for (final i in order) {
      if (seen[i] <= 0.01) continue;
      var at = g.at(pos[i].$1, pos[i].$2);
      if (scene.rule == _Rule.pits) at = g.pebble(pos[i], i);
      _man(canvas, scene.men[i], at, g.u, seen[i], lift[i]);
    }
    if (back > 0) {
      // Fade towards the board colour; the start position is under it at
      // the next round.
      canvas.drawRect(
        g.area,
        Paint()..color = m.base.withAlpha((150 * back).round()),
      );
    }
  }

  void _man(
    Canvas canvas,
    _Man man,
    Offset at,
    double u,
    double seen,
    double lift,
  ) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    final k = seen * (1 + 0.14 * lift);
    canvas.scale(k);
    final fill = man.side == 0 ? m.first : m.other;
    final edge = man.side == 0 ? m.firstEdge : m.otherEdge;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.6, u * 0.05)
      ..strokeJoin = StrokeJoin.round
      ..color = edge;
    final shade = Paint()
      ..color = Color.fromARGB((70 + 40 * lift).round(), 0, 0, 0);
    final drop = Offset(0, u * (0.06 + 0.14 * lift));
    final kind = man.kind;
    if (kind == 'o' || kind == 'h' || kind == 'x' || kind == 'c') {
      final r = scene.rule == _Rule.pits
          ? u * 0.135
          : scene.rule == _Rule.squares && m.second == null
          ? u * 0.36
          : scene.rule == _Rule.squares
          ? u * 0.38
          : scene.cols <= 7
          ? u * 0.36
          : u * 0.46;
      final body = Rect.fromCircle(center: Offset.zero, radius: r);
      canvas.drawCircle(drop, r, shade);
      canvas.drawCircle(
        Offset.zero,
        r,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.45),
            radius: 1.1,
            colors: [
              Color.lerp(fill, const Color(0xFFFFFFFF), 0.28)!,
              fill,
              Color.lerp(fill, const Color(0xFF000000), 0.16)!,
            ],
            stops: const [0, 0.5, 1],
          ).createShader(body),
      );
      if (r > 3) {
        canvas.drawCircle(
          Offset.zero,
          r - stroke.strokeWidth / 2,
          stroke..color = edge.withAlpha(150),
        );
      }
      if (kind == 'h') {
        // The king wears a cross.
        final p = Paint()
          ..color = const Color(0xFFC98A1B)
          ..strokeWidth = u * 0.12
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(0, -r * .5), Offset(0, r * .5), p);
        canvas.drawLine(Offset(-r * .5, 0), Offset(r * .5, 0), p);
      }
      if (kind == 'c') {
        // A draughts king: a second man on top, and its crown.
        canvas.drawPath(
          Path()
            ..moveTo(-r * .5, r * .34)
            ..lineTo(-r * .56, -r * .3)
            ..lineTo(-r * .22, 0)
            ..lineTo(0, -r * .5)
            ..lineTo(r * .22, 0)
            ..lineTo(r * .56, -r * .3)
            ..lineTo(r * .5, r * .34)
            ..close(),
          Paint()..color = const Color(0xFFD29A2E),
        );
      }
      if (kind == 'x') {
        final ear = Paint()..color = m.firstEdge;
        final face = Path()
          ..moveTo(-r * .6, -r * .55)
          ..lineTo(-r * .18, -r * .22)
          ..lineTo(r * .18, -r * .22)
          ..lineTo(r * .6, -r * .55)
          ..lineTo(r * .46, r * .1)
          ..lineTo(0, r * .62)
          ..lineTo(-r * .46, r * .1)
          ..close();
        canvas.drawPath(face, ear);
      }
    } else if (kind.codeUnitAt(0) > 0x3000) {
      if (scene.rule == _Rule.squares) {
        _koma(canvas, man, u, fill, stroke, shade, drop);
      } else {
        _disc(canvas, man, u, fill, edge, shade, drop);
      }
    } else {
      final path = _figure(kind, u);
      canvas.drawPath(path.shift(drop), shade);
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(path, stroke);
    }
    canvas.restore();
  }

  void _koma(
    Canvas canvas,
    _Man man,
    double u,
    Color fill,
    Paint stroke,
    Paint shade,
    Offset drop,
  ) {
    if (man.side == 1) canvas.rotate(math.pi);
    final p = Path()
      ..moveTo(0, -u * .43)
      ..lineTo(u * .27, -u * .29)
      ..lineTo(u * .37, u * .4)
      ..lineTo(-u * .37, u * .4)
      ..lineTo(-u * .27, -u * .29)
      ..close();
    canvas.drawPath(p.shift(man.side == 1 ? -drop : drop), shade);
    canvas.drawPath(p, Paint()..color = fill);
    canvas.drawPath(p, stroke);
    _glyph(
      canvas,
      man.kind,
      u * .5,
      '龍馬全圭杏と'.contains(man.kind)
          ? const Color(0xFFB3261E)
          : const Color(0xFF241609),
      Offset(0, u * .04),
    );
  }

  void _disc(
    Canvas canvas,
    _Man man,
    double u,
    Color fill,
    Color edge,
    Paint shade,
    Offset drop,
  ) {
    final eight = scene.looksLike('janggi');
    final big = man.kind == '楚' || man.kind == '漢';
    final r = u * (eight ? (big ? .5 : .4) : .44);
    Path shape(double r) {
      if (!eight) {
        return Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
      }
      final p = Path();
      for (var i = 0; i < 8; i++) {
        final a = math.pi / 8 + i * math.pi / 4;
        final o = Offset(math.cos(a) * r * 1.06, math.sin(a) * r * 1.06);
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    canvas.drawPath(shape(r).shift(drop), shade);
    canvas.drawPath(shape(r), Paint()..color = fill);
    canvas.drawPath(
      shape(r * .86),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, u * 0.05)
        ..color = edge,
    );
    _glyph(canvas, man.kind, r * 1.18, edge, Offset.zero);
  }

  void _glyph(Canvas canvas, String t, double size, Color colour, Offset at) {
    if (size < 5) return;
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontFamily: 'BoardPieces',
          fontSize: size,
          height: 1,
          color: colour,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  /// Chess figures (capitals) and the plain pieces of shatranj (small
  /// letters), standing on their square.
  static Path _figure(String kind, double u) {
    final p = Path();
    double k(double v) => v * u;
    void foot(double w) {
      p.addRRect(
        RRect.fromLTRBR(k(-w), k(.27), k(w), k(.38), Radius.circular(k(.04))),
      );
    }

    Path join(Path a) => a;
    switch (kind) {
      case 'P':
        final b = Path()
          ..addOval(
            Rect.fromCircle(center: Offset(0, k(-.14)), radius: k(.135)),
          );
        final s = Path()
          ..moveTo(k(-.2), k(.3))
          ..quadraticBezierTo(k(-.04), k(.14), k(-.075), k(-.06))
          ..lineTo(k(.075), k(-.06))
          ..quadraticBezierTo(k(.04), k(.14), k(.2), k(.3))
          ..close();
        foot(.23);
        return join(
          Path.combine(
            PathOperation.union,
            Path.combine(PathOperation.union, b, s),
            p,
          ),
        );
      case 'R':
        final b = Path()
          ..moveTo(k(-.25), k(-.34))
          ..lineTo(k(-.13), k(-.34))
          ..lineTo(k(-.13), k(-.26))
          ..lineTo(k(-.06), k(-.26))
          ..lineTo(k(-.06), k(-.34))
          ..lineTo(k(.06), k(-.34))
          ..lineTo(k(.06), k(-.26))
          ..lineTo(k(.13), k(-.26))
          ..lineTo(k(.13), k(-.34))
          ..lineTo(k(.25), k(-.34))
          ..lineTo(k(.25), k(-.17))
          ..lineTo(k(.16), k(-.11))
          ..lineTo(k(.19), k(.3))
          ..lineTo(k(-.19), k(.3))
          ..lineTo(k(-.16), k(-.11))
          ..lineTo(k(-.25), k(-.17))
          ..close();
        foot(.28);
        return Path.combine(PathOperation.union, b, p);
      case 'N':
        final b = Path()
          ..moveTo(k(-.2), k(.3))
          ..cubicTo(k(-.2), k(.12), k(.02), k(.06), k(.0), k(-.07))
          ..cubicTo(k(-.07), k(-.02), k(-.15), k(-.0), k(-.2), k(.03))
          ..cubicTo(k(-.25), k(.06), k(-.32), k(-.02), k(-.28), k(-.08))
          ..cubicTo(k(-.22), k(-.15), k(-.17), k(-.27), k(-.05), k(-.31))
          ..lineTo(k(-.03), k(-.41))
          ..lineTo(k(.05), k(-.32))
          ..cubicTo(k(.24), k(-.26), k(.3), k(.02), k(.23), k(.3))
          ..close();
        foot(.27);
        return Path.combine(PathOperation.union, b, p);
      case 'B':
        final b = Path()
          ..moveTo(0, k(-.34))
          ..cubicTo(k(.24), k(-.18), k(.2), k(.0), k(.08), k(.08))
          ..quadraticBezierTo(k(.07), k(.2), k(.2), k(.3))
          ..lineTo(k(-.2), k(.3))
          ..quadraticBezierTo(k(-.07), k(.2), k(-.08), k(.08))
          ..cubicTo(k(-.2), k(.0), k(-.24), k(-.18), 0, k(-.34))
          ..close();
        final top = Path()
          ..addOval(
            Rect.fromCircle(center: Offset(0, k(-.37)), radius: k(.05)),
          );
        foot(.24);
        return Path.combine(
          PathOperation.union,
          Path.combine(PathOperation.union, b, top),
          p,
        );
      case 'Q':
        final b = Path()
          ..moveTo(k(-.32), k(-.22))
          ..lineTo(k(-.17), k(-.02))
          ..lineTo(k(-.15), k(-.32))
          ..lineTo(k(-.045), k(-.05))
          ..lineTo(0, k(-.36))
          ..lineTo(k(.045), k(-.05))
          ..lineTo(k(.15), k(-.32))
          ..lineTo(k(.17), k(-.02))
          ..lineTo(k(.32), k(-.22))
          ..lineTo(k(.2), k(.3))
          ..lineTo(k(-.2), k(.3))
          ..close();
        foot(.26);
        return Path.combine(PathOperation.union, b, p);
      case 'K':
        final b = Path()
          ..moveTo(k(-.17), k(.3))
          ..lineTo(k(-.2), k(.12))
          ..cubicTo(k(-.42), k(-.04), k(-.26), k(-.26), 0, k(-.12))
          ..cubicTo(k(.26), k(-.26), k(.42), k(-.04), k(.2), k(.12))
          ..lineTo(k(.17), k(.3))
          ..close();
        final x = Path()
          ..addRect(Rect.fromLTRB(k(-.04), k(-.42), k(.04), k(-.1)))
          ..addRect(Rect.fromLTRB(k(-.12), k(-.35), k(.12), k(-.27)));
        foot(.27);
        return Path.combine(
          PathOperation.union,
          Path.combine(PathOperation.union, b, x),
          p,
        );
      // Capablanca chess: knight with bishop, knight with rook.
      case 'A':
      case 'C':
        return Path.combine(
          PathOperation.union,
          _figure(kind == 'A' ? 'B' : 'R', u * .78).shift(Offset(-k(.13), 0)),
          _figure('N', u * .78).shift(Offset(k(.15), k(.03))),
        );
      // Shatranj: the abstract sets of the first centuries.
      case 'p':
        return Path()
          ..moveTo(k(-.17), k(.28))
          ..lineTo(k(-.12), k(.02))
          ..quadraticBezierTo(0, k(-.24), k(.12), k(.02))
          ..lineTo(k(.17), k(.28))
          ..close();
      case 'r':
        return Path()
          ..moveTo(k(-.27), k(.32))
          ..lineTo(k(-.27), k(-.3))
          ..lineTo(0, k(-.06))
          ..lineTo(k(.27), k(-.3))
          ..lineTo(k(.27), k(.32))
          ..close();
      case 'n':
        return Path()
          ..moveTo(k(-.24), k(.32))
          ..lineTo(k(-.22), k(-.06))
          ..quadraticBezierTo(k(-.1), k(-.34), k(.12), k(-.3))
          ..lineTo(k(.32), k(-.14))
          ..lineTo(k(.2), k(-.02))
          ..lineTo(k(.24), k(.32))
          ..close();
      case 'e':
        return Path()
          ..moveTo(k(-.25), k(.32))
          ..lineTo(k(-.22), k(-.05))
          ..lineTo(k(-.16), k(-.3))
          ..lineTo(k(-.04), k(-.1))
          ..lineTo(k(.04), k(-.1))
          ..lineTo(k(.16), k(-.3))
          ..lineTo(k(.22), k(-.05))
          ..lineTo(k(.25), k(.32))
          ..close();
      case 'k':
      case 'f':
        final s = kind == 'k' ? 1.0 : .84;
        final b = Path()
          ..moveTo(k(-.29 * s), k(.32))
          ..lineTo(k(-.25 * s), k(-.05 * s))
          ..quadraticBezierTo(0, k(-.42 * s), k(.25 * s), k(-.05 * s))
          ..lineTo(k(.29 * s), k(.32))
          ..close();
        final top = Path()
          ..addOval(
            Rect.fromCircle(center: Offset(0, k(-.27 * s)), radius: k(.1 * s)),
          );
        return Path.combine(PathOperation.union, b, top);
    }
    return p;
  }
}

/// Where the board's squares or points are.
class _Grid {
  _Grid(this.scene, this.area) {
    switch (scene.rule) {
      case _Rule.squares:
        u = area.width / scene.cols;
        x0 = area.left + u / 2;
        y0 = area.top + u / 2;
      case _Rule.pits:
        u = area.width / 8.5;
        x0 = area.center.dx - 2.5 * u;
        y0 = area.center.dy - 0.5 * u;
      case _Rule.lines:
      case _Rule.star:
        u = area.width / (scene.cols - 1 + 1.3);
        x0 = area.left + 0.65 * u;
        y0 = area.top + 0.65 * u;
      case _Rule.morris:
      case _Rule.cross:
        u = area.width / 7.4;
        x0 = area.left + 0.7 * u;
        y0 = area.top + 0.7 * u;
    }
  }

  final _Scene scene;
  final Rect area;
  late final double u, x0, y0;

  Offset at(double x, double y) => Offset(x0 + x * u, y0 + y * u);

  /// A pebble's own place inside its pit.
  Offset pebble((double, double) p, int i) {
    final (x, y) = p;
    final store = x > 5.5;
    final row = store ? 0.5 : y.floorToDouble();
    final a = (y - y.floor()) * 100 * (math.pi / 2) + 0.6 + x;
    final r = store ? 0.0 : u * 0.17;
    return at(x, x > 5 ? row + (y - row) * (6 - x).clamp(0, 1) : y) +
        Offset(math.cos(a) * r, math.sin(a) * r);
  }
}

/// An engine's mark: its letters on a piece of the game it plays, in the
/// colours of that board. The shape tells the game, the letters the engine.
class PieceMark extends StatelessWidget {
  const PieceMark({
    super.key,
    required this.game,
    required this.letters,
    required this.size,
  });

  final String game;
  final String letters;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(
      painter: _MarkPainter(game, letters, DefaultTextStyle.of(context).style),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.game, this.letters, this.style);

  final String game, letters;
  final TextStyle style;

  @override
  bool shouldRepaint(_MarkPainter o) => o.game != game || o.letters != letters;

  @override
  void paint(Canvas canvas, Size size) {
    final m = materialOf(game);
    final s = size.width;
    final r = Offset.zero & size;
    final c = r.center;
    canvas.save();
    Path poly(List<Offset> o) => Path()..addPolygon(o, true);
    Path shape;
    var fill = m.base;
    var ink = m.ink;
    var textAt = c;
    switch (game) {
      case 'shogi':
        shape = poly([
          Offset(s * .5, s * .02),
          Offset(s * .82, s * .16),
          Offset(s * .95, s * .97),
          Offset(s * .05, s * .97),
          Offset(s * .18, s * .16),
        ]);
        fill = m.first;
        textAt = Offset(s * .5, s * .58);
      case 'xiangqi':
        shape = Path()..addOval(r.deflate(s * .02));
        fill = m.first;
        ink = m.firstEdge;
      case 'janggi':
        shape = poly([
          for (var i = 0; i < 8; i++)
            c +
                Offset(
                      math.cos(math.pi / 8 + i * math.pi / 4),
                      math.sin(math.pi / 8 + i * math.pi / 4),
                    ) *
                    (s * .5),
        ]);
        fill = m.first;
        ink = m.firstEdge;
      case 'go' || 'gomoku':
        shape = Path()..addOval(r.deflate(s * .02));
        fill = m.first;
        ink = _ivory;
      case 'shatranj':
        shape = poly([
          Offset(s * .06, s * .97),
          Offset(s * .06, s * .06),
          Offset(s * .5, s * .28),
          Offset(s * .94, s * .06),
          Offset(s * .94, s * .97),
        ]);
        fill = m.other;
        ink = m.first;
        textAt = Offset(s * .5, s * .62);
      case 'mangala':
        shape = Path()..addOval(r.deflate(s * .02));
      case 'chess' || 'chessvariants':
        shape = Path()
          ..addRRect(RRect.fromRectAndRadius(r, Radius.circular(s * .16)));
        fill = m.second!;
        ink = m.base;
      default:
        shape = Path()..addOval(r.deflate(s * .02));
        (fill, ink) = switch (game) {
          'morris' || 'hnefatafl' || 'alquerque' => (m.other, _ivory),
          'foxgeese' => (m.first, const Color(0xFFFFFFFF)),
          'konane' => (m.base, _ivory),
          _ => (m.base, m.ink),
        };
    }
    canvas.clipPath(shape);
    canvas.drawRect(r, Paint()..color = fill);
    if (game == 'chess' || game == 'chessvariants') {
      // Two light squares of the board behind the letters.
      final l = Paint()..color = m.base.withAlpha(30);
      canvas.drawRect(Rect.fromLTWH(0, 0, s / 2, s / 2), l);
      canvas.drawRect(Rect.fromLTWH(s / 2, s / 2, s / 2, s / 2), l);
    }
    if (game == 'xiangqi' || game == 'janggi' || game == 'mangala') {
      canvas.drawCircle(
        c,
        s * .41,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * .035
          ..color = ink.withAlpha(170),
      );
    }
    if (game == 'go' || game == 'gomoku') {
      canvas.drawOval(
        r,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-.4, -.55),
            radius: .8,
            colors: [Color(0x55FFFFFF), Color(0x00FFFFFF)],
          ).createShader(r),
      );
    }
    if (game == 'mangala') ink = _ivory;
    final tp = TextPainter(
      text: TextSpan(
        text: letters,
        style: TextStyle(
          fontFamily: 'Unbounded',
          fontFamilyFallback: style.fontFamilyFallback,
          fontWeight: FontWeight.w600,
          fontSize: s * (letters.length > 1 ? .29 : .4),
          color: ink,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, textAt - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
    canvas.restore();
  }
}

/// How many columns and rows the boards of a rule set have, and whether the
/// first player has the dark men.
(int, int) boardSize(String game, String rules) => switch (rules) {
  'capablanca' => (10, 8),
  'go13' => (13, 13),
  'go19' => (19, 19),
  'tablut' => (9, 9),
  'brandubh' => (7, 7),
  _ => switch (game) {
    'go' => (9, 9),
    'shogi' => (9, 9),
    'xiangqi' || 'janggi' => (9, 10),
    'gomoku' => (15, 15),
    'hnefatafl' => (11, 11),
    'intl-draughts' => (10, 10),
    'alquerque' => (5, 5),
    'fanorona' => (9, 5),
    'morris' || 'foxgeese' => (7, 7),
    _ => (8, 8),
  },
};

const _shogiNames = ' 玉飛角金銀桂香歩 龍馬 全圭杏と';

String _kindOf(String game, int type, bool first) => switch (game) {
  'chess' || 'chessvariants' => ' PNBRQKAC'[type],
  'shatranj' => ' pnerfkB'[type],
  'shogi' => _shogiNames[type],
  'xiangqi' => (first ? ' 帥仕相馬車炮兵' : ' 將士象馬車砲卒')[type],
  'janggi' => (first ? ' 楚士象馬車包卒' : ' 漢士象馬車包兵')[type],
  'hnefatafl' => type == 2 ? 'h' : 'o',
  'foxgeese' => first ? 'o' : 'x',
  _ => type == 2 ? 'c' : 'o',
};

/// A position of a game database (bc-db's position code) on its board. The
/// squares that differ from [before] are marked; [onTap] gets the number of
/// a square, row by row from the top left.
class PositionBoard extends StatelessWidget {
  const PositionBoard({
    super.key,
    required this.game,
    required this.rules,
    required this.code,
    this.before,
    this.picked,
    this.targets = const {},
    this.arrows = const [],
    this.onTap,
  });

  /// Moves shown as arrows, (from, to) in squares from the top left, the
  /// best one first; a from below 0 marks the square a piece is put on.
  final List<(int, int)> arrows;

  final String game, rules, code;
  final String? before;
  final int? picked;
  final Set<int> targets;
  final ValueChanged<int>? onTap;

  static double aspectOf(String game, String rules) {
    if (game == 'mangala') return 2.1;
    final (w, h) = boardSize(game, rules);
    final r = _sceneOf(game).rule;
    return r == _Rule.lines || r == _Rule.star ? (w + .3) / (h + .3) : w / h;
  }

  static List<int> _cells(String code, int w) {
    final body = code.split(';').elementAtOrNull(1) ?? '';
    if (body.contains(',')) {
      return [for (final x in body.split(',')) int.tryParse(x) ?? 0];
    }
    final out = <int>[];
    for (final row in body.split('/')) {
      var n = 0;
      for (final c in row.codeUnits) {
        if (c >= 48 && c <= 57) {
          n = n * 10 + c - 48;
          continue;
        }
        out.addAll(List.filled(n, 0));
        n = 0;
        out.add(c >= 97 ? 96 - c : c - 64);
      }
      out.addAll(List.filled(n, 0));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final (w, h) = boardSize(game, rules);
    final cells = _cells(code, w);
    final base = _sceneOf(game);
    final old = before == null ? null : _cells(before!, w);
    // Black begins these, and the attackers and the geese are the first
    // side: their men are the dark (or white) ones of the drawn boards.
    final swap = const {
      'checkers',
      'konane',
      'hnefatafl',
      'foxgeese',
    }.contains(game);
    final pits = game == 'mangala';
    final scene = _Scene(
      rule: base.rule,
      cols: w,
      rows: h,
      material: base.material,
      look: switch (rules) {
        'kingofthehill' => 'chessvariants',
        _ => game == 'chessvariants' ? 'chess' : game,
      },
      marks: [
        if (!pits && old != null && old.length == cells.length)
          for (var i = 0; i < cells.length; i++)
            if (old[i] != cells[i]) ((i % w).toDouble(), (i ~/ w).toDouble()),
      ],
      men: [
        if (!pits)
          for (var i = 0; i < cells.length; i++)
            if (cells[i] != 0)
              _Man(
                _kindOf(game, cells[i].abs(), cells[i] > 0),
                (i % w).toDouble(),
                (i ~/ w).toDouble(),
                (cells[i] > 0) != swap ? 0 : 1,
              ),
      ],
    );
    return AspectRatio(
      aspectRatio: aspectOf(game, rules),
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          final grid = _Grid(scene, Offset.zero & size);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: onTap == null
                ? null
                : (d) {
                    final at = d.localPosition;
                    final x = ((at.dx - grid.x0) / grid.u).round();
                    final y = ((at.dy - grid.y0) / grid.u).round();
                    if (pits) {
                      final pit = x < 0
                          ? 13
                          : x > 5
                          ? 6
                          : y > 0
                          ? x
                          : 12 - x;
                      onTap!(pit);
                    } else if (x >= 0 && x < w && y >= 0 && y < h) {
                      onTap!(y * w + x);
                    }
                  },
            child: CustomPaint(
              foregroundPainter: arrows.isEmpty || pits
                  ? null
                  : _MovesPainter(scene, w, arrows),
              child: RepaintBoundary(
                child: CustomPaint(
                  size: size,
                  painter: _BoardPainter(
                    scene,
                    size.longestSide * .022,
                    false,
                    null,
                  ),
                  foregroundPainter: _OverlayPainter(
                    scene,
                    pits ? cells : const [],
                    pits ? old : null,
                    picked,
                    targets,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The moves an engine thinks of, on a position's board.
class _MovesPainter extends CustomPainter {
  const _MovesPainter(this.scene, this.width, this.moves);

  final _Scene scene;
  final int width;
  final List<(int, int)> moves;

  static const _colour = Color(0xFFE8792B);

  @override
  bool shouldRepaint(_MovesPainter o) => true;

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Grid(scene, Offset.zero & size);
    Offset at(int sq) =>
        g.at((sq % width).toDouble(), (sq ~/ width).toDouble());
    for (var i = moves.length - 1; i >= 0; i--) {
      final (from, to) = moves[i];
      final paint = Paint()..color = _colour.withAlpha(i == 0 ? 235 : 130);
      final b = at(to);
      if (from < 0 || from == to) {
        canvas.drawCircle(
          b,
          g.u * .36,
          paint
            ..style = PaintingStyle.stroke
            ..strokeWidth = g.u * (i == 0 ? .14 : .09),
        );
        continue;
      }
      _drawArrow(canvas, at(from), b, g.u, i == 0, paint);
    }
  }
}

/// What is not wood and men: the chosen square, where it may go, and the
/// stones of the mancala boards with their numbers.
class _OverlayPainter extends CustomPainter {
  _OverlayPainter(this.scene, this.pits, this.old, this.picked, this.targets);

  final _Scene scene;
  final List<int> pits;
  final List<int>? old;
  final int? picked;
  final Set<int> targets;

  @override
  bool shouldRepaint(_OverlayPainter o) => true;

  static (double, double) _pit(int i) => i == 13
      ? (-1, .5)
      : i == 6
      ? (6, .5)
      : i < 6
      ? (i.toDouble(), 1)
      : (12.0 - i, 0);

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Grid(scene, Offset.zero & size);
    final m = scene.material;
    for (var i = 0; i < pits.length; i++) {
      final (x, y) = _pit(i);
      final o = g.at(x, y);
      final store = i == 6 || i == 13;
      final n = pits[i];
      final r = g.u * .085;
      for (var k = 0; k < math.min(n, 40); k++) {
        // Sunflower order: any number lies evenly.
        final a = k * 2.399963, d = math.sqrt(k + .5) * r * 1.5;
        final c =
            o +
            Offset(
              math.cos(a) * math.min(d, g.u * .32),
              math.sin(a) * math.min(d, g.u * .32) * (store ? 2 : 1),
            );
        final fill = i < 7 ? m.first : m.other;
        canvas.drawCircle(
          c.translate(0, r * .3),
          r,
          Paint()..color = const Color(0x55000000),
        );
        canvas.drawCircle(c, r, Paint()..color = fill);
      }
      final changed = old != null && old!.length == pits.length && old![i] != n;
      final tp = TextPainter(
        text: TextSpan(
          text: '$n',
          style: TextStyle(
            fontFamily: 'Onest',
            fontWeight: FontWeight.w700,
            fontSize: g.u * .22,
            color: changed ? const Color(0xFFFFD36B) : const Color(0xFFF6E9D2),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final below = store ? (i == 6 ? 1.08 : -1.08) : (i < 6 ? .56 : -.56);
      tp.paint(canvas, o.translate(-tp.width / 2, g.u * below - tp.height / 2));
      tp.dispose();
    }
    (double, double) place(int i) => pits.isNotEmpty
        ? _pit(i)
        : ((i % scene.cols).toDouble(), (i ~/ scene.cols).toDouble());
    if (picked != null) {
      final (x, y) = place(picked!);
      canvas.drawCircle(
        g.at(x, y),
        g.u * .5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.5, g.u * .07)
          ..color = const Color(0xFFF2B950),
      );
    }
    for (final t in targets) {
      final (x, y) = place(t);
      final c = g.at(x, y);
      canvas.drawCircle(c, g.u * .15, Paint()..color = const Color(0xD9F2B950));
      canvas.drawCircle(
        c,
        g.u * .15,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1, g.u * .03)
          ..color = const Color(0x99241609),
      );
    }
  }
}

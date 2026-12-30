// The position the console talks about: any of the 18 games, from its
// start, from a position typed in, or after moves played on the board.
// bc-db knows the rules; this file asks it and says the position in the
// engine's own protocol.

import 'package:flutter/foundation.dart';

import 'database.dart';
import 'ui/boards.dart' as boards;

class ConsolePosition extends ChangeNotifier {
  ConsolePosition(this.databases);

  final DatabaseModel databases;

  /// The rules played ("chess", "crazyhouse", "go19"...).
  String rules = 'chess';

  /// The position it began from as typed in; null: the game's start.
  String? start;
  final List<String> moves = [];

  /// bc-db's answer: position, code, side, legal...
  Json? now;
  String? before;

  /// bc-db is not there: no board can be shown.
  bool missing = false;
  int _run = 0;

  String get fen => '${now?['position'] ?? ''}';
  String get code => '${now?['code'] ?? ''}';
  int get side => (now?['side'] as num?)?.toInt() ?? 0;
  bool get atStart => start == null && moves.isEmpty;
  bool get over => now?['over'] == true;

  List<Json> get legal => [
    for (final x in now?['legal'] as List? ?? const []) x as Json,
  ];

  Future<bool> _ask() async {
    final run = ++_run;
    try {
      final r = await databases.run([
        'board',
        '--rules',
        rules,
        '--legal',
        if (start != null) ...['--position', start!],
        if (moves.isNotEmpty) ...['--moves', moves.join(' ')],
      ]);
      if (run != _run) return true;
      now = r;
      missing = false;
      notifyListeners();
      return true;
    } catch (x) {
      if ('$x' == 'missing') {
        missing = true;
        now = null;
        notifyListeners();
      }
      return false;
    }
  }

  /// Another game: its first position.
  Future<void> show(String r) async {
    rules = r;
    start = null;
    moves.clear();
    before = null;
    now = null;
    await _ask();
  }

  /// Sets up a position; false when it is not one of this game.
  Future<bool> set(String text) async {
    final (oldStart, oldMoves) = (start, [...moves]);
    start = text.trim();
    moves.clear();
    before = null;
    if (await _ask()) return true;
    start = oldStart;
    moves.addAll(oldMoves);
    return false;
  }

  Future<void> play(String move) async {
    before = code;
    moves.add(move);
    if (!await _ask()) moves.removeLast();
  }

  Future<void> back() async {
    if (moves.isEmpty) return;
    moves.removeLast();
    before = null;
    await _ask();
  }

  Future<void> reset() => show(rules);

  /// What the engine is told before it thinks. Go programs get the moves
  /// one by one, the others the position itself.
  List<String> commands(String protocol) {
    if (protocol == 'gtp') {
      final size = int.tryParse(rules.replaceFirst('go', '')) ?? 19;
      return [
        'boardsize $size',
        'komi 7.5',
        'clear_board',
        for (final (i, m) in moves.indexed)
          'play ${i.isEven ? 'b' : 'w'} ${m.toLowerCase() == 'pass' ? 'pass' : m}',
      ];
    }
    if (protocol == 'hub') return ['pos pos=${hubCode(code)}'];
    if (atStart || now == null) return ['position startpos'];
    return [
      switch (protocol) {
        'usi' => 'position sfen $fen',
        'uciBoard' => 'position code $code',
        _ => 'position fen $fen',
      },
    ];
  }

  /// A position code of international draughts as Scan reads it: the side
  /// and the 50 dark squares.
  static String hubCode(String code) {
    final out = StringBuffer(code.startsWith('0') ? 'W' : 'B');
    final rows = code.split(';')[1].split('/');
    for (final (y, row) in rows.indexed) {
      final cells = <String>[];
      for (final m in RegExp(r'\d+|[A-Za-z]').allMatches(row)) {
        final t = m[0]!;
        final n = int.tryParse(t);
        if (n != null) {
          cells.addAll(List.filled(n, 'e'));
        } else {
          cells.add(switch (t) {
            'A' => 'w',
            'B' => 'W',
            'a' => 'b',
            _ => 'B',
          });
        }
      }
      for (final (x, c) in cells.indexed) {
        if ((x + y).isOdd) out.write(c);
      }
    }
    return '$out';
  }

  /// The legal move an engine means by [token], null when it is none (or
  /// written in a way this does not read).
  Json? find(String token, String protocol) {
    final sq = squares(token, protocol);
    final list = legal;
    if (sq == null) {
      // Mancala: the pit is the move.
      final t = token.toLowerCase();
      return list
          .where((m) => '${m['move']}'.toLowerCase().replaceAll('x', '') == t)
          .firstOrNull;
    }
    final (from, to) = sq;
    final hits = [
      for (final m in list)
        if (m['to'] == to &&
            ((m['from'] as num) < 0 ? from < 0 : m['from'] == from))
          m,
    ];
    if (hits.length < 2) return hits.firstOrNull;
    // A promotion, or the piece dropped.
    final sign = protocol == 'usi'
        ? (token.contains('*') ? token[0] : (token.endsWith('+') ? '+' : ''))
        : RegExp(r'[a-z]$').firstMatch(token)?[0] ?? '';
    final said = [
      for (final m in hits)
        if (sign.isNotEmpty &&
            '${m['move']}'.toLowerCase().contains(sign.toLowerCase()))
          m,
    ];
    if (said.isNotEmpty) return said.first;
    return hits
            .where((m) => !'${m['move']}'.contains(RegExp(r'[=+]')))
            .firstOrNull ??
        hits.first;
  }

  /// The squares of a move as engines write it, counted from the top left;
  /// null when it names none.
  (int, int)? squares(String token, String protocol) {
    final (w, h) = boardSize(rules);
    if (protocol == 'uciBoard') {
      final m = RegExp(r'^(-?\d+)-(\d+)').firstMatch(token);
      return m == null ? null : (int.parse(m[1]!), int.parse(m[2]!));
    }
    if (protocol == 'hub') {
      final n = [
        for (final m in RegExp(r'\d+').allMatches(token)) int.parse(m[0]!),
      ];
      if (n.length < 2) return null;
      int square(int k) {
        final y = (k - 1) ~/ 5;
        return y * 10 + (k - 1) % 5 * 2 + (y.isEven ? 1 : 0);
      }

      return (square(n[0]), square(n[1]));
    }
    if (protocol == 'usi') {
      int at(String t) => (t.codeUnitAt(1) - 97) * w + w - int.parse(t[0]);
      final m = RegExp(r'^(?:([1-9][a-i])|[A-Z]\*)([1-9][a-i])')
          .firstMatch(token);
      if (m == null) return null;
      return (m[1] == null ? -1 : at(m[1]!), at(m[2]!));
    }
    if (protocol == 'gtp') {
      final m = RegExp(r'^([A-HJ-T])(\d{1,2})$')
          .firstMatch(token.toUpperCase());
      if (m == null) return null;
      var x = m[1]!.codeUnitAt(0) - 65;
      if (x > 8) x--;
      return (-1, (h - int.parse(m[2]!)) * w + x);
    }
    // UCI: Pikafish and UCCI count the ranks from 0.
    final low = protocol == 'uciXiangqi' || protocol == 'ucci' ? 0 : 1;
    final m = RegExp(r'^(?:([a-j])(\d{1,2})|[A-Za-z]@)([a-j])(\d{1,2})')
        .firstMatch(token);
    if (m == null) return null;
    int at(String f, String r) =>
        (h - 1 - (int.parse(r) - low)) * w + f.codeUnitAt(0) - 97;
    final to = at(m[3]!, m[4]!);
    if (to < 0 || to >= w * h) return null;
    return (m[1] == null ? -1 : at(m[1]!, m[2]!), to);
  }

  static (int, int) boardSize(String rules) =>
      boards.boardSize(DbGame.gameOf(rules), rules);
}

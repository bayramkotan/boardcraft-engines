// The position of the console in the protocols of the engines, and the
// lists of games to download.

import 'package:boardcraft_engines/console_position.dart';
import 'package:boardcraft_engines/database.dart';
import 'package:boardcraft_engines/engine_protocol.dart';
import 'package:boardcraft_engines/sources.dart';
import 'package:boardcraft_engines/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ConsolePosition at(String rules) =>
      ConsolePosition(DatabaseModel(EngineStore.at('.')))..rules = rules;

  test('moves of every protocol name their squares', () {
    for (final (rules, protocol, token, from, to) in const [
      ('chess', 'uci', 'e2e4', 52, 36),
      ('chess', 'uci', 'e7e8q', 12, 4),
      ('crazyhouse', 'uciFairy', 'N@f3', -1, 45),
      ('capablanca', 'uciFairy', 'j2j4', 69, 49),
      ('xiangqi', 'uciFairy', 'c10e8', 2, 22),
      ('xiangqi', 'uciXiangqi', 'c9e7', 2, 22),
      ('shogi', 'usi', '7g7f', 56, 47),
      ('shogi', 'usi', 'P*5e', -1, 40),
      ('go19', 'gtp', 'Q16', -1, 72),
      ('go9', 'gtp', 'J1', -1, 80),
      ('intl-draughts', 'hub', '32-28', 63, 54),
      ('tr-draughts', 'uciBoard', '16-24', 16, 24),
      ('checkers', 'uciBoard', '28-46x37', 28, 46),
      ('gomoku', 'uciBoard', '-1-142', -1, 142),
    ]) {
      expect(at(rules).squares(token, protocol), (from, to), reason: token);
    }
    expect(at('mangala').squares('5', 'uciMancala'), isNull);
    expect(at('go19').squares('pass', 'gtp'), isNull);
  });

  test('the position is said in the protocol of the engine', () {
    final p = at('shogi')
      ..start = 'x'
      ..now = {'position': 'S w - 2', 'code': 'C', 'side': 1};
    expect(p.commands('usi'), ['position sfen S w - 2']);
    expect(p.commands('uciFairy'), ['position fen S w - 2']);
    expect(p.commands('uciBoard'), ['position code C']);
    expect(at('chess').commands('uci'), ['position startpos']);
    final go = at('go9')..moves.addAll(['E5', 'C3']);
    expect(go.commands('gtp'), [
      'boardsize 9',
      'komi 7.5',
      'clear_board',
      'play b E5',
      'play w C3',
    ]);
    final start = ConsolePosition.hubCode(
      '0;1a1a1a1a1a/a1a1a1a1a1/1a1a1a1a1a/a1a1a1a1a1/10/10/'
      '1A1A1A1A1A/A1A1A1A1A1/1A1A1A1A1A/A1A1A1A1A1;;',
    );
    expect(start, 'W${'b' * 20}${'e' * 10}${'w' * 20}');
  });

  test('Scan writes its lines in another way', () {
    final l = InfoLine.parse(
      'info depth=12 mean-depth=9.1 score=-0.15 nodes=81920 time=0.05 '
      'nps=1.6 pv="32-28 19x23 28x19"',
    )!;
    expect((l.depth, l.cp, l.nodes, l.time), (12, -15, 81920, 50));
    expect(l.pv.first, '32-28');
  });

  test('the files on the page of Lichess', () {
    const page = '''
<table><tr><th>Month</th><th>Size</th><th>Games</th></tr>
<tr><td>2026 - October</td><td class="right">43.1 MB</td><td>324,630</td>
<td><a href="atomic/lichess_db_atomic_rated_2026-10.pgn.zst">.pgn.zst</a> /
<a href="atomic/lichess_db_atomic_rated_2026-10.pgn.zst.torrent">.torrent</a></td></tr>
<tr><td>2026 - November</td><td>45.7 MB</td><td>348,662</td>
<td><a href="/atomic/lichess_db_atomic_rated_2026-11.pgn.zst">.pgn.zst</a></td></tr>
<tr><td>2026 - November</td><td>93.1 MB</td><td>430,893</td>
<td><a href="antichess/lichess_db_antichess_rated_2026-11.pgn.zst">x</a></td></tr>
<tr><td>2020 - January</td><td>629 kB</td><td>952</td>
<td><a href="broadcast/lichess_db_broadcast_2020-01.pgn.zst">x</a></td></tr>
</table>''';
    final files = GameSource.parseLichess(page, 'atomic');
    expect([for (final f in files) f.name], ['2026-11', '2026-10']);
    expect(files.first.games, 348662);
    expect(files.first.bytes, 45700000);
    expect(
      files.last.url,
      'https://database.lichess.org/atomic/'
      'lichess_db_atomic_rated_2026-10.pgn.zst',
    );
    expect(files.last.fileName, 'lichess_db_atomic_rated_2026-10.pgn.zst');
    final b = GameSource.parseLichess(page, 'broadcast').single;
    expect((b.bytes, b.games), (629000, 952));
  });

  test('every place to download from is of a game there is', () {
    for (final s in GameSource.all) {
      final g = DbGame.of(s.game);
      expect(g.id, s.game);
      if (s.rules != null) expect(g.rules, contains(s.rules));
      expect(s.lichess != null || s.files.isNotEmpty, isTrue);
      for (final f in s.files) {
        expect(f.url, matches(r'\.(tgz|tar\.gz|zip|zst)$'));
      }
    }
  });
}

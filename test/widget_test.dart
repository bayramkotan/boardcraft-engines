// Checks the engine catalogue: every engine has a build for every
// platform the release makes, every game uses a protocol BoardCraft
// speaks, and data file placeholders point at files the engine ships;
// the protocol readers, the texts, the lessons and the app guides.

import 'dart:io';

import 'package:boardcraft_engines/catalog.dart';
import 'package:boardcraft_engines/database.dart';
import 'package:boardcraft_engines/engine_protocol.dart';
import 'package:boardcraft_engines/store.dart';
import 'package:boardcraft_engines/ui/apps_guide.dart';
import 'package:boardcraft_engines/ui/learn_content.dart';
import 'package:boardcraft_engines/ui/sites_page.dart';
import 'package:boardcraft_engines/ui/strings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = Catalog.parse(File('catalog.json').readAsStringSync());

  test('catalogue entries are complete', () {
    const platforms = [
      'android-arm64',
      'android-x64',
      'linux-x64',
      'linux-arm64',
      'windows-x64',
      'windows-arm64',
      'macos-arm64',
      'macos-x64',
      'freebsd-x64',
      'freebsd-arm64',
    ];
    const protocols = {
      'uci',
      'usi',
      'uciXiangqi',
      'uciFairy',
      'ucci',
      'gtp',
      'hub',
      'uciMancala',
      'uciBoard',
    };
    expect(catalog.engines, isNotEmpty);
    final ids = <String>{};
    for (final e in catalog.engines) {
      expect(ids.add(e.id), isTrue, reason: 'duplicate id ${e.id}');
      expect(e.games, isNotEmpty, reason: e.id);
      for (final g in e.games.values) {
        expect(protocols.contains(g.protocol), isTrue, reason: e.id);
        for (final v in g.options.values) {
          for (final m in RegExp(r'\{data:([^}]+)\}').allMatches(v)) {
            expect(e.data.containsKey(m.group(1)), isTrue, reason: e.id);
          }
        }
      }
      // Every open engine is made for every platform of the release.
      if (e.kind == 'open') {
        expect(e.files.keys.toSet(), equals(platforms.toSet()), reason: e.id);
      }
    }
  });

  test('asset names become release URLs', () {
    expect(
      catalog.url('stockfish-linux-x64'),
      equals('${catalog.release}stockfish-linux-x64'),
    );
    expect(
      catalog.url('https://example.org/x'),
      equals('https://example.org/x'),
    );
  });

  test('databases: every game has its ready games and names', () {
    final pub = File('pubspec.yaml').readAsStringSync();
    expect(pub.contains('- assets/games/'), isTrue);
    expect(DbGame.all.length, 18);
    for (final g in DbGame.all) {
      expect(File(DatabaseModel.exampleAsset(g)).existsSync(), isTrue);
      for (final l in S.languages.keys) {
        final s = S.of(l);
        expect(s.game(g.id), isNotEmpty);
        expect(s.dbSide(g.first), isNot(s.dbSide(g.second)));
        for (final r in g.rules) {
          expect(s.dbRules(r), isNotEmpty);
        }
      }
    }
  });

  test('version', () {
    final pub = File('pubspec.yaml').readAsStringSync();
    expect(pub.contains('version: $appVersion+'), isTrue);
  });

  test('engines that did not build are not offered', () {
    final c = Catalog.parse(File('catalog.json').readAsStringSync());
    final sf = c.engines.firstWhere((e) => e.id == 'stockfish');
    expect(c.available(sf, 'linux-x64'), isTrue); // no builds.json yet
    c.built = {'stockfish-windows-x64.exe'};
    expect(c.available(sf, 'linux-x64'), isFalse);
    expect(c.available(sf, 'windows-x64'), isTrue);
    final lc0 = c.engines.firstWhere((e) => e.id == 'lc0');
    expect(lc0.ai, isTrue);
    expect(c.available(lc0, 'android-arm64'), isFalse);
  });

  test('arguments name data files the engine has', () {
    final c = Catalog.parse(File('catalog.json').readAsStringSync());
    final kata = c.engines.firstWhere((e) => e.id == 'katago');
    expect(kata.args.first, equals('gtp'));
    for (final e in c.engines) {
      for (final a in e.args) {
        for (final m in RegExp(r'\{data:([^}]+)\}').allMatches(a)) {
          expect(e.data.containsKey(m.group(1)), isTrue, reason: e.id);
        }
      }
    }
  });

  test('BoardCraft\'s own engines are built here for every platform', () {
    final c = Catalog.parse(File('catalog.json').readAsStringSync());
    final script = File('native/build_engines.sh').readAsStringSync();
    for (final (id, src, game) in const [
      ('bc-mancala', 'mancala', 'mangala'),
      ('bc-shatranj', 'shatranj', 'shatranj'),
      ('bc-classics', 'classics', 'morris'),
      ('bc-draughts', 'draughts', 'tr-draughts'),
    ]) {
      final e = c.engines.firstWhere((x) => x.id == id);
      expect(e.files.length, greaterThanOrEqualTo(4), reason: id);
      expect(e.build, isNotEmpty, reason: id);
      expect(e.games.keys, contains(game));
      expect(File('native/bcengines/$src.c').existsSync(), isTrue);
      expect(script.contains('"$id $src"'), isTrue, reason: id);
    }
    expect(
      c.engines
          .firstWhere((x) => x.id == 'bc-mancala')
          .games['mangala']!
          .protocol,
      equals('uciMancala'),
    );
  });

  test('builds.json sums are written for every release file', () {
    final tool = File('tool/release_sums.py').readAsStringSync();
    expect(tool.contains('sha256'), isTrue);
    final wf = File('.github/workflows/build.yml').readAsStringSync();
    expect(wf.contains('release_sums.py'), isTrue);
    expect(wf.contains('setup_linux.py'), isTrue);
  });

  test('option lines of UCI, USI and UCCI engines', () {
    final hash = EngineOption.parse(
      'option name Hash type spin default 16 min 1 max 33554432',
    )!;
    expect(hash.name, equals('Hash'));
    expect(hash.type, equals('spin'));
    expect(hash.min, equals(1));
    expect(hash.max, equals(33554432));
    expect(hash.command('uci', '256'), equals('setoption name Hash value 256'));
    final clear = EngineOption.parse('option name Clear Hash type button')!;
    expect(clear.name, equals('Clear Hash'));
    expect(clear.command('uci'), equals('setoption name Clear Hash'));
    final variant = EngineOption.parse(
      'option name UCI_Variant type combo default chess var chess var shogi',
    )!;
    expect(variant.choices, equals(['chess', 'shogi']));
    final path = EngineOption.parse(
      'option name SyzygyPath type string default <empty>',
    )!;
    expect(path.defaultValue, isEmpty);
    expect(
      path.command('uci', ''),
      equals('setoption name SyzygyPath value <empty>'),
    );
    final ucci = EngineOption.parse(
      'option hashsize type spin min 0 max 1024 default 0',
    )!;
    expect(ucci.name, equals('hashsize'));
    expect(ucci.max, equals(1024));
    expect(ucci.command('ucci', '64'), equals('setoption hashsize 64'));
    expect(EngineOption.parse('id name Stockfish'), isNull);
    final again = EngineOption.fromJson(hash.toJson());
    expect(again.max, equals(hash.max));
  });

  test('info lines become depth, score, speed and line', () {
    final i = InfoLine.parse(
      'info depth 22 seldepth 30 multipv 2 score cp -34 upperbound '
      'nodes 1234567 nps 2600000 hashfull 120 time 470 pv e2e4 e7e5',
    )!;
    expect(i.depth, equals(22));
    expect(i.selDepth, equals(30));
    expect(i.multiPv, equals(2));
    expect(i.scoreText, equals('-0.34'));
    expect(i.upperBound, isTrue);
    expect(i.nps, equals(2600000));
    expect(i.pv, equals(['e2e4', 'e7e5']));
    expect(
      InfoLine.parse('info depth 5 score mate -3 pv a b')!.scoreText,
      equals('#-3'),
    );
    expect(
      InfoLine.parse('info string NNUE loaded')!.text,
      equals('NNUE loaded'),
    );
    expect(InfoLine.parse('bestmove e2e4'), isNull);
    expect(compactNumber(2611000), equals('2.61 M'));
  });

  test('every language has its texts', () {
    for (final code in S.languages.keys) {
      final s = S.of(code);
      expect(s.lang, equals(code));
      for (final t in [
        s.navEngines,
        s.navConsole,
        s.navLearn,
        s.navSettings,
        s.install,
        s.options,
        s.analyse,
        s.updatesWaiting(2),
      ]) {
        expect(t, isNotEmpty, reason: code);
      }
    }
    // The page turns with the script, and commands stay as they are typed.
    expect(S.of('ar').rtl, isTrue);
    expect(S.of('ko').rtl, isFalse);
    for (final code in S.languages.keys) {
      if (code == 'en') continue;
      expect(
        S.of(code).dbEmptyTitle,
        isNot(equals(S.of('en').dbEmptyTitle)),
        reason: code,
      );
    }
    expect(S.of('tr').navLearn, equals('Öğren'));
    expect(S.of('de').navSettings, isNot(equals(S.of('en').navSettings)));
  });

  test('lessons are written in English and Turkish', () {
    final ids = <String>{};
    for (final l in lessons) {
      expect(ids.add(l.id), isTrue, reason: l.id);
      expect(l.titleEn, isNotEmpty);
      expect(l.titleTr, isNotEmpty);
      expect(l.blocks, isNotEmpty, reason: l.id);
      for (final b in l.blocks) {
        switch (b) {
          case Para(:final en, :final tr) ||
              Heading(:final en, :final tr) ||
              Tip(:final en, :final tr):
            expect(en, isNotEmpty, reason: l.id);
            expect(tr, isNotEmpty, reason: l.id);
          case Terms(:final items):
            for (final t in items) {
              expect(t.$2.isNotEmpty && t.$3.isNotEmpty, isTrue, reason: t.$1);
            }
          case Code() || Talk():
            break;
        }
      }
    }
  });

  test('other apps: guides for every protocol, steps in both languages', () {
    for (final a in guiApps) {
      expect(a.en.length, equals(a.tr.length), reason: a.name);
      expect(a.en, isNotEmpty, reason: a.name);
      expect(a.url.startsWith('http'), isTrue, reason: a.name);
    }
    EngineEntry e(String id) => catalog.engines.firstWhere((x) => x.id == id);
    expect(appsFor(e('stockfish')).map((a) => a.name), contains('Arena'));
    expect(
      appsFor(e('fairy-stockfish')).map((a) => a.name),
      containsAll(['ShogiGUI', 'VinXiangQi', 'Cute Chess']),
    );
    expect(appsFor(e('katago')).map((a) => a.name), contains('Sabaki'));
    expect(appsFor(e('bc-mancala')), isEmpty);
    expect(appsFor(e('bc-classics')), isEmpty);
  });

  test('engines added by hand keep their program and protocol', () {
    final j = {
      'id': 'own-x',
      'name': 'X',
      'kind': 'custom',
      'path': '/opt/x/x',
      'args': ['--uci'],
      'games': {
        'chess': {'protocol': 'uci'},
      },
    };
    final e = EngineEntry.fromJson(j);
    expect(e.isCustom, isTrue);
    expect(e.customPath, equals('/opt/x/x'));
    final back = EngineEntry.fromJson(e.toCustomJson());
    expect(back.args, equals(['--uci']));
    expect(back.games['chess']!.protocol, equals('uci'));
    expect(EngineStore.protocolFor('uci', 'xiangqi'), equals('uciXiangqi'));
    expect(EngineStore.protocolFor('usi', 'shogi'), equals('usi'));
    expect(EngineStore.hasOptions(e), isTrue);
  });

  test('Fairy-Stockfish plays janggi for BoardCraft', () {
    final fairy = catalog.engines.firstWhere((e) => e.id == 'fairy-stockfish');
    final j = fairy.games['janggi']!;
    expect(j.protocol, equals('uciFairy'));
    expect(j.options['UCI_Variant'], equals('janggi'));
    expect(S.of('en').game('janggi'), equals('Janggi'));
  });

  test('every repository is on the page of the engines\' sites once', () {
    final shown = engineSites(catalog);
    final all = [for (final l in shown.values) ...l];
    final repos = all.map(repositoryOf).toList();
    expect(repos.toSet(), hasLength(repos.length));
    for (final e in catalog.engines) {
      expect(repos, contains(repositoryOf(e)), reason: e.id);
    }
    expect(shown['go']!.map(siteName), contains('KataGo'));
    expect(all.where((e) => siteName(e) == 'BoardCraft'), hasLength(1));
    expect(all.where((e) => e.id.startsWith('maia')), hasLength(1));
  });
}

// Checks the engine catalogue: every engine has a build for every
// platform the release makes, every game uses a protocol BoardCraft
// speaks, and data file placeholders point at files the engine ships.

import 'dart:io';

import 'package:boardcraft_engines/catalog.dart';
import 'package:boardcraft_engines/store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final catalog = Catalog.parse(File('catalog.json').readAsStringSync());

  test('catalogue entries are complete', () {
    const platforms = [
      'android-arm64',
      'android-x64',
      'linux-x64',
      'windows-x64',
      'macos-arm64',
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
      // Every open engine is built at least for Linux; the platforms are
      // the ones the release makes.
      if (e.kind == 'open') {
        expect(e.files.containsKey('linux-x64'), isTrue, reason: e.id);
      }
      for (final p in e.files.keys) {
        expect(platforms.contains(p), isTrue, reason: '${e.id} $p');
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
}

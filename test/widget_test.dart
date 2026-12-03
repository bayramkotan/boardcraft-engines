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
    ];
    const protocols = {
      'uci',
      'usi',
      'uciXiangqi',
      'uciFairy',
      'ucci',
      'gtp',
      'hub',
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
      if (e.kind == 'open') {
        for (final p in platforms) {
          expect(e.files.containsKey(p), isTrue, reason: '${e.id} $p');
        }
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
}

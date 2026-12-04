// The engine catalogue: every engine the app can install, the games it
// plays and where its files come from. A copy ships with the app; a newer
// one is fetched from the repository, so engines can be added without a
// new app version.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// How BoardCraft talks to an engine in one game.
class GameUse {
  /// BoardCraft protocol id: uci (chess), usi, uciXiangqi, uciFairy,
  /// uciMancala, uciBoard, ucci, gtp, hub.
  final String protocol;

  /// Options set before the first search; '{data:NAME}' stands for the
  /// path of one of the engine's data files.
  final Map<String, String> options;

  const GameUse(this.protocol, [this.options = const {}]);

  factory GameUse.fromJson(Map<String, dynamic> j) =>
      GameUse(j['protocol'] as String, {
        for (final e in ((j['options'] as Map?) ?? const {}).entries)
          '${e.key}': '${e.value}',
      });
}

class EngineEntry {
  final String id;
  final String name;
  final String author;
  final String license;

  /// open (we build and host it), free (closed, from its author's site)
  /// or other.
  final String kind;
  final String homepage;
  final String source;
  final String aboutTr;
  final String aboutEn;
  final Map<String, GameUse> games;

  /// Platform key -> asset name in our release, or a full URL.
  final Map<String, String> files;

  /// Data file name -> asset name or URL (networks and the like).
  final Map<String, String> data;

  /// A neural network that learned by itself (Lc0, Maia, KataGo...).
  final bool ai;

  /// Command line arguments; '{data:NAME}' stands for a data file's path
  /// (KataGo: gtp -model {data:model} -config {data:cfg}).
  final List<String> args;

  /// Build stamp of the hosted program ("1.0"); when the catalogue's
  /// stamp differs from the installed one, the engine can be updated.
  final String build;

  /// The program of an engine added by hand (kind 'custom').
  final String customPath;

  const EngineEntry({
    required this.id,
    required this.name,
    required this.author,
    required this.license,
    required this.kind,
    required this.homepage,
    required this.source,
    required this.aboutTr,
    required this.aboutEn,
    required this.games,
    required this.files,
    required this.data,
    this.ai = false,
    this.args = const [],
    this.build = '',
    this.customPath = '',
  });

  /// Added by hand from this computer, not from the catalogue.
  bool get isCustom => kind == 'custom';

  /// How an engine added by hand is kept (custom_engines.json).
  Map<String, Object> toCustomJson() => {
    'id': id,
    'name': name,
    'kind': 'custom',
    'path': customPath,
    'args': args,
    'games': {
      for (final g in games.entries) g.key: {'protocol': g.value.protocol},
    },
  };

  factory EngineEntry.fromJson(Map<String, dynamic> j) {
    Map<String, String> strings(Object? m) => {
      for (final e in ((m as Map?) ?? const {}).entries)
        '${e.key}': '${e.value}',
    };
    return EngineEntry(
      id: j['id'] as String,
      name: j['name'] as String,
      author: (j['author'] as String?) ?? '',
      license: (j['license'] as String?) ?? '',
      kind: (j['kind'] as String?) ?? 'open',
      homepage: (j['homepage'] as String?) ?? '',
      source: (j['source'] as String?) ?? '',
      aboutTr: (j['about_tr'] as String?) ?? '',
      aboutEn: (j['about_en'] as String?) ?? '',
      games: {
        for (final e in ((j['games'] as Map?) ?? const {}).entries)
          '${e.key}': GameUse.fromJson(
            (e.value as Map).cast<String, dynamic>(),
          ),
      },
      files: strings(j['files']),
      data: strings(j['data']),
      ai: j['ai'] == true,
      args: [for (final a in (j['args'] as List?) ?? const []) '$a'],
      build: (j['build'] as String?) ?? '',
      customPath: (j['path'] as String?) ?? '',
    );
  }

  String about(bool tr) => tr ? aboutTr : aboutEn;

  /// Whether the engine has a build for [platform].
  bool supports(String platform) => files.containsKey(platform);
}

class Catalog {
  final int version;

  /// Base URL of our release assets.
  final String release;
  final List<EngineEntry> engines;

  Catalog(this.version, this.release, this.engines);

  /// Files the latest release really has (its builds.json); null until
  /// read. An engine whose program did not build there is not offered.
  Set<String>? built;

  /// SHA-256 of the release files (builds.json), to check downloads.
  Map<String, String> sha256 = const {};

  /// Whether [e] can be installed on [platform].
  bool available(EngineEntry e, String platform) {
    final asset = e.files[platform];
    if (asset == null) return false;
    if (asset.startsWith('http://') || asset.startsWith('https://')) {
      return true;
    }
    final b = built;
    return b == null || b.contains(asset);
  }

  /// Reads builds.json of the latest release (silently offline).
  Future<void> loadBuilds() async {
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse('${release}builds.json'));
      final resp = await req.close();
      if (resp.statusCode == 200) {
        final j = jsonDecode(
          await resp.transform(const Utf8Decoder(allowMalformed: true)).join(),
        );
        if (j is Map && j['files'] is List) {
          built = {for (final f in j['files'] as List) '$f'};
        }
        if (j is Map && j['sha256'] is Map) {
          sha256 = {
            for (final e in (j['sha256'] as Map).entries)
              '${e.key}': '${e.value}'.toLowerCase(),
          };
        }
      } else {
        await resp.drain<void>();
      }
      client.close();
    } catch (_) {}
  }

  factory Catalog.parse(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    return Catalog(
      (j['version'] as num?)?.toInt() ?? 0,
      j['release'] as String,
      [
        for (final e in (j['engines'] as List))
          EngineEntry.fromJson((e as Map).cast<String, dynamic>()),
      ],
    );
  }

  /// Full URL of an asset name or URL.
  String url(String asset) =>
      asset.startsWith('http://') || asset.startsWith('https://')
      ? asset
      : '$release$asset';

  static const String remoteUrl =
      'https://raw.githubusercontent.com/bayramkotan/boardcraft-engines/main/catalog.json';

  /// The catalogue shipped with the app.
  static Future<Catalog> bundled() async =>
      Catalog.parse(await rootBundle.loadString('catalog.json'));

  /// The copy fetched last time when it is newer than [current] (no
  /// network).
  static Catalog cached(File cache, Catalog current) {
    try {
      if (cache.existsSync()) {
        final c = Catalog.parse(cache.readAsStringSync());
        if (c.version > current.version) return c;
      }
    } catch (_) {}
    return current;
  }

  /// The newest catalogue: the copy fetched last time, then the one in
  /// the repository; [cache] keeps it for offline starts.
  static Future<Catalog> refresh(File cache, Catalog current) async {
    var best = current;
    try {
      if (cache.existsSync()) {
        final c = Catalog.parse(cache.readAsStringSync());
        if (c.version >= best.version) best = c;
      }
    } catch (_) {}
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(remoteUrl));
      final resp = await req.close();
      if (resp.statusCode == 200) {
        final text = await resp
            .transform(const Utf8Decoder(allowMalformed: true))
            .join();
        final c = Catalog.parse(text);
        if (c.version >= best.version) {
          best = c;
          cache.writeAsStringSync(text);
        }
      } else {
        await resp.drain<void>();
      }
      client.close();
    } catch (_) {
      // Offline: keep what we have.
    }
    return best;
  }
}

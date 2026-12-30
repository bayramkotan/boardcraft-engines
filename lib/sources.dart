// Places with games under a clear licence, and the files to take from
// them straight into a database: the monthly files of Lichess (read from
// its page, so the newest month is there), and collections of old go
// games.

import 'dart:convert';
import 'dart:io';

/// A file of games to download.
class GameFile {
  const GameFile(this.name, this.url, {this.size = '', this.games});

  /// Part of the name of the database made from it: "2026-11", "Shusaku".
  final String name;
  final String url;

  /// As the page writes it ("45.7 MB"); empty when it says nothing.
  final String size;
  final int? games;

  /// The size in bytes, null when not known.
  int? get bytes {
    final m = RegExp(r'([\d.]+)\s*([kKMGT]?)B').firstMatch(size);
    if (m == null) return null;
    final n = double.tryParse(m[1]!);
    if (n == null) return null;
    const unit = {'': 1, 'K': 1e3, 'M': 1e6, 'G': 1e9, 'T': 1e12};
    return (n * unit[m[2]!.toUpperCase()]!).round();
  }

  /// The file's own name, so that bc-db sees what it is.
  String get fileName => Uri.parse(url).pathSegments.last;
}

class GameSource {
  const GameSource(
    this.game,
    this.name,
    this.licence,
    this.page, {
    this.lichess,
    this.rules,
    this.files = const [],
  });

  final String game, name, licence, page;

  /// The rules of its games when the game has several.
  final String? rules;

  /// The folder of its files on database.lichess.org.
  final String? lichess;
  final List<GameFile> files;

  static const _lichess = 'https://database.lichess.org/';
  static const _brouwer = 'https://homepages.cwi.nl/~aeb/go/games/';

  static final List<GameSource> all = [
    const GameSource(
      'chess',
      'Lichess broadcasts',
      'CC BY-SA 4.0',
      '$_lichess#broadcasts',
      lichess: 'broadcast',
    ),
    const GameSource(
      'chess',
      'Lichess',
      'CC0',
      '$_lichess#standard_games',
      lichess: 'standard',
    ),
    for (final (rules, folder) in [
      ('chess960', 'chess960'),
      ('crazyhouse', 'crazyhouse'),
      ('3check', 'threeCheck'),
      ('kingofthehill', 'kingOfTheHill'),
      ('atomic', 'atomic'),
      ('antichess', 'antichess'),
      ('horde', 'horde'),
      ('racingkings', 'racingKings'),
    ])
      GameSource(
        'chessvariants',
        'Lichess',
        'CC0',
        '$_lichess#variants',
        lichess: folder,
        rules: rules,
      ),
    const GameSource(
      'go',
      'Andries Brouwer',
      'Public domain',
      _brouwer,
      files: [
        GameFile('Dosaku', '${_brouwer}dosaku.tgz', games: 153),
        GameFile('Jowa', '${_brouwer}jowa.tgz', games: 293),
        GameFile('Shusaku', '${_brouwer}shusaku.tgz', games: 470),
        GameFile('Shusai', '${_brouwer}shusai.tgz', games: 700),
        GameFile('Go Seigen', '${_brouwer}go_seigen.tgz', games: 800),
        GameFile(
          'Go games',
          '${_brouwer}games.tgz',
          size: '47 MB',
          games: 90000,
        ),
      ],
    ),
    const GameSource(
      'go',
      "Joe's Go Database",
      'Public domain',
      'https://pjreddie.com/projects/jgdb/',
      files: [
        GameFile(
          'JGDB',
          'https://data.pjreddie.com/files/jgdb.tar.gz',
          size: '194 MB',
          games: 535721,
        ),
      ],
    ),
  ];

  /// What there is to take, the newest month first.
  Future<List<GameFile>> list() async {
    final folder = lichess;
    if (folder == null) return files;
    return parseLichess(await _page(), folder);
  }

  static String? _kept;
  static DateTime _keptAt = DateTime(2000);

  /// The page is large: it is read once for all its folders.
  static Future<String> _page() async {
    final kept = _kept;
    if (kept != null && DateTime.now().difference(_keptAt).inMinutes < 30) {
      return kept;
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final req = await client.getUrl(Uri.parse(_lichess));
      final resp = await req.close().timeout(const Duration(seconds: 30));
      if (resp.statusCode != 200) {
        throw HttpException('HTTP ${resp.statusCode}');
      }
      final text = await resp
          .cast<List<int>>()
          .transform(const Utf8Decoder(allowMalformed: true))
          .join()
          .timeout(const Duration(seconds: 60));
      _keptAt = DateTime.now();
      return _kept = text;
    } finally {
      client.close(force: true);
    }
  }

  /// The files of [folder] in the page of database.lichess.org: a row of a
  /// table says the month, the size, the number of games and the address.
  static List<GameFile> parseLichess(String html, String folder) {
    final link = RegExp(
      '''href=["']?((?:https://database\\.lichess\\.org)?/?$folder/'''
      '''lichess_db_[A-Za-z0-9_]+_(\\d{4}-\\d{2})\\.pgn\\.zst)["'\\s>]''',
    );
    final out = <String, GameFile>{};
    for (final row in html.split(RegExp('<tr[ >]')).skip(1)) {
      final m = link.firstMatch(row);
      if (m == null) continue;
      final text = row.replaceAll(RegExp('<[^>]*>'), ' ');
      final size = RegExp(r'([\d.,]+)\s?([kKMGT]?B)\b').firstMatch(text);
      final after = size == null ? '' : text.substring(size.end);
      final games = RegExp(r'\d[\d,]*').firstMatch(after)?[0];
      out[m[2]!] = GameFile(
        m[2]!,
        Uri.parse(_lichess).resolve(m[1]!).toString(),
        size: size == null
            ? ''
            : '${size[1]!.replaceAll(',', '')} ${size[2]!.toUpperCase()}',
        games: games == null ? null : int.tryParse(games.replaceAll(',', '')),
      );
    }
    return out.values.toList()..sort((a, b) => b.name.compareTo(a.name));
  }
}

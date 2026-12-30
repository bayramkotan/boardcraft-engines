// The game databases: bc-db (db/ in the repository), which comes with this
// app, does the work; this file starts it and talks to it. One question a
// line goes in, as JSON, and one answer a line comes back
// (`bc-db serve`). Imports run in a second bc-db, so the pages stay
// usable while a long one goes on.
//
// The program: beside the app on computers, among the app's own libraries
// on Android (libbcdb.so: the only place an app always may run programs
// from). The databases: <app folder>/databases/*.bcdb.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sources.dart';
import 'store.dart';

/// bc-db's answer when it could not do what was asked.
class DbError implements Exception {
  DbError(this.message);

  final String message;

  @override
  String toString() => message;
}

typedef Json = Map<String, dynamic>;

/// One running bc-db.
class DbSession {
  DbSession(this.program, this.dir);

  final String program, dir;

  Process? _process;
  int _next = 1;
  final Map<int, Completer<Json>> _waiting = {};
  final Map<int, void Function(Json)> _progress = {};

  Future<void> _start() async {
    if (_process != null) return;
    final p = await Process.start(program, ['serve', '--dir', dir]);
    _process = p;
    p.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(_line, onError: (Object _) {});
    p.stderr.listen((_) {}, onError: (Object _) {});
    unawaited(p.stdin.done.then((_) {}, onError: (Object _) {}));
    unawaited(
      p.exitCode.then((_) {
        if (_process == p) _process = null;
        final left = [..._waiting.values];
        _waiting.clear();
        _progress.clear();
        for (final c in left) {
          c.completeError(DbError('stopped'));
        }
      }),
    );
  }

  void _line(String line) {
    final Object? j;
    try {
      j = jsonDecode(line);
    } catch (_) {
      return;
    }
    if (j is! Json) return;
    final id = j['id'];
    if (j['progress'] is Json) {
      _progress[id]?.call(j['progress'] as Json);
      return;
    }
    _progress.remove(id);
    final c = _waiting.remove(id);
    if (c == null) return;
    if (j['ok'] == true && j['result'] is Json) {
      c.complete(j['result'] as Json);
    } else {
      c.completeError(DbError('${j['error'] ?? '?'}'));
    }
  }

  /// Runs one bc-db command.
  Future<Json> run(List<String> args, {void Function(Json)? progress}) async {
    await _start();
    final id = _next++;
    final c = Completer<Json>();
    _waiting[id] = c;
    if (progress != null) _progress[id] = progress;
    _process!.stdin.writeln(jsonEncode({'id': id, 'args': args}));
    return c.future;
  }

  void stop() => _process?.kill();
}

/// A database in the list.
class GameDatabase {
  GameDatabase(Json j)
    : name = '${j['name']}',
      title = '${j['title'] ?? j['name']}',
      game = '${j['game'] ?? ''}',
      rules = '${j['rules'] ?? ''}',
      games = (j['games'] as num?)?.toInt() ?? 0,
      bytes = (j['bytes'] as num?)?.toInt() ?? 0,
      path = '${j['path']}',
      complete = j['complete'] == true,
      error = j['error'] as String?;

  /// The rules most of its games are played by.
  final String rules;

  final String name, title, game, path;
  final int games, bytes;
  final bool complete;
  final String? error;
}

/// A line of a list of games.
class GameLine {
  GameLine(Json j)
    : id = (j['id'] as num).toInt(),
      rules = '${j['rules']}',
      first = '${j['first'] ?? ''}',
      second = '${j['second'] ?? ''}',
      firstElo = (j['firstElo'] as num?)?.toInt() ?? 0,
      secondElo = (j['secondElo'] as num?)?.toInt() ?? 0,
      event = '${j['event'] ?? ''}',
      date = '${j['date'] ?? ''}',
      result = '${j['result'] ?? '*'}',
      eco = '${j['eco'] ?? ''}',
      opening = '${j['opening'] ?? ''}',
      plies = (j['plies'] as num?)?.toInt() ?? 0,
      notes = j['notes'] == true;

  final int id, firstElo, secondElo, plies;
  final String rules, first, second, event, date, result, eco, opening;
  final bool notes;
}

/// A game of the 18, as bc-db knows it.
class DbGame {
  const DbGame(this.id, this.first, this.second, this.ext, this.rules);

  final String id, first, second, ext;
  final List<String> rules;

  static const List<DbGame> all = [
    DbGame('chess', 'White', 'Black', 'pgn', ['chess']),
    DbGame('chessvariants', 'White', 'Black', 'pgn', [
      'chess960',
      'capablanca',
      'crazyhouse',
      '3check',
      'kingofthehill',
      'atomic',
      'antichess',
      'horde',
      'racingkings',
    ]),
    DbGame('shogi', 'Sente', 'Gote', 'kif', ['shogi']),
    DbGame('xiangqi', 'Red', 'Black', 'pgn', ['xiangqi']),
    DbGame('janggi', 'Cho', 'Han', 'pgn', ['janggi']),
    DbGame('go', 'Black', 'White', 'sgf', ['go19', 'go13', 'go9']),
    DbGame('gomoku', 'Black', 'White', 'pgn', ['gomoku', 'gomokustd']),
    DbGame('shatranj', 'White', 'Black', 'pgn', [
      'shatranj',
      'makruk',
      'chaturanga',
    ]),
    DbGame('tr-draughts', 'White', 'Black', 'pdn', ['tr-draughts']),
    DbGame('checkers', 'Black', 'White', 'pdn', ['checkers']),
    DbGame('intl-draughts', 'White', 'Black', 'pdn', ['intl-draughts']),
    DbGame('mangala', 'First', 'Second', 'pgn', ['mangala', 'kalah', 'oware']),
    DbGame('morris', 'White', 'Black', 'pgn', ['morris']),
    DbGame('hnefatafl', 'Attackers', 'Defenders', 'pgn', [
      'hnefatafl',
      'tablut',
      'brandubh',
    ]),
    DbGame('alquerque', 'White', 'Black', 'pgn', ['alquerque']),
    DbGame('fanorona', 'White', 'Black', 'pgn', ['fanorona']),
    DbGame('foxgeese', 'Geese', 'Fox', 'pgn', ['foxgeese', 'foxgeese17']),
    DbGame('konane', 'Black', 'White', 'pgn', ['konane']),
  ];

  /// The game some rules belong to.
  static String gameOf(String rules) => all
      .firstWhere((g) => g.rules.contains(rules), orElse: () => all.first)
      .id;

  static DbGame of(String id) =>
      all.firstWhere((g) => g.id == id, orElse: () => all.first);
}

/// A running import.
class DbImport {
  DbImport(this.name, this.isNew, this._session);

  final String name;
  final bool isNew;
  final DbSession _session;
  int read = 0;
  double seconds = 0;
  bool cancelled = false;

  void cancel() {
    cancelled = true;
    _session.stop();
  }
}

/// A file of games on its way from the internet.
class DbDownload {
  DbDownload(this.title);

  final String title;
  int got = 0;
  int? size;
  bool cancelled = false;
}

/// What the databases pages share.
class DatabaseModel extends ChangeNotifier {
  DatabaseModel(this.store);

  final EngineStore store;

  List<GameDatabase>? list;
  DbSession? _session;

  /// Why there is nothing to show; 'missing' when bc-db is not there.
  String? problem;

  /// The import that is running and the last one's report.
  DbImport? running;

  DbDownload? downloading;

  /// Downloads or imports: one thing at a time.
  bool get busy => running != null || downloading != null;

  /// Database -> how often it was changed (pages read again when it is).
  final Map<String, int> changes = {};

  static const _channel = MethodChannel('boardcraft_engines/host');

  Directory get dir =>
      Directory('${store.root.path}${Platform.pathSeparator}databases');

  Future<String?> _program() async {
    final own = Platform.environment['BC_DB'];
    if (own != null && own.isNotEmpty) return own;
    if (Platform.isAndroid) {
      try {
        final d = await _channel.invokeMethod<String>('libraryDir');
        if (d != null && File('$d/libbcdb.so').existsSync()) {
          return '$d/libbcdb.so';
        }
      } catch (_) {}
      return null;
    }
    final exe = Platform.isWindows ? 'bc-db.exe' : 'bc-db';
    final here = File(Platform.resolvedExecutable).parent.path;
    final sep = Platform.pathSeparator;
    for (final p in [
      '$here$sep$exe',
      // Installed by itself (cargo, npm or by hand).
      for (final d in (Platform.environment['PATH'] ?? '').split(
        Platform.isWindows ? ';' : ':',
      ))
        if (d.isNotEmpty) '$d$sep$exe',
    ]) {
      if (File(p).existsSync()) return p;
    }
    return null;
  }

  /// Android: asks to write to the Download folder.
  Future<bool> mayExport() async {
    if (!Platform.isAndroid) return true;
    try {
      return await _channel.invokeMethod<bool>('storage') ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<DbSession> _open() async {
    final s = _session;
    if (s != null) return s;
    final p = await _program();
    if (p == null) throw DbError('missing');
    dir.createSync(recursive: true);
    return _session = DbSession(p, dir.path);
  }

  Future<Json> run(List<String> args) async {
    try {
      return await (await _open()).run(args);
    } on ProcessException catch (x) {
      throw DbError(x.message);
    }
  }

  Future<void> load() async {
    try {
      final j = await run(['list']);
      list = [for (final x in j['databases'] as List) GameDatabase(x as Json)];
      problem = null;
    } catch (x) {
      problem = '$x';
    }
    notifyListeners();
  }

  GameDatabase? byName(String name) =>
      list?.where((d) => d.name == name).firstOrNull;

  /// Reads the list again after [name] was changed.
  Future<void> changed(String name) async {
    changes[name] = (changes[name] ?? 0) + 1;
    await load();
  }

  /// A free file name for a database called [title].
  String freeName(String title) {
    final slug = title
        .trim()
        .replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final base = slug.isEmpty ? 'games' : slug;
    var name = base;
    for (var n = 2; byName(name) != null; n++) {
      name = '$base-$n';
    }
    return name;
  }

  Future<void> create(String title, String game) async {
    final name = freeName(title);
    await run(['create', name, '--game', game, '--title', title]);
    await changed(name);
  }

  /// Imports [files] into [name] (made with [title] when it is new). The
  /// report, or null when it was cancelled.
  Future<Json?> import(
    String name,
    List<String> files, {
    String? title,
    String? game,
    bool noDoubles = true,
  }) async {
    if (running != null) throw DbError('busy');
    final session = await _open();
    final own = DbSession(session.program, session.dir);
    final isNew = byName(name) == null;
    final job = running = DbImport(name, isNew, own);
    notifyListeners();
    try {
      final r = await own.run(
        [
          'import',
          name,
          ...files,
          if (title != null) ...['--title', title],
          if (game != null) ...['--game', game],
          if (noDoubles) '--no-doubles',
        ],
        progress: (p) {
          job.read = (p['read'] as num?)?.toInt() ?? 0;
          job.seconds = (p['seconds'] as num?)?.toDouble() ?? 0;
          notifyListeners();
        },
      );
      return r;
    } on DbError {
      if (!job.cancelled) rethrow;
      // Nothing of a stopped import stays; a database made for it goes.
      if (isNew) {
        try {
          await run(['remove', name, '--yes']);
        } catch (_) {}
      }
      return null;
    } finally {
      running = null;
      own.stop();
      await changed(name);
    }
  }

  /// Downloads a file of [source] and imports it into a new database; the
  /// report of the import, null when it was cancelled.
  Future<Json?> download(GameSource source, GameFile file, String title) async {
    if (busy) throw DbError('busy');
    final job = downloading = DbDownload(title);
    notifyListeners();
    dir.createSync(recursive: true);
    final to = File('${dir.path}${Platform.pathSeparator}tmp-${file.fileName}');
    try {
      var last = DateTime.now();
      try {
        await store.fetch(file.url, to, (got, size) {
          job.got = got;
          job.size = size ?? file.bytes;
          final now = DateTime.now();
          if (now.difference(last).inMilliseconds > 200) {
            last = now;
            notifyListeners();
          }
        }, () => job.cancelled);
      } on DownloadCancelled {
        return null;
      } finally {
        downloading = null;
        notifyListeners();
      }
      return await import(
        freeName(title),
        [to.path],
        title: title,
        game: source.game,
      );
    } finally {
      try {
        if (to.existsSync()) to.deleteSync();
      } catch (_) {}
    }
  }

  /// The games that come with the app: our engines against themselves.
  static String exampleAsset(DbGame g) => 'assets/games/${g.id}.${g.ext}.gz';

  /// Name of the example database of [game].
  static String exampleName(String game) => 'bc-$game';

  Future<void> addExample(DbGame g, String title) async {
    final data = await rootBundle.load(exampleAsset(g));
    final f = File(
      '${store.root.path}${Platform.pathSeparator}example-${g.id}.${g.ext}.gz',
    );
    f.writeAsBytesSync(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
    try {
      await import(exampleName(g.id), [f.path], title: title, game: g.id);
    } finally {
      try {
        f.deleteSync();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _session?.stop();
    running?._session.stop();
    super.dispose();
  }
}

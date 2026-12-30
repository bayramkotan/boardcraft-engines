// Installed engines: where they live, downloading and removing them, a
// quick handshake test, and the registry file BoardCraft reads to find
// them.
//
// Folders:
//   Android  <app files>/engines/<id>/          (registry: <app files>/registry.json)
//   Linux    $XDG_DATA_HOME or ~/.local/share/boardcraft-engines/
//   Windows  %APPDATA%\boardcraft-engines\
//   macOS    ~/Library/Application Support/boardcraft-engines/
// On desktop BoardCraft starts the engines itself from the registry; on
// Android it asks this app's engine server (see host.dart), because only
// this app may run programs from its own folder.

import 'dart:async';
import 'dart:convert';
import 'dart:ffi' show Abi;
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'catalog.dart';
import 'engine_protocol.dart';
import 'prefs.dart';
import 'sha256.dart';

/// A download stopped by the user.
class DownloadCancelled implements Exception {
  @override
  String toString() => 'cancelled';
}

/// A downloaded file whose SHA-256 is not the one the release gives.
class ChecksumMismatch implements Exception {
  final String file;
  ChecksumMismatch(this.file);
  @override
  String toString() => 'checksum mismatch: $file';
}

const String appVersion = '0.1.36';

/// Platform key of this device in the catalogue, or null when no engine
/// builds exist for it.
String? get platformKey => switch (Abi.current()) {
  Abi.androidArm64 => 'android-arm64',
  Abi.androidX64 => 'android-x64',
  Abi.linuxX64 => 'linux-x64',
  Abi.linuxArm64 => 'linux-arm64',
  Abi.windowsX64 => 'windows-x64',
  Abi.windowsArm64 => 'windows-arm64',
  Abi.macosArm64 => 'macos-arm64',
  Abi.macosX64 => 'macos-x64',
  _ => null,
};

class InstalledEngine {
  final String id;
  final String name;
  final String path;
  final int bytes;

  const InstalledEngine(this.id, this.name, this.path, this.bytes);
}

/// Download progress of one engine: 0..1, or null while the size is
/// unknown.
typedef Progress = void Function(double? fraction);

class EngineStore {
  EngineStore._(this.root);

  /// A store in a folder of its own (tests).
  EngineStore.at(String path) : root = Directory(path);

  /// The folder of everything this app keeps.
  final Directory root;

  static Future<EngineStore> open() async {
    final dir = Platform.isAndroid
        ? await getApplicationSupportDirectory()
        : Directory(_desktopRoot());
    dir.createSync(recursive: true);
    // Folders left by an install that stopped halfway (app closed during
    // a download or a swap).
    try {
      final engines = Directory('${dir.path}${Platform.pathSeparator}engines');
      if (engines.existsSync()) {
        for (final x in engines.listSync()) {
          if (x is Directory &&
              (x.path.endsWith('.new') || x.path.endsWith('.old'))) {
            x.deleteSync(recursive: true);
          }
        }
      }
    } catch (_) {}
    return EngineStore._(dir);
  }

  static String _desktopRoot() {
    final env = Platform.environment;
    final sep = Platform.pathSeparator;
    if (Platform.isWindows) {
      return '${env['APPDATA'] ?? env['USERPROFILE']}${sep}boardcraft-engines';
    }
    final home = env['HOME'] ?? '.';
    if (Platform.isMacOS) {
      return '$home/Library/Application Support/boardcraft-engines';
    }
    final xdg = env['XDG_DATA_HOME'];
    return '${xdg == null || xdg.isEmpty ? '$home/.local/share' : xdg}/boardcraft-engines';
  }

  String get _sep => Platform.pathSeparator;

  File get _serverChoiceFile => File('${root.path}${_sep}server_choice');

  /// What to do with the engine server when the app opens (Android):
  /// 'ask' (the default), 'start' or 'off'.
  String get serverChoice {
    try {
      final v = _serverChoiceFile.readAsStringSync().trim();
      if (v == 'start' || v == 'off') return v;
    } catch (_) {}
    return 'ask';
  }

  set serverChoice(String v) {
    try {
      _serverChoiceFile.writeAsStringSync(v);
    } catch (_) {}
  }

  Directory engineDir(String id) =>
      Directory('${root.path}${_sep}engines$_sep$id');

  File get registryFile => File('${root.path}${_sep}registry.json');

  File get catalogCache => File('${root.path}${_sep}catalog.json');

  String _exeName(EngineEntry e) => Platform.isWindows ? '${e.id}.exe' : e.id;

  File exeOf(EngineEntry e) => e.isCustom
      ? File(e.customPath)
      : File('${engineDir(e.id).path}$_sep${_exeName(e)}');

  /// The folder an engine runs in: its own, or its program's for engines
  /// added by hand.
  String workDirOf(EngineEntry e) =>
      e.isCustom ? File(e.customPath).parent.path : engineDir(e.id).path;

  /// The build stamp of the installed program (see EngineEntry.build).
  File _buildStamp(EngineEntry e) =>
      File('${engineDir(e.id).path}${_sep}build.txt');

  /// A newer build of installed [e] is in the catalogue. Programs
  /// installed before stamps existed count as old.
  bool updateAvailable(EngineEntry e) {
    if (e.build.isEmpty || installed(e) == null) return false;
    try {
      return _buildStamp(e).readAsStringSync().trim() != e.build;
    } catch (_) {
      return true;
    }
  }

  File dataOf(EngineEntry e, String name) =>
      File('${engineDir(e.id).path}$_sep$name');

  InstalledEngine? installed(EngineEntry e) {
    final f = exeOf(e);
    if (!f.existsSync()) return null;
    if (e.isCustom) {
      var b = 0;
      try {
        b = f.lengthSync();
      } catch (_) {}
      return InstalledEngine(e.id, e.name, f.path, b);
    }
    var bytes = 0;
    try {
      for (final x in engineDir(e.id).listSync()) {
        if (x is File) bytes += x.lengthSync();
      }
    } catch (_) {}
    return InstalledEngine(e.id, e.name, f.path, bytes);
  }

  // ------------------------------------------------ per-engine options

  File get _settingsFile => File('${root.path}${_sep}engine_settings.json');

  Map<String, dynamic> _readSettings() {
    try {
      final j = jsonDecode(_settingsFile.readAsStringSync());
      if (j is Map<String, dynamic>) return j;
    } catch (_) {}
    return {};
  }

  /// The options chosen for [e] in this app (name -> value). Version 0.0.9
  /// kept only {hash, threads}; they read as Hash and Threads.
  Map<String, String> engineOptions(EngineEntry e) {
    final m = _readSettings()[e.id];
    if (m is! Map) return {};
    final o = m['options'];
    if (o is Map) return {for (final x in o.entries) '${x.key}': '${x.value}'};
    return {
      if (m['hash'] != null) 'Hash': '${m['hash']}',
      if (m['threads'] != null) 'Threads': '${m['threads']}',
    };
  }

  /// Keeps [options] for [e] (an empty map goes back to the defaults) and
  /// writes them into the registry.
  Future<void> setEngineOptions(
    Catalog catalog,
    EngineEntry e,
    Map<String, String> options,
  ) async {
    final all = _readSettings();
    if (options.isEmpty) {
      all.remove(e.id);
    } else {
      all[e.id] = {'options': options};
    }
    _settingsFile.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(all),
    );
    await writeRegistry(catalog);
  }

  /// Engines whose options can be read and set (UCI, USI and UCCI).
  static bool hasOptions(EngineEntry e) =>
      e.games.values.every((g) => g.protocol != 'gtp' && g.protocol != 'hub');

  /// Options BoardCraft sets itself for every game.
  static const Set<String> managedOptions = {
    'UCI_Variant',
    'UCI_AnalyseMode',
    'USI_Variant',
  };

  File _infoFile(EngineEntry e) => e.isCustom
      ? File('${root.path}${_sep}custom$_sep${e.id}.info.json')
      : File('${engineDir(e.id).path}${_sep}info.json');

  /// What the engine said about itself last time it was asked.
  EngineInfo? cachedInfo(EngineEntry e) {
    try {
      final j = jsonDecode(_infoFile(e).readAsStringSync());
      if (j is Map<String, dynamic>) return EngineInfo.fromJson(j);
    } catch (_) {}
    return null;
  }

  /// Starts [e], reads its name and options and keeps them.
  Future<EngineInfo> readInfo(EngineEntry e) async {
    final inst = installed(e);
    if (inst == null) throw StateError('not installed');
    final info = await EngineInfo.read(
      inst.path,
      argsFor(e),
      e.games.values.first.protocol,
      workingDirectory: workDirOf(e),
    );
    try {
      final f = _infoFile(e);
      f.parent.createSync(recursive: true);
      f.writeAsStringSync(jsonEncode(info.toJson()));
    } catch (_) {}
    return info;
  }

  /// Starts [e] for the console.
  Future<EngineSession> startSession(EngineEntry e) async {
    final inst = installed(e);
    if (inst == null) throw StateError('not installed');
    return EngineSession.start(
      inst.path,
      argsFor(e),
      workingDirectory: workDirOf(e),
    );
  }

  // ------------------------------------------------ engines added by hand

  File get _customFile => File('${root.path}${_sep}custom_engines.json');

  /// Programs the user added (desktop): any engine on this computer.
  List<EngineEntry> customEngines() => _custom ??= _readCustom();

  List<EngineEntry>? _custom;

  List<EngineEntry> _readCustom() {
    try {
      final j = jsonDecode(_customFile.readAsStringSync());
      if (j is List) {
        return [
          for (final x in j)
            EngineEntry.fromJson((x as Map).cast<String, dynamic>()),
        ];
      }
    } catch (_) {}
    return [];
  }

  Future<void> addCustomEngine(
    Catalog catalog, {
    required String name,
    required String path,
    required String protocol,
    required List<String> games,
    List<String> args = const [],
  }) async {
    final list = customEngines();
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final base = 'own-${slug.isEmpty ? 'engine' : slug}';
    var id = base;
    var n = 2;
    while (list.any((e) => e.id == id) ||
        catalog.engines.any((e) => e.id == id)) {
      id = '$base-${n++}';
    }
    final j = [
      for (final e in list) e.toCustomJson(),
      {
        'id': id,
        'name': name,
        'kind': 'custom',
        'path': path,
        'args': args,
        'games': {
          for (final g in games) g: {'protocol': protocolFor(protocol, g)},
        },
      },
    ];
    _customFile.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(j),
    );
    _custom = null;
    await writeRegistry(catalog);
  }

  /// The BoardCraft protocol id of a protocol family in [game].
  static String protocolFor(String family, String game) => switch (family) {
    'usi' => 'usi',
    'gtp' => 'gtp',
    'ucci' => 'ucci',
    'hub' => 'hub',
    _ => switch (game) {
      'xiangqi' => 'uciXiangqi',
      'shatranj' => 'uciFairy',
      'mangala' => 'uciMancala',
      'morris' ||
      'hnefatafl' ||
      'alquerque' ||
      'fanorona' ||
      'foxgeese' ||
      'konane' ||
      'gomoku' ||
      'tr-draughts' ||
      'checkers' ||
      'intl-draughts' => 'uciBoard',
      _ => 'uci',
    },
  };

  Future<void> removeCustomEngine(Catalog catalog, EngineEntry e) async {
    final j = [
      for (final x in customEngines())
        if (x.id != e.id) x.toCustomJson(),
    ];
    _customFile.writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert(j),
    );
    _custom = null;
    try {
      _infoFile(e).deleteSync();
    } catch (_) {}
    await writeRegistry(catalog);
  }

  /// The engines added by hand, then the catalogue's.
  List<EngineEntry> allEngines(Catalog catalog) => [
    ...customEngines(),
    ...catalog.engines,
  ];

  /// Bytes taken by every installed engine.
  int usedBytes(Catalog catalog) =>
      catalog.engines.fold(0, (sum, e) => sum + (installed(e)?.bytes ?? 0));

  /// Installed engines of the catalogue with a newer build.
  List<EngineEntry> updatable(Catalog catalog) => [
    for (final e in catalog.engines)
      if (updateAvailable(e)) e,
  ];

  /// Downloads [e]'s program and data files for this device; each file is
  /// checked against the release's SHA-256 when it gives one. [cancelled]
  /// is asked while downloading: true stops it.
  Future<void> install(
    Catalog catalog,
    EngineEntry e,
    Progress progress, {
    bool Function()? cancelled,
  }) async {
    final key = platformKey;
    final asset = key == null ? null : e.files[key];
    if (asset == null) throw StateError('no build for this device');
    final dir = engineDir(e.id);
    // Everything goes into a fresh folder first; the engine already
    // installed (an update) keeps working until the new one is complete
    // and checked, and stays if anything goes wrong.
    final stage = Directory('${dir.path}.new');
    try {
      if (stage.existsSync()) stage.deleteSync(recursive: true);
    } catch (_) {}
    stage.createSync(recursive: true);
    File inStage(File f) =>
        File('${stage.path}$_sep${f.uri.pathSegments.last}');
    final jobs = <(String, File, String)>[
      (catalog.url(asset), inStage(exeOf(e)), asset),
      for (final d in e.data.entries)
        (catalog.url(d.value), inStage(dataOf(e, d.key)), d.value),
    ];
    // One progress bar over all files, weighted by their sizes as they
    // become known.
    final sizes = List<int?>.filled(jobs.length, null);
    final done = List<int>.filled(jobs.length, 0);
    void report() {
      if (sizes.any((s) => s == null)) {
        progress(null);
      } else {
        final total = sizes.fold<int>(0, (a, b) => a + b!);
        progress(total == 0 ? null : done.reduce((a, b) => a + b) / total);
      }
    }

    try {
      for (var i = 0; i < jobs.length; i++) {
        await _download(jobs[i].$1, jobs[i].$2, (got, size) {
          sizes[i] = size;
          done[i] = got;
          report();
        }, cancelled);
        final want = catalog.sha256[jobs[i].$3];
        if (want != null && await Sha256.ofFile(jobs[i].$2) != want) {
          throw ChecksumMismatch(jobs[i].$3);
        }
      }
      if (!Platform.isWindows) {
        await Process.run('chmod', ['755', inStage(exeOf(e)).path]);
      }
      if (e.build.isNotEmpty) {
        File('${stage.path}${_sep}build.txt').writeAsStringSync(e.build);
      }
      // Swap the folders: the old one aside, the new one in, the old one
      // away (back again if the swap fails).
      final old = Directory('${dir.path}.old');
      if (old.existsSync()) old.deleteSync(recursive: true);
      final hadOld = dir.existsSync();
      if (hadOld) dir.renameSync(old.path);
      try {
        stage.renameSync(dir.path);
      } catch (_) {
        if (hadOld) old.renameSync(dir.path);
        rethrow;
      }
      if (hadOld) {
        try {
          old.deleteSync(recursive: true);
        } catch (_) {}
      }
    } catch (_) {
      try {
        if (stage.existsSync()) stage.deleteSync(recursive: true);
      } catch (_) {}
      rethrow;
    }
    await writeRegistry(catalog);
  }

  /// A file that is not an engine's (games for a database).
  Future<void> fetch(
    String url,
    File to,
    void Function(int got, int? size) onBytes, [
    bool Function()? cancelled,
  ]) => _download(url, to, onBytes, cancelled);

  /// Downloads [url] to [to] through a ".part" file. A dropped or stalled
  /// connection is tried again up to three more times, going on from the
  /// bytes already received when the server allows it.
  Future<void> _download(
    String url,
    File to,
    void Function(int got, int? size) onBytes, [
    bool Function()? cancelled,
  ]) async {
    final part = File('${to.path}.part');
    try {
      if (part.existsSync()) part.deleteSync();
    } catch (_) {}
    Object? lastError;
    for (var attempt = 0; attempt < 4; attempt++) {
      if (attempt > 0) {
        await Future<void>.delayed(Duration(seconds: 2 * attempt));
      }
      try {
        await _downloadOnce(url, part, onBytes, cancelled);
        if (to.existsSync()) to.deleteSync();
        part.renameSync(to.path);
        return;
      } on DownloadCancelled {
        try {
          part.deleteSync();
        } catch (_) {}
        rethrow;
      } on HttpException catch (err) {
        // A missing file will not appear by trying again.
        if (err.message.startsWith('HTTP 4')) rethrow;
        lastError = err;
      } on SocketException catch (err) {
        lastError = err;
      } on TimeoutException catch (err) {
        lastError = err;
      } on HandshakeException catch (err) {
        lastError = err;
      }
    }
    try {
      part.deleteSync();
    } catch (_) {}
    throw lastError ?? StateError('download failed');
  }

  Future<void> _downloadOnce(
    String url,
    File part,
    void Function(int got, int? size) onBytes,
    bool Function()? cancelled,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..userAgent = 'boardcraft-engines/$appVersion';
    try {
      final have = part.existsSync() ? part.lengthSync() : 0;
      final req = await client
          .getUrl(Uri.parse(url))
          .timeout(const Duration(seconds: 60));
      if (have > 0) req.headers.set(HttpHeaders.rangeHeader, 'bytes=$have-');
      // A server that takes the request and never answers is a dead
      // connection too.
      final resp = await req.close().timeout(const Duration(seconds: 60));
      if (have > 0 && resp.statusCode == 416) {
        // Everything was received already (the size check failed on a
        // connection closed at the very end): start over.
        await resp.drain<void>();
        part.deleteSync();
        throw const SocketException('range not satisfiable');
      }
      final resumed = have > 0 && resp.statusCode == 206;
      if (resp.statusCode != 200 && !resumed) {
        await resp.drain<void>();
        throw HttpException('HTTP ${resp.statusCode}', uri: Uri.parse(url));
      }
      final rest = resp.contentLength >= 0 ? resp.contentLength : null;
      final start = resumed ? have : 0;
      final size = rest == null ? null : start + rest;
      final sink = part.openWrite(
        mode: resumed ? FileMode.append : FileMode.write,
      );
      var got = start;
      onBytes(got, size);
      try {
        // No byte for a minute: the connection is dead, try again.
        await for (final chunk in resp.timeout(const Duration(seconds: 60))) {
          if (cancelled != null && cancelled()) throw DownloadCancelled();
          sink.add(chunk);
          got += chunk.length;
          onBytes(got, size);
        }
      } finally {
        await sink.close();
      }
      if (size != null && got < size) {
        throw const SocketException('connection closed early');
      }
    } finally {
      client.close(force: true);
    }
  }

  Future<void> uninstall(Catalog catalog, EngineEntry e) async {
    if (e.isCustom) return removeCustomEngine(catalog, e);
    try {
      engineDir(e.id).deleteSync(recursive: true);
    } catch (_) {}
    await writeRegistry(catalog);
  }

  /// Options of one game with data file paths filled in.
  Map<String, String> optionsFor(EngineEntry e, GameUse use) => {
    for (final o in use.options.entries)
      o.key: o.value.replaceAllMapped(
        RegExp(r'\{data:([^}]+)\}'),
        (m) => dataOf(e, m.group(1)!).path,
      ),
  };

  /// Command line arguments with data file paths filled in.
  List<String> argsFor(EngineEntry e) => [
    for (final a in e.args)
      a.replaceAllMapped(
        RegExp(r'\{data:([^}]+)\}'),
        (m) => dataOf(e, m.group(1)!).path,
      ),
  ];

  /// Writes the list of installed engines for BoardCraft.
  Future<void> writeRegistry(Catalog catalog) async {
    final engines = <Map<String, Object>>[];
    for (final e in allEngines(catalog)) {
      final inst = installed(e);
      if (inst == null) continue;
      engines.add({
        'id': e.id,
        'name': e.name,
        'path': inst.path,
        'license': e.license,
        if (e.args.isNotEmpty) 'args': argsFor(e),
        'games': {
          for (final g in e.games.entries)
            g.key: {
              'protocol': g.value.protocol,
              // The game's own options (variant, network) win over the
              // ones chosen in the app.
              'options': {
                ..._defaultOptions(e),
                ..._chosenOptions(e),
                ...optionsFor(e, g.value),
              },
            },
        },
      });
    }
    final text = const JsonEncoder.withIndent('  ').convert({
      'app': 'boardcraft-engines',
      'version': appVersion,
      'engines': engines,
    });
    final tmp = File('${registryFile.path}.tmp')..writeAsStringSync(text);
    if (registryFile.existsSync()) registryFile.deleteSync();
    tmp.renameSync(registryFile.path);
    writeLaunchers(catalog);
  }

  /// Threads and Hash from the settings for an engine that has them
  /// (as it said last time it was asked) and no value of its own.
  Map<String, String> _defaultOptions(EngineEntry e) {
    final prefs = Prefs.instance;
    // BoardCraft's own engines take half the cores by themselves (four at
    // most, so a phone stays cool) when nothing else was chosen.
    final own = {
      if (e.id.startsWith('bc-') && prefs.defaultThreads <= 0)
        'Threads': '${(Platform.numberOfProcessors ~/ 2).clamp(1, 4)}',
    };
    if (!hasOptions(e)) return own;
    if (prefs.defaultThreads <= 0 && prefs.defaultHash <= 0) return own;
    final names = {
      for (final o in cachedInfo(e)?.options ?? const <EngineOption>[]) o.name,
    };
    return {
      ...own,
      if (prefs.defaultThreads > 0 && names.contains('Threads'))
        'Threads': '${prefs.defaultThreads}',
      if (prefs.defaultHash > 0 && names.contains('Hash'))
        'Hash': '${prefs.defaultHash}',
      if (prefs.defaultHash > 0 &&
          !names.contains('Hash') &&
          names.contains('USI_Hash'))
        'USI_Hash': '${prefs.defaultHash}',
    };
  }

  // ------------------------------------------------ launchers (desktop)

  /// One small program per installed engine for other programs (Arena,
  /// Cute Chess, Sabaki, BanksiaGUI...): its path never changes when the
  /// engine is updated, and it starts the engine in its own folder with
  /// the arguments it needs (KataGo's network and configuration).
  Directory get launcherDir => Directory('${root.path}${_sep}bin');

  /// The launcher of [e] (it may not exist yet).
  File launcherOf(EngineEntry e) => File(
    '${launcherDir.path}$_sep${e.id}${Platform.isWindows ? '.cmd' : ''}',
  );

  /// Launchers are made on desktop computers (Android runs engines only
  /// through the engine server).
  static bool get launchersSupported =>
      Platform.isLinux || Platform.isWindows || Platform.isMacOS;

  /// Writes a launcher for every installed engine and removes the ones of
  /// engines no longer installed (all of them when turned off).
  void writeLaunchers(Catalog catalog) {
    if (!launchersSupported) return;
    try {
      final want = <String>{};
      if (Prefs.instance.launchers) {
        launcherDir.createSync(recursive: true);
        for (final e in allEngines(catalog)) {
          final inst = installed(e);
          if (inst == null) continue;
          final f = launcherOf(e);
          want.add(f.path);
          final args = argsFor(e);
          final dir = workDirOf(e);
          String text;
          if (Platform.isWindows) {
            // cmd expands %VAR% even inside quotes.
            String q(String s) =>
                '"${s.replaceAll('"', '""').replaceAll('%', '%%')}"';
            text =
                '@echo off\r\n'
                'rem ${e.name} - BoardCraft Engines launcher\r\n'
                'cd /d ${q(dir)}\r\n'
                '${[q(inst.path), ...args.map(q)].join(' ')} %*\r\n';
          } else {
            String q(String s) => "'${s.replaceAll("'", "'\\''")}'";
            text =
                '#!/bin/sh\n'
                '# ${e.name} - BoardCraft Engines launcher\n'
                'cd ${q(dir)} || exit 1\n'
                'exec ${[q(inst.path), ...args.map(q)].join(' ')} "\$@"\n';
          }
          final old = f.existsSync() ? f.readAsStringSync() : null;
          if (old != text) {
            f.writeAsStringSync(text);
            if (!Platform.isWindows) {
              Process.runSync('chmod', ['755', f.path]);
            }
          }
        }
      }
      if (launcherDir.existsSync()) {
        for (final x in launcherDir.listSync()) {
          if (x is File && !want.contains(x.path)) x.deleteSync();
        }
      }
    } catch (_) {
      // Launchers are a convenience; the registry is what BoardCraft uses.
    }
  }

  /// The options chosen in this app, for the registry.
  Map<String, String> _chosenOptions(EngineEntry e) =>
      hasOptions(e) ? engineOptions(e) : const {};

  /// Runs the engine's own speed test ("bench") and returns its speed in
  /// nodes per second, or null when it has none.
  Future<int?> bench(EngineEntry e) async {
    final inst = installed(e);
    if (inst == null) throw StateError('not installed');
    final p = await Process.start(
      inst.path,
      argsFor(e),
      workingDirectory: workDirOf(e),
    );
    final nps = Completer<int?>();
    void line(String l) {
      final m = RegExp(
        r'Nodes/second\s*:\s*(\d+)',
        caseSensitive: false,
      ).firstMatch(l);
      if (m != null && !nps.isCompleted) nps.complete(int.parse(m.group(1)!));
    }

    final a = p.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(line);
    final b = p.stderr
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(line);
    p.stdin.done.catchError((Object _) {});
    unawaited(
      p.exitCode.then((_) {
        if (!nps.isCompleted) nps.complete(null);
      }),
    );
    try {
      p.stdin.writeln('bench');
      return await nps.future.timeout(const Duration(seconds: 120));
    } finally {
      try {
        p.stdin.writeln('quit');
      } catch (_) {}
      await a.cancel();
      await b.cancel();
      await p.exitCode.timeout(const Duration(seconds: 3)).catchError((
        Object _,
      ) {
        p.kill();
        return -1;
      });
    }
  }

  /// Starts [e] and checks that it answers its protocol; returns the name
  /// it reports.
  Future<String> test(EngineEntry e) async {
    final inst = installed(e);
    if (inst == null) throw StateError('not installed');
    final use = e.games.values.first;
    final (hello, ok) = handshakeOf(use.protocol);
    final p = await Process.start(
      inst.path,
      argsFor(e),
      workingDirectory: workDirOf(e),
    );
    var name = e.name;
    final answer = Completer<String>();
    final sub = p.stdout
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen((line) {
          final l = line.trim();
          if (l.startsWith('id name ')) name = l.substring(8);
          if (use.protocol == 'gtp' && l.startsWith('= ')) {
            name = l.substring(2);
          }
          if (l == ok || l.startsWith(ok)) {
            if (!answer.isCompleted) answer.complete(name);
          }
        });
    p.stderr.drain<void>().catchError((Object _) {});
    p.stdin.done.catchError((Object _) {});
    try {
      p.stdin.writeln(hello);
      return await answer.future.timeout(const Duration(seconds: 15));
    } finally {
      try {
        p.stdin.writeln('quit');
      } catch (_) {}
      await sub.cancel();
      await p.exitCode.timeout(const Duration(seconds: 2)).catchError((
        Object _,
      ) {
        p.kill();
        return -1;
      });
    }
  }
}

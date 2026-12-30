// The state every screen shares: the store, the catalogue, the engine
// server, downloads in progress and the last word of each engine (tested,
// speed, failed). Screens listen to it and call its actions.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../catalog.dart';
import '../database.dart';
import '../host.dart';
import '../prefs.dart';
import '../store.dart';
import 'strings.dart';

class EnginesModel extends ChangeNotifier {
  EnginesModel(this.store);

  final EngineStore store;

  /// The game databases (bc-db).
  late final DatabaseModel databases = DatabaseModel(store);
  Catalog? catalog;
  bool hostOn = false;

  /// The app of before v0.1.30 is still on this phone.
  bool oldApp = false;
  bool refreshing = false;

  /// Engine id -> download progress (null fraction: size unknown).
  final Map<String, double?> busy = {};
  final Set<String> _cancel = {};

  /// Engine id -> (message, good news?).
  final Map<String, (String, bool)> notes = {};

  /// Engines whose test or speed test is running.
  final Set<String> working = {};

  S get s => S.instance;

  /// The page shown: 0 engines, 1 databases, 2 console, 3 learn,
  /// 4 settings.
  int tab = 0;

  /// The engine the console should open next (set by an engine's page).
  String? consoleEngine;

  /// The game whose engines the list shows: 'all', 'ai' or a game.
  String filter = 'all';

  void showGame(String g) {
    filter = g;
    tab = 0;
    notifyListeners();
  }

  /// The game of the databases page: the one chosen for the engines, when
  /// there can be databases of it.
  String get databaseGame =>
      DbGame.all.any((g) => g.id == filter) ? filter : 'all';

  void chooseGame(String g) {
    filter = g;
    notifyListeners();
  }

  void openTab(int i) {
    tab = i;
    notifyListeners();
  }

  void openConsole(EngineEntry e) {
    consoleEngine = e.id;
    tab = 2;
    notifyListeners();
  }

  /// Every engine: the ones added by hand first.
  List<EngineEntry> get engines {
    final c = catalog;
    return c == null ? const [] : store.allEngines(c);
  }

  List<EngineEntry> get installedEngines => [
    for (final e in engines)
      if (store.installed(e) != null) e,
  ];

  EngineEntry? byId(String id) => engines.where((e) => e.id == id).firstOrNull;

  /// Reads the catalogue shipped with the app; the server question is
  /// asked through [askServer] (Android).
  Future<void> load({Future<bool> Function()? askServer}) async {
    final c = await Catalog.bundled();
    catalog = c;
    notifyListeners();
    await store.writeRegistry(c);
    if (EngineHost.supported) {
      await checkHost();
      if (!hostOn) {
        final choice = store.serverChoice;
        final start =
            choice == 'start' ||
            (choice == 'ask' && askServer != null && await askServer());
        if (start) await setHost(true);
      }
    }
    // The newest catalogue at start; with that turned off in the settings
    // only the copy kept from last time (no network until Refresh).
    if (Prefs.instance.catalogAtStart) {
      await refresh();
    } else {
      final kept = Catalog.cached(store.catalogCache, c);
      if (kept != c) {
        catalog = kept;
        await store.writeRegistry(kept);
        notifyListeners();
      }
    }
  }

  Future<void> refresh() async {
    final current = catalog;
    if (current == null) return;
    refreshing = true;
    notifyListeners();
    final c = await Catalog.refresh(store.catalogCache, current);
    await c.loadBuilds();
    await store.writeRegistry(c);
    catalog = c;
    refreshing = false;
    notifyListeners();
  }

  /// Writes the registry (and the launchers) again after a setting that
  /// goes into them changed.
  Future<void> saveRegistry() async {
    final c = catalog;
    if (c != null) await store.writeRegistry(c);
    notifyListeners();
  }

  /// Asks whether the server runs. After a start or a stop the service
  /// needs a moment: [want] is the answer to wait for (none: one look).
  Future<void> checkHost({bool? want}) async {
    oldApp = await EngineHost.oldApp();
    for (var i = 0; i < 12; i++) {
      final on = await EngineHost.running();
      if (want == null || on == want || i == 11) {
        hostOn = on;
        notifyListeners();
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  }

  Future<void> setHost(bool on) async {
    if (on) {
      await EngineHost.start();
    } else {
      await EngineHost.stop();
    }
    await checkHost(want: on);
  }

  /// Removes the old app and looks again when the player is back.
  Future<void> removeOldApp() async {
    await EngineHost.removeOldApp();
    for (var i = 0; i < 60 && oldApp; i++) {
      await Future<void>.delayed(const Duration(seconds: 1));
      final still = await EngineHost.oldApp();
      if (still != oldApp) {
        oldApp = still;
        notifyListeners();
      }
    }
  }

  /// Changes the server's port; a running server opens the new one.
  Future<void> setPort({required bool custom, int? port}) async {
    final prefs = Prefs.instance;
    final before = hostPort;
    prefs.set((x) {
      x.customPort = custom;
      if (port != null && Prefs.validPort(port)) x.port = port;
    });
    if (hostOn && hostPort != before) {
      await EngineHost.start();
      await checkHost(want: true);
    }
    notifyListeners();
  }

  void setServerChoice(String v) {
    store.serverChoice = v;
    notifyListeners();
  }

  bool supported(EngineEntry e) =>
      e.isCustom ||
      (platformKey != null &&
          catalog != null &&
          catalog!.available(e, platformKey!));

  void _note(EngineEntry e, String text, bool ok) {
    notes[e.id] = (text, ok);
    notifyListeners();
  }

  Future<void> install(EngineEntry e) async {
    final c = catalog;
    if (c == null || busy.containsKey(e.id)) return;
    busy[e.id] = null;
    notes.remove(e.id);
    _cancel.remove(e.id);
    notifyListeners();
    try {
      await store.install(c, e, (f) {
        busy[e.id] = f;
        notifyListeners();
      }, cancelled: () => _cancel.contains(e.id));
      busy.remove(e.id);
      notifyListeners();
      await test(e);
      // Keep the options it offers for the options page.
      unawaited(store.readInfo(e).then((_) {}, onError: (Object _) {}));
    } on DownloadCancelled {
      busy.remove(e.id);
      notifyListeners();
    } catch (err) {
      busy.remove(e.id);
      _note(
        e,
        err is ChecksumMismatch ? s.checksumFailed : s.failed(_why(err)),
        false,
      );
    }
  }

  /// A plain reason for a failed download.
  String _why(Object err) {
    if (err is SocketException || err is TimeoutException) {
      return s.noConnection;
    }
    if (err is HandshakeException) return s.secureFailed;
    if (err is HttpException) {
      if (err.message.contains('404')) return s.fileMissing;
      return err.message;
    }
    if (err is FileSystemException) return s.diskProblem(err.message);
    return '$err';
  }

  void cancel(EngineEntry e) {
    _cancel.add(e.id);
    notifyListeners();
  }

  /// Installs every newer build, one after another.
  Future<void> updateAll() async {
    final c = catalog;
    if (c == null) return;
    for (final e in store.updatable(c)) {
      await install(e);
    }
  }

  Future<void> test(EngineEntry e) async {
    working.add(e.id);
    notifyListeners();
    try {
      final name = await store.test(e);
      _note(e, s.answered(name), true);
    } catch (err) {
      _note(e, s.failed('$err'), false);
    } finally {
      working.remove(e.id);
      notifyListeners();
    }
  }

  Future<void> bench(EngineEntry e) async {
    working.add(e.id);
    _note(e, s.benchRunning, true);
    try {
      final nps = await store.bench(e);
      _note(e, nps == null ? s.benchNone : s.benchResult(nps), nps != null);
    } catch (err) {
      _note(e, s.failed('$err'), false);
    } finally {
      working.remove(e.id);
      notifyListeners();
    }
  }

  Future<void> remove(EngineEntry e) async {
    final c = catalog;
    if (c == null) return;
    await store.uninstall(c, e);
    notes.remove(e.id);
    notifyListeners();
  }

  Future<void> saveOptions(EngineEntry e, Map<String, String> options) async {
    final c = catalog;
    if (c == null) return;
    await store.setEngineOptions(c, e, options);
    notifyListeners();
  }

  Future<void> addCustom({
    required String name,
    required String path,
    required String protocol,
    required List<String> games,
    List<String> args = const [],
  }) async {
    final c = catalog;
    if (c == null) return;
    await store.addCustomEngine(
      c,
      name: name,
      path: path,
      protocol: protocol,
      games: games,
      args: args,
    );
    notifyListeners();
  }

  /// Opens a folder in the file manager (desktop).
  static void openFolder(String path) {
    final cmd = Platform.isWindows
        ? 'explorer'
        : Platform.isMacOS
        ? 'open'
        : 'xdg-open';
    Process.run(cmd, [
      path,
    ]).catchError((Object _) => ProcessResult(0, 1, '', ''));
  }
}

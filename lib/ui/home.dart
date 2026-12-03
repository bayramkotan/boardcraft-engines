// The one screen: the engine server (Android), a filter by game and a
// card per engine with install, test and remove.

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../catalog.dart';
import '../host.dart';
import '../store.dart';
import '../screenshots.dart';
import 'connect_sheet.dart';
import 'palette.dart';
import 'strings.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final s = S.instance;
  EngineStore? _store;
  Catalog? _catalog;
  String _filter = 'all';
  String _query = '';
  bool _hostOn = false;
  bool _refreshing = false;

  /// Engine id -> download progress (null fraction: size unknown).
  final Map<String, double?> _busy = {};

  /// Downloads the user stopped.
  final Set<String> _cancel = {};

  /// Only installed engines are listed.
  bool _installedOnly = false;
  final Map<String, String> _notes = {};
  final Map<String, bool> _noteOk = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = await EngineStore.open();
    userTheme.value = themeModeOf(store.theme);
    var catalog = await Catalog.bundled();
    setState(() {
      _store = store;
      _catalog = catalog;
    });
    await store.writeRegistry(catalog);
    if (EngineHost.supported) {
      // The server starts only when wanted: asked at opening unless a
      // choice was remembered (BoardCraft may still start it itself).
      await _checkHost();
      if (!_hostOn) {
        final choice = store.serverChoice;
        final start = choice == 'start' || (choice == 'ask' && await _ask());
        if (start) {
          await EngineHost.start();
          await _checkHost();
        }
      }
    }
    await _refresh();
  }

  /// Asks whether to start the engine server; can remember the answer.
  Future<bool> _ask() async {
    if (!mounted) return false;
    final p = Palette.of(context);
    var remember = false;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          backgroundColor: p.surface,
          title: Text(s.serverAsk),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.serverAskBody, style: TextStyle(color: p.muted)),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: remember,
                onChanged: (v) => setLocal(() => remember = v ?? false),
                title: Text(s.rememberChoice),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.no),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.start),
            ),
          ],
        ),
      ),
    );
    final answer = yes ?? false;
    if (remember) _store?.serverChoice = answer ? 'start' : 'off';
    return answer;
  }

  Future<void> _refresh() async {
    final store = _store, current = _catalog;
    if (store == null || current == null) return;
    setState(() => _refreshing = true);
    final c = await Catalog.refresh(store.catalogCache, current);
    await c.loadBuilds();
    await store.writeRegistry(c);
    if (!mounted) return;
    setState(() {
      _catalog = c;
      _refreshing = false;
    });
  }

  Future<void> _checkHost() async {
    // The service needs a moment to open its port after a start.
    for (var i = 0; i < 6; i++) {
      final on = await EngineHost.running();
      if (on || i == 5) {
        if (mounted) setState(() => _hostOn = on);
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
  }

  Future<void> _install(EngineEntry e) async {
    final store = _store!, catalog = _catalog!;
    setState(() {
      _busy[e.id] = null;
      _notes.remove(e.id);
      _cancel.remove(e.id);
    });
    try {
      await store.install(catalog, e, (f) {
        if (mounted) setState(() => _busy[e.id] = f);
      }, cancelled: () => _cancel.contains(e.id));
      if (!mounted) return;
      setState(() => _busy.remove(e.id));
      await _test(e);
    } on DownloadCancelled {
      if (!mounted) return;
      setState(() => _busy.remove(e.id));
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _busy.remove(e.id);
        _notes[e.id] = err is ChecksumMismatch
            ? s.checksumFailed
            : s.failed('$err');
        _noteOk[e.id] = false;
      });
    }
  }

  Future<void> _test(EngineEntry e) async {
    try {
      final name = await _store!.test(e);
      if (!mounted) return;
      setState(() {
        _notes[e.id] = s.answered(name);
        _noteOk[e.id] = true;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _notes[e.id] = s.failed('$err');
        _noteOk[e.id] = false;
      });
    }
  }

  /// The engine's own speed test.
  Future<void> _bench(EngineEntry e) async {
    setState(() {
      _notes[e.id] = s.benchRunning;
      _noteOk[e.id] = true;
    });
    try {
      final nps = await _store!.bench(e);
      if (!mounted) return;
      setState(() {
        _notes[e.id] = nps == null ? s.benchNone : s.benchResult(nps);
        _noteOk[e.id] = nps != null;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _notes[e.id] = s.failed('$err');
        _noteOk[e.id] = false;
      });
    }
  }

  /// Hash and Threads of one engine.
  Future<void> _settings(EngineEntry e) async {
    final store = _store!, catalog = _catalog!;
    final p = Palette.of(context);
    var (hash, threads) = store.engineSettings(e);
    final cores = Platform.numberOfProcessors;
    const hashes = [16, 32, 64, 128, 256, 512, 1024, 2048];
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          backgroundColor: p.surface,
          title: Text('${s.engineSettings} · ${e.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.engineSettingsHint, style: TextStyle(color: p.muted)),
              const SizedBox(height: 16),
              Text(
                '${s.hashLabel}: ${hash == null ? s.engineDefault : '$hash MB'}',
                style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
              ),
              Slider(
                value: (hashes.indexOf(hash ?? -1) + 1)
                    .clamp(0, hashes.length)
                    .toDouble(),
                min: 0,
                max: hashes.length.toDouble(),
                divisions: hashes.length,
                onChanged: (v) => setLocal(
                  () => hash = v.round() == 0 ? null : hashes[v.round() - 1],
                ),
              ),
              Text(
                '${s.threadsLabel}: ${threads == null ? s.engineDefault : '$threads'}',
                style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
              ),
              Slider(
                value: (threads ?? 0).clamp(0, cores).toDouble(),
                min: 0,
                max: cores.toDouble(),
                divisions: cores < 1 ? 1 : cores,
                onChanged: (v) =>
                    setLocal(() => threads = v.round() == 0 ? null : v.round()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await store.setEngineSettings(catalog, e, hash: hash, threads: threads);
    if (mounted) setState(() {});
  }

  /// Opens the folder of the engines in the file manager (desktop).
  void _openFolder(String path) {
    final cmd = Platform.isWindows
        ? 'explorer'
        : Platform.isMacOS
        ? 'open'
        : 'xdg-open';
    Process.run(cmd, [
      path,
    ]).catchError((Object _) => ProcessResult(0, 1, '', ''));
  }

  void _cycleTheme() {
    final next = switch (_store!.theme) {
      'system' => 'dark',
      'dark' => 'light',
      _ => 'system',
    };
    _store!.theme = next;
    userTheme.value = themeModeOf(next);
    setState(() {});
  }

  Future<void> _remove(EngineEntry e) async {
    final p = Palette.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.surface,
        title: Text(e.name),
        content: Text(s.confirmRemove),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: p.bad),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.remove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _store!.uninstall(_catalog!, e);
    if (mounted) {
      setState(() {
        _notes.remove(e.id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final catalog = _catalog, store = _store;
    if (catalog != null && store != null) {
      // The screenshot mode opens a guide by itself.
      openConnectFor = (id) {
        final e = catalog.engines.where((x) => x.id == id).firstOrNull;
        if (e != null && mounted) showConnectSheet(context, store, e);
      };
    }
    if (catalog == null || store == null) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator(color: p.accent)),
      );
    }
    final games = <String>{for (final e in catalog.engines) ...e.games.keys}
        .toList();
    final shown = [
      for (final e in catalog.engines)
        if ((!_installedOnly || store.installed(e) != null) &&
            (_filter == 'all' ||
                (_filter == 'ai' ? e.ai : e.games.containsKey(_filter))) &&
            (_query.isEmpty ||
                '${e.name} ${e.author} ${e.id}'.toLowerCase().contains(
                  _query.toLowerCase(),
                )))
          e,
    ];
    final installedCount = catalog.engines
        .where((e) => store.installed(e) != null)
        .length;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: p.accent,
          onRefresh: _refresh,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Header(
                            count:
                                '${s.engineCount(catalog.engines.length, installedCount)}'
                                '${installedCount > 0 ? ' · ${formatBytes(store.usedBytes(catalog))}' : ''}',
                            refreshing: _refreshing,
                            onRefresh: _refresh,
                            theme: store.theme,
                            onTheme: _cycleTheme,
                          ),
                          const SizedBox(height: 18),
                          if (EngineHost.supported)
                            _ServerCard(
                              on: _hostOn,
                              choice: store.serverChoice,
                              onChoice: (v) =>
                                  setState(() => store.serverChoice = v),
                              onToggle: (v) async {
                                if (v) {
                                  await EngineHost.start();
                                } else {
                                  await EngineHost.stop();
                                }
                                await _checkHost();
                              },
                            )
                          else
                            _PathCard(
                              path: store.registryFile.path,
                              onOpen: () => _openFolder(store.root.path),
                            ),
                          const SizedBox(height: 18),
                          TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: TextStyle(color: p.text),
                            decoration: InputDecoration(
                              isDense: true,
                              hintText: s.search,
                              prefixIcon: Icon(Icons.search, color: p.muted),
                              filled: true,
                              fillColor: p.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: p.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: p.border),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: _FilterChip(
                                    label: s.installed,
                                    selected: _installedOnly,
                                    onTap: () => setState(
                                      () => _installedOnly = !_installedOnly,
                                    ),
                                  ),
                                ),
                                for (final g in [
                                  'all',
                                  if (catalog.engines.any((e) => e.ai)) 'ai',
                                  ...games,
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: _FilterChip(
                                      label: g == 'all'
                                          ? s.all
                                          : g == 'ai'
                                          ? s.ai
                                          : s.game(g),
                                      selected: _filter == g,
                                      onTap: () => setState(() => _filter = g),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: shown.length,
                itemBuilder: (context, i) {
                  final e = shown[i];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 860),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                        child: _EngineCard(
                          entry: e,
                          installed: store.installed(e),
                          updatable: store.updateAvailable(e),
                          supported:
                              platformKey != null &&
                              catalog.available(e, platformKey!),
                          busy: _busy.containsKey(e.id),
                          progress: _busy[e.id],
                          note: _notes[e.id],
                          noteOk: _noteOk[e.id] ?? true,
                          onInstall: () => _install(e),
                          onTest: () => _test(e),
                          onConnect: () => showConnectSheet(context, store, e),
                          onRemove: () => _remove(e),
                          onCancel: () => setState(() => _cancel.add(e.id)),
                          onBench: () => _bench(e),
                          onSettings: EngineStore.hasHashOption(e)
                              ? () => _settings(e)
                              : null,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String count;
  final bool refreshing;
  final VoidCallback onRefresh;
  final String theme;
  final VoidCallback onTheme;

  const _Header({
    required this.count,
    required this.refreshing,
    required this.onRefresh,
    required this.theme,
    required this.onTheme,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: p.accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.memory_rounded, color: p.onAccent, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                s.appTitle,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(s.subtitle, style: TextStyle(color: p.muted, height: 1.35)),
              const SizedBox(height: 6),
              Text(
                count,
                style: TextStyle(
                  color: p.accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '${s.themeLabel}: ${s.themeName(theme)}',
          onPressed: onTheme,
          icon: Icon(switch (theme) {
            'dark' => Icons.dark_mode_rounded,
            'light' => Icons.light_mode_rounded,
            _ => Icons.brightness_auto_rounded,
          }, color: p.muted),
        ),
        IconButton(
          tooltip: s.refresh,
          onPressed: refreshing ? null : onRefresh,
          icon: refreshing
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: p.accent,
                  ),
                )
              : Icon(Icons.sync_rounded, color: p.muted),
        ),
      ],
    );
  }
}

class _ServerCard extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onToggle;

  /// What happens at opening: 'ask', 'start' or 'off'.
  final String choice;
  final ValueChanged<String> onChoice;

  const _ServerCard({
    required this.on,
    required this.onToggle,
    required this.choice,
    required this.onChoice,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final colour = on ? p.good : p.muted;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: on ? p.good.withAlpha(90) : p.border),
      ),
      child: Row(
        children: [
          _Pulse(colour: colour, active: on),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  on ? s.serverOn : s.serverOff,
                  style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
                ),
                const SizedBox(height: 2),
                Text(
                  s.serverHint,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
                const SizedBox(height: 4),
                PopupMenuButton<String>(
                  initialValue: choice,
                  onSelected: onChoice,
                  tooltip: s.atOpening,
                  itemBuilder: (context) => [
                    for (final c in const ['ask', 'start', 'off'])
                      PopupMenuItem(value: c, child: Text(s.choiceName(c))),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${s.atOpening}: ${s.choiceName(choice)} ▾',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          on
              ? OutlinedButton.icon(
                  onPressed: () => onToggle(false),
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  label: Text(s.stop),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.bad,
                    side: BorderSide(color: p.bad.withAlpha(140)),
                  ),
                )
              : FilledButton.icon(
                  onPressed: () => onToggle(true),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(s.start),
                  style: FilledButton.styleFrom(backgroundColor: p.good),
                ),
        ],
      ),
    );
  }
}

class _Pulse extends StatefulWidget {
  final Color colour;
  final bool active;

  const _Pulse({required this.colour, required this.active});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(_Pulse old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.active)
              Container(
                width: 10 + 12 * _c.value,
                height: 10 + 12 * _c.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.colour.withAlpha(
                    (110 * (1 - _c.value)).round(),
                  ),
                ),
              ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.colour,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  final String path;
  final VoidCallback onOpen;

  const _PathCard({required this.path, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.instance.desktopHint,
            style: TextStyle(fontSize: 12.5, color: p.muted),
          ),
          const SizedBox(height: 6),
          SelectableText(
            path,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 12.5,
              color: p.text,
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.folder_open_rounded, size: 18),
            label: Text(S.instance.openFolder),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: selected ? p.accent : p.surface,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? p.accent : p.border),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: selected ? p.onAccent : p.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _EngineCard extends StatelessWidget {
  final EngineEntry entry;
  final InstalledEngine? installed;

  /// A newer build is in the catalogue.
  final bool updatable;
  final bool supported;
  final bool busy;
  final double? progress;
  final String? note;
  final bool noteOk;
  final VoidCallback onInstall;
  final VoidCallback onTest;
  final VoidCallback onRemove;
  final VoidCallback onCancel;
  final VoidCallback onBench;

  /// Hash and Threads; null for engines without them.
  final VoidCallback? onSettings;

  /// Opens the guide: how the engine starts and how a GUI talks to it.
  final VoidCallback? onConnect;

  const _EngineCard({
    required this.entry,
    required this.installed,
    this.updatable = false,
    required this.supported,
    required this.busy,
    required this.progress,
    required this.note,
    required this.noteOk,
    required this.onInstall,
    required this.onTest,
    required this.onRemove,
    required this.onCancel,
    required this.onBench,
    this.onSettings,
    this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final inst = installed;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: inst != null ? p.accent.withAlpha(80) : p.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.name,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                        ),
                      ),
                    ),
                    if (inst != null && updatable)
                      _Tag(s.updateReady, colour: p.accent)
                    else if (inst != null)
                      _Tag(
                        '${s.installed} · ${formatBytes(inst.bytes)}',
                        colour: p.good,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  entry.author,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
                const SizedBox(height: 10),
                Text(
                  entry.about(s.tr),
                  style: TextStyle(color: p.text, height: 1.4),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (entry.ai) _Tag(s.ai, colour: p.good),
                    for (final g in entry.games.keys)
                      _Tag(s.game(g), colour: p.accent),
                    _Tag(
                      entry.kind == 'open' ? s.openSource : s.freeware,
                      colour: p.muted,
                    ),
                    _Tag(entry.license, colour: p.muted),
                  ],
                ),
              ],
            ),
          ),
          if (busy)
            LinearProgressIndicator(
              value: progress,
              minHeight: 3,
              color: p.accent,
              backgroundColor: p.border,
            )
          else
            Divider(height: 1, color: p.border),
          Container(
            color: p.raised,
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            child: Row(
              children: [
                if (entry.source.isNotEmpty)
                  _LinkButton(label: s.source, url: entry.source),
                if (onConnect != null)
                  TextButton.icon(
                    onPressed: onConnect,
                    icon: const Icon(Icons.cable_rounded, size: 18),
                    label: Text(s.connect),
                  ),
                const Spacer(),
                if (busy) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      progress == null
                          ? s.downloading
                          : '${s.downloading} ${(progress! * 100).round()}%',
                      style: TextStyle(color: p.muted, fontSize: 13),
                    ),
                  ),
                  IconButton(
                    tooltip: s.cancel,
                    onPressed: onCancel,
                    icon: Icon(Icons.close_rounded, color: p.bad, size: 20),
                  ),
                ] else if (!supported)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      s.notForDevice,
                      style: TextStyle(color: p.muted, fontSize: 13),
                    ),
                  )
                else if (inst == null)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor: p.onAccent,
                    ),
                    onPressed: onInstall,
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      s.install,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  )
                else ...[
                  if (updatable) ...[
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.onAccent,
                      ),
                      onPressed: onInstall,
                      icon: const Icon(
                        Icons.system_update_alt_rounded,
                        size: 18,
                      ),
                      label: Text(
                        s.update,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  TextButton.icon(
                    onPressed: onTest,
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: Text(s.test),
                  ),
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    tooltip: s.more,
                    icon: Icon(Icons.more_vert_rounded, color: p.muted),
                    onSelected: (v) => switch (v) {
                      'bench' => onBench(),
                      'settings' => onSettings?.call(),
                      _ => onRemove(),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'bench',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.speed_rounded),
                          title: Text(s.benchTitle),
                        ),
                      ),
                      if (onSettings != null)
                        PopupMenuItem(
                          value: 'settings',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.tune_rounded),
                            title: Text(s.engineSettings),
                          ),
                        ),
                      PopupMenuItem(
                        value: 'remove',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.delete_outline_rounded,
                            color: p.bad,
                          ),
                          title: Text(s.remove, style: TextStyle(color: p.bad)),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (note != null)
            Container(
              color: (noteOk ? p.good : p.bad).withAlpha(26),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Icon(
                    noteOk ? Icons.check_circle_rounded : Icons.error_rounded,
                    size: 16,
                    color: noteOk ? p.good : p.bad,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note!,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: noteOk ? p.good : p.bad,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color colour;

  const _Tag(this.text, {required this.colour});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colour.withAlpha(28),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colour.withAlpha(70)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: colour,
        ),
      ),
    );
  }
}

/// Copies a link (the app has no browser plugin, on purpose: no extra
/// permissions).
class _LinkButton extends StatelessWidget {
  final String label;
  final String url;

  const _LinkButton({required this.label, required this.url});

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: p.muted),
      onPressed: () {
        unawaited(Clipboard.setData(ClipboardData(text: url)));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(url), duration: const Duration(seconds: 2)),
        );
      },
      icon: const Icon(Icons.link_rounded, size: 18),
      label: Text(label),
    );
  }
}

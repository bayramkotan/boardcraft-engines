// The catalogue: the engine server (Android) or the registry (desktop),
// updates waiting, search and filters, and a card per engine. A card
// installs, updates and tests in place; tapping it opens the engine's own
// page.

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../host.dart';
import '../prefs.dart';
import 'assistant_page.dart';
import 'engine_page.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class EnginesPage extends StatefulWidget {
  const EnginesPage({super.key, required this.model});

  final EnginesModel model;

  @override
  State<EnginesPage> createState() => _EnginesPageState();
}

class _EnginesPageState extends State<EnginesPage> {
  EnginesModel get m => widget.model;
  S get s => S.instance;
  String _filter = 'all';
  String _query = '';
  bool _installedOnly = false;

  void _open(EngineEntry e) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EnginePage(model: m, entry: e),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final catalog = m.catalog;
    if (catalog == null) {
      return Center(child: CircularProgressIndicator(color: p.accent));
    }
    final store = m.store;
    final all = m.engines;
    final games = <String>{for (final e in all) ...e.games.keys}.toList();
    final q = _query.toLowerCase();
    final shown = [
      for (final e in all)
        if ((!_installedOnly || store.installed(e) != null) &&
            // Closed-source engines can be hidden in the settings (an
            // installed one always shows).
            (Prefs.instance.showClosed ||
                e.kind != 'free' ||
                store.installed(e) != null) &&
            (_filter == 'all' ||
                (_filter == 'ai' ? e.ai : e.games.containsKey(_filter))) &&
            (q.isEmpty ||
                '${e.name} ${e.author} ${e.id}'.toLowerCase().contains(q)))
          e,
    ];
    final installedCount = m.installedEngines.length;
    final updates = store.updatable(catalog);
    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: p.accent,
        onRefresh: m.refresh,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: PageWidth(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Header(
                        count:
                            '${s.engineCount(all.length, installedCount)}'
                            '${installedCount > 0 ? ' · ${formatBytes(store.usedBytes(catalog))}' : ''}',
                        refreshing: m.refreshing,
                        onRefresh: m.refresh,
                      ),
                      const SizedBox(height: 18),
                      if (EngineHost.supported)
                        _ServerCard(model: m)
                      else
                        _RegistryCard(path: store.registryFile.path),
                      if (updates.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _UpdatesBanner(
                          count: updates.length,
                          busy: m.busy.isNotEmpty,
                          onUpdate: m.updateAll,
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickCard(
                              icon: Icons.assistant_rounded,
                              title: s.assistant,
                              sub: s.assistantSub,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => AssistantPage(model: m),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickCard(
                              icon: Icons.leaderboard_rounded,
                              title: s.compareEngines,
                              sub: s.compareSub,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => RatingsPage(model: m),
                                ),
                              ),
                            ),
                          ),
                        ],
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
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: p.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: p.border),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _FilterChip(
                              label: s.installed,
                              icon: Icons.check_circle_outline_rounded,
                              selected: _installedOnly,
                              onTap: () => setState(
                                () => _installedOnly = !_installedOnly,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 22,
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              color: p.border,
                            ),
                            for (final g in [
                              'all',
                              if (all.any((e) => e.ai)) 'ai',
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
            if (shown.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Text(
                    s.nothingFound,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: p.muted),
                  ),
                ),
              ),
            SliverList.builder(
              itemCount: shown.length,
              itemBuilder: (context, i) {
                final e = shown[i];
                return PageWidth(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                    child: EngineCard(
                      model: m,
                      entry: e,
                      onOpen: () => _open(e),
                    ),
                  ),
                );
              },
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String count;
  final bool refreshing;
  final VoidCallback onRefresh;

  const _Header({
    required this.count,
    required this.refreshing,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Image.asset('assets/icon.png', width: 50, height: 50),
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
                  letterSpacing: -0.5,
                  color: p.text,
                ),
              ),
              const SizedBox(height: 3),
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
  const _ServerCard({required this.model});

  final EnginesModel model;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final on = model.hostOn;
    final colour = on ? p.good : p.muted;
    return Panel(
      highlight: on ? p.good : null,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        children: [
          Pulse(colour: colour, active: on),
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
                  '${s.serverHint} 127.0.0.1:$hostPort',
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          on
              ? OutlinedButton.icon(
                  onPressed: () => model.setHost(false),
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  label: Text(s.stop),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: p.bad,
                    side: BorderSide(color: p.bad.withAlpha(140)),
                  ),
                )
              : FilledButton.icon(
                  onPressed: () => model.setHost(true),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(s.start),
                  style: FilledButton.styleFrom(backgroundColor: p.good),
                ),
        ],
      ),
    );
  }
}

class _RegistryCard extends StatelessWidget {
  const _RegistryCard({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Row(
        children: [
          Icon(Icons.hub_rounded, color: p.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.desktopHint,
                  style: TextStyle(fontSize: 12.5, color: p.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  path,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle.copyWith(color: p.text, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: s.openFolder,
            onPressed: () => EnginesModel.openFolder(
              path.substring(0, path.lastIndexOf(RegExp(r'[\\/]'))),
            ),
            icon: Icon(Icons.folder_open_rounded, color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _UpdatesBanner extends StatelessWidget {
  const _UpdatesBanner({
    required this.count,
    required this.busy,
    required this.onUpdate,
  });

  final int count;
  final bool busy;
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Panel(
      highlight: p.accent,
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      child: Row(
        children: [
          Icon(Icons.new_releases_rounded, color: p.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              s.updatesWaiting(count),
              style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
            ),
          ),
          FilledButton(
            onPressed: busy ? null : onUpdate,
            child: Text(s.updateAll),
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
  final IconData? icon;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: selected ? p.onAccent : p.muted),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: selected ? p.onAccent : p.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One engine in the list.
class EngineCard extends StatelessWidget {
  const EngineCard({
    super.key,
    required this.model,
    required this.entry,
    required this.onOpen,
  });

  final EnginesModel model;
  final EngineEntry entry;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final store = model.store;
    final inst = store.installed(entry);
    final busy = model.busy.containsKey(entry.id);
    final progress = model.busy[entry.id];
    final updatable = store.updateAvailable(entry);
    final note = model.notes[entry.id];
    final working = model.working.contains(entry.id);
    return Panel(
      padding: EdgeInsets.zero,
      highlight: inst != null ? p.accent : null,
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EngineMonogram(entry),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        entry.isCustom ? s.ownEngine : entry.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: p.muted),
                      ),
                      if (!entry.isCustom) ...[
                        const SizedBox(height: 8),
                        Text(
                          entry.about(s.tr),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: p.text, height: 1.4),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          if (entry.ai)
                            Tag(s.ai, colour: p.good, icon: Icons.auto_awesome),
                          for (final g in entry.games.keys)
                            Tag(s.game(g), colour: p.accent),
                          if (!entry.isCustom)
                            Tag(entry.license, colour: p.muted),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: p.muted),
              ],
            ),
          ),
          if (busy || working)
            LinearProgressIndicator(
              value: busy ? progress : null,
              minHeight: 3,
              color: p.accent,
              backgroundColor: p.border,
            )
          else
            Divider(height: 1, color: p.border),
          Container(
            color: p.raised,
            padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
            child: Row(
              children: [
                if (inst != null)
                  Expanded(
                    child: Row(
                      children: [
                        Icon(
                          updatable
                              ? Icons.new_releases_rounded
                              : Icons.check_circle_rounded,
                          size: 16,
                          color: updatable ? p.accent : p.good,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            updatable
                                ? s.updateReady
                                : '${s.installed} · ${formatBytes(inst.bytes)}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: updatable ? p.accent : p.good,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  const Spacer(),
                if (busy) ...[
                  Text(
                    progress == null
                        ? s.downloading
                        : '${s.downloading} ${(progress * 100).round()}%',
                    style: TextStyle(color: p.muted, fontSize: 13),
                  ),
                  IconButton(
                    tooltip: s.cancel,
                    onPressed: () => model.cancel(entry),
                    icon: Icon(Icons.close_rounded, color: p.bad, size: 20),
                  ),
                ] else if (!model.supported(entry))
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    child: Text(
                      s.notForDevice,
                      style: TextStyle(color: p.muted, fontSize: 13),
                    ),
                  )
                else if (inst == null)
                  FilledButton.icon(
                    onPressed: () => model.install(entry),
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: Text(
                      s.install,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  )
                else ...[
                  if (updatable)
                    FilledButton.icon(
                      onPressed: () => model.install(entry),
                      icon: const Icon(
                        Icons.system_update_alt_rounded,
                        size: 18,
                      ),
                      label: Text(s.update),
                    ),
                  TextButton.icon(
                    onPressed: working ? null : () => model.test(entry),
                    icon: const Icon(Icons.bolt_rounded, size: 18),
                    label: Text(s.test),
                  ),
                ],
              ],
            ),
          ),
          if (note != null) NoteBar(note.$1, ok: note.$2),
        ],
      ),
    );
  }
}

/// The last word of an engine: answered, speed, failed.
class NoteBar extends StatelessWidget {
  const NoteBar(this.text, {super.key, required this.ok});

  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = ok ? p.good : p.bad;
    return Container(
      color: c.withAlpha(26),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Icon(
            ok ? Icons.check_circle_rounded : Icons.error_rounded,
            size: 16,
            color: c,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12.5, color: c)),
          ),
        ],
      ),
    );
  }
}

/// A wide button with an icon, a title and one line under it.
class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
  });

  final IconData icon;
  final String title, sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: p.accent.withAlpha(40),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: p.accent, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
                ),
                Text(
                  sub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: p.muted, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

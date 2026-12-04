// One engine's own page: what it is, its state on this device and every
// tool for it — options, console, the connection guide, the guides for
// other apps, the speed test — with its files and links.

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../host.dart';
import '../store.dart';
import 'apps_guide.dart';
import 'connect_sheet.dart';
import 'engines_page.dart';
import 'model.dart';
import 'options_page.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class EnginePage extends StatelessWidget {
  const EnginePage({super.key, required this.model, required this.entry});

  final EnginesModel model;
  final EngineEntry entry;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) => _build(context),
    );
  }

  Future<void> _remove(BuildContext context) async {
    final s = S.instance;
    final p = Palette.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(entry.name),
        content: Text(entry.isCustom ? s.confirmRemoveOwn : s.confirmRemove),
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
    await model.remove(entry);
    if (entry.isCustom && context.mounted) Navigator.of(context).maybePop();
  }

  Widget _build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final store = model.store;
    final inst = store.installed(entry);
    final busy = model.busy.containsKey(entry.id);
    final progress = model.busy[entry.id];
    final working = model.working.contains(entry.id);
    final updatable = store.updateAvailable(entry);
    final note = model.notes[entry.id];
    final info = store.cachedInfo(entry);
    final changed = store.engineOptions(entry).length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(entry.name),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          0,
          4,
          0,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      EngineMonogram(entry, size: 64),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.name,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: p.text,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.isCustom ? s.ownEngine : entry.author,
                              style: TextStyle(color: p.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!entry.isCustom) ...[
                    const SizedBox(height: 14),
                    Text(
                      entry.about(s.tr),
                      style: TextStyle(
                        color: p.text,
                        height: 1.5,
                        fontSize: 15,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      if (entry.ai)
                        Tag(s.ai, colour: p.good, icon: Icons.auto_awesome),
                      for (final g in entry.games.entries)
                        Tag(
                          '${s.game(g.key)} · ${protocolFamily(g.value.protocol)}',
                          colour: p.accent,
                        ),
                      if (!entry.isCustom) ...[
                        Tag(
                          entry.kind == 'open' ? s.openSource : s.freeware,
                          colour: p.muted,
                        ),
                        Tag(entry.license, colour: p.muted),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  // State and the main actions.
                  Panel(
                    padding: EdgeInsets.zero,
                    highlight: inst != null ? p.accent : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                          child: Row(
                            children: [
                              Icon(
                                inst == null
                                    ? Icons.cloud_download_outlined
                                    : updatable
                                    ? Icons.new_releases_rounded
                                    : Icons.check_circle_rounded,
                                color: inst == null
                                    ? p.muted
                                    : updatable
                                    ? p.accent
                                    : p.good,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      inst == null
                                          ? (model.supported(entry)
                                                ? s.notInstalled
                                                : s.notForDevice)
                                          : updatable
                                          ? s.updateReady
                                          : s.installed,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: p.text,
                                      ),
                                    ),
                                    if (inst != null)
                                      Text(
                                        [
                                          formatBytes(inst.bytes),
                                          if (info != null &&
                                              info.name.isNotEmpty)
                                            info.name,
                                        ].join(' · '),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          color: p.muted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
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
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (busy)
                                OutlinedButton.icon(
                                  onPressed: () => model.cancel(entry),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    progress == null
                                        ? s.cancel
                                        : '${s.cancel} · ${(progress * 100).round()}%',
                                  ),
                                )
                              else if (inst == null && model.supported(entry))
                                FilledButton.icon(
                                  onPressed: () => model.install(entry),
                                  icon: const Icon(
                                    Icons.download_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.install),
                                )
                              else if (updatable)
                                FilledButton.icon(
                                  onPressed: () => model.install(entry),
                                  icon: const Icon(
                                    Icons.system_update_alt_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.update),
                                ),
                              if (inst != null) ...[
                                OutlinedButton.icon(
                                  onPressed: working
                                      ? null
                                      : () => model.test(entry),
                                  icon: const Icon(
                                    Icons.bolt_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.test),
                                ),
                                OutlinedButton.icon(
                                  onPressed: working
                                      ? null
                                      : () => model.bench(entry),
                                  icon: const Icon(
                                    Icons.speed_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.benchTitle),
                                ),
                                OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: p.bad,
                                  ),
                                  onPressed: busy
                                      ? null
                                      : () => _remove(context),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                  ),
                                  label: Text(s.remove),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (note != null) NoteBar(note.$1, ok: note.$2),
                      ],
                    ),
                  ),
                  SectionTitle(s.tools, icon: Icons.handyman_rounded),
                  LayoutBuilder(
                    builder: (context, c) {
                      final cols = c.maxWidth >= 560 ? 4 : 2;
                      final tiles = [
                        _ToolTile(
                          icon: Icons.tune_rounded,
                          title: s.options,
                          sub: !EngineStore.hasOptions(entry)
                              ? s.noOptionsShort
                              : changed > 0
                              ? s.optionsChanged(changed)
                              : s.optionsSub,
                          enabled:
                              inst != null && EngineStore.hasOptions(entry),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  OptionsPage(model: model, entry: entry),
                            ),
                          ),
                        ),
                        _ToolTile(
                          icon: Icons.terminal_rounded,
                          title: s.navConsole,
                          sub: s.consoleSub,
                          enabled: inst != null,
                          onTap: () {
                            model.openConsole(entry);
                            Navigator.of(context).popUntil((r) => r.isFirst);
                          },
                        ),
                        _ToolTile(
                          icon: Icons.cable_rounded,
                          title: s.connect,
                          sub: s.connectSub,
                          onTap: () => showConnectSheet(context, store, entry),
                        ),
                        _ToolTile(
                          icon: Icons.apps_rounded,
                          title: s.otherApps,
                          sub: s.otherAppsSub,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  AppsGuidePage(store: store, entry: entry),
                            ),
                          ),
                        ),
                      ];
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: cols == 4 ? 1.05 : 1.35,
                        children: tiles,
                      );
                    },
                  ),
                  if (inst != null) ...[
                    // The quickest way into any other program.
                    SectionTitle(s.useElsewhere, icon: Icons.ios_share_rounded),
                    Panel(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                            child: Text(
                              EngineStore.launchersSupported
                                  ? s.useElsewhereDesktop
                                  : s.useElsewhereAndroid,
                              style: TextStyle(
                                color: Palette.of(context).muted,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                          if (EngineStore.launchersSupported &&
                              store.launcherOf(entry).existsSync())
                            _InfoRow(
                              label: s.launcher,
                              value: store.launcherOf(entry).path,
                              mono: true,
                            ),
                          _InfoRow(
                            label: s.protocolLabel,
                            value: {
                              for (final g in entry.games.values)
                                protocolTitle(g.protocol),
                            }.join(', '),
                          ),
                          if (!EngineStore.launchersSupported) ...[
                            _InfoRow(
                              label: s.serverAddress,
                              value: '127.0.0.1:$hostPort',
                              mono: true,
                            ),
                            _InfoRow(
                              label: s.serverCommand,
                              value: 'run ${entry.id}',
                              mono: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  SectionTitle(s.details, icon: Icons.info_outline_rounded),
                  Panel(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        if (inst != null)
                          _InfoRow(
                            label: s.connectProgram,
                            value: inst.path,
                            mono: true,
                          ),
                        if (entry.args.isNotEmpty)
                          _InfoRow(
                            label: s.arguments,
                            value: store.argsFor(entry).join(' '),
                            mono: true,
                          ),
                        if (info != null && info.author.isNotEmpty)
                          _InfoRow(label: s.authorLabel, value: info.author),
                        if (entry.build.isNotEmpty)
                          _InfoRow(label: s.buildLabel, value: entry.build),
                        if (entry.homepage.isNotEmpty)
                          _InfoRow(label: s.homepage, value: entry.homepage),
                        if (entry.source.isNotEmpty)
                          _InfoRow(label: s.source, value: entry.source),
                        if (entry.data.isNotEmpty)
                          _InfoRow(
                            label: s.dataFiles,
                            value: entry.data.keys.join(', '),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Panel(
        padding: const EdgeInsets.all(14),
        onTap: enabled ? onTap : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: p.accent.withAlpha(36),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: p.accent, size: 21),
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
            ),
            const SizedBox(height: 2),
            Text(
              sub,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: p.muted, height: 1.3),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.mono = false});

  final String label;
  final String value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return InkWell(
      onTap: () => copyText(context, value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                label,
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: mono
                    ? monoStyle.copyWith(color: p.text, fontSize: 12)
                    : TextStyle(color: p.text, fontSize: 13.5),
              ),
            ),
            Icon(Icons.copy_rounded, size: 15, color: p.muted),
          ],
        ),
      ),
    );
  }
}

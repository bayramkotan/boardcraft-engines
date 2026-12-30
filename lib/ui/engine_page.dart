// One engine's own page: its board with a few moves of play, what the
// engine is, its state on this device and every tool for it — options,
// console, the connection guide, the guides for other apps, the speed
// test — with its files and links. On wide screens it stands beside the
// list of engines.

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../host.dart';
import '../store.dart';
import 'apps_guide.dart';
import 'boards.dart';
import 'connect_sheet.dart';
import 'engines_page.dart';
import 'model.dart';
import 'options_page.dart';
import 'palette.dart';
import 'ratings.dart';
import 'sites_page.dart';
import 'strings.dart';
import 'widgets.dart';

class EnginePage extends StatelessWidget {
  const EnginePage({super.key, required this.model, required this.entry});

  final EnginesModel model;
  final EngineEntry entry;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: EngineView(model: model, entry: entry),
  );
}

class EngineView extends StatefulWidget {
  const EngineView({
    super.key,
    required this.model,
    required this.entry,
    this.game,
    this.inset = false,
  });

  final EnginesModel model;
  final EngineEntry entry;

  /// The board to begin with; the engine's first game when null.
  final String? game;

  /// Beside the list, on the surface colour.
  final bool inset;

  @override
  State<EngineView> createState() => _EngineViewState();
}

class _EngineViewState extends State<EngineView> {
  String? _game;

  EnginesModel get model => widget.model;
  EngineEntry get entry => widget.entry;

  @override
  void didUpdateWidget(EngineView old) {
    super.didUpdateWidget(old);
    if (old.game != widget.game) _game = null;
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
            style: FilledButton.styleFrom(
              backgroundColor: p.bad,
              foregroundColor: p.bg,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(s.remove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await model.remove(entry);
    if (entry.isCustom && !widget.inset && context.mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) =>
        LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth)),
  );

  Widget _build(BuildContext context, double width) {
    final p = Palette.of(context);
    final wide = width >= 640;
    final pad = wide ? 32.0 : 20.0;
    final games = entry.games.keys.toList();
    final game = _game ?? widget.game ?? games.firstOrNull ?? 'chess';
    final size = wide ? (width * 0.4).clamp(250.0, 380.0) : 236.0;

    final board = Column(
      children: [
        SizedBox(
          height: wide ? null : size,
          child: Center(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(size * 0.05),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x59000000),
                    blurRadius: 30,
                    offset: Offset(0, 14),
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: GameBoard(
                  game,
                  key: ValueKey(game),
                  size: size,
                  live: true,
                  radius: size * 0.05,
                ),
              ),
            ),
          ),
        ),
        if (games.length > 1) ...[
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final g in games)
                Tooltip(
                  message: S.instance.game(g),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _game = g),
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: g == game ? p.accent : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: GameBoard(g, size: 34, square: true, radius: 7),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );

    return ListView(
      padding: EdgeInsetsDirectional.fromSTEB(
        pad,
        widget.inset ? 32 : 6,
        pad,
        28 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: size, child: board),
                    const SizedBox(width: 32),
                    Expanded(child: _intro(context)),
                  ],
                )
              else ...[
                board,
                const SizedBox(height: 26),
                _intro(context),
              ],
              ..._rest(context),
            ],
          ),
        ),
      ],
    );
  }

  /// The name, what it is and what can be done now.
  Widget _intro(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final inst = model.store.installed(entry);
    final busy = model.busy.containsKey(entry.id);
    final progress = model.busy[entry.id];
    final working = model.working.contains(entry.id);
    final updatable = model.store.updateAvailable(entry);
    final note = model.notes[entry.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(entry.name, style: titleStyle(24, p.text)),
        const SizedBox(height: 6),
        Text(
          entry.isCustom ? s.ownEngine : entry.author,
          style: TextStyle(color: p.muted, fontSize: 14.5),
        ),
        if (!entry.isCustom) ...[
          const SizedBox(height: 14),
          MixedText(
            entry.about(s.tr),
            style: TextStyle(color: p.text, height: 1.55, fontSize: 15.5),
          ),
        ],
        const SizedBox(height: 18),
        if (busy) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              color: p.accent,
              backgroundColor: p.raised,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  progress == null
                      ? s.downloading
                      : '${s.downloading} ${(progress * 100).round()}%',
                  style: TextStyle(color: p.muted),
                ),
              ),
              TextButton(
                onPressed: () => model.cancel(entry),
                child: Text(s.cancel),
              ),
            ],
          ),
        ] else
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (inst == null && model.supported(entry))
                FilledButton.icon(
                  onPressed: () => model.install(entry),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(s.install),
                )
              else if (updatable)
                FilledButton.icon(
                  onPressed: () => model.install(entry),
                  icon: const Icon(Icons.system_update_alt_rounded, size: 20),
                  label: Text(s.update),
                ),
              if (inst != null) ...[
                if (!updatable)
                  FilledButton.icon(
                    onPressed: () {
                      model.openConsole(entry);
                      if (!widget.inset) {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      }
                    },
                    icon: const Icon(Icons.terminal_rounded, size: 20),
                    label: Text(s.openConsole),
                  ),
                OutlinedButton.icon(
                  onPressed: working ? null : () => model.test(entry),
                  icon: const Icon(Icons.bolt_rounded, size: 20),
                  label: Text(s.test),
                ),
                OutlinedButton.icon(
                  onPressed: working ? null : () => model.bench(entry),
                  icon: const Icon(Icons.speed_rounded, size: 20),
                  label: Text(s.benchTitle),
                ),
              ],
              if (inst == null && !model.supported(entry))
                Text(s.notForDevice, style: TextStyle(color: p.muted)),
            ],
          ),
        if (note != null) ...[
          const SizedBox(height: 14),
          NoteBar(note.$1, ok: note.$2),
        ],
      ],
    );
  }

  List<Widget> _rest(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final store = model.store;
    final inst = store.installed(entry);
    final info = store.cachedInfo(entry);
    final changed = store.engineOptions(entry).length;
    final options = EngineStore.hasOptions(entry);
    final own = [
      for (final r in ownRatings)
        if (r.id == entry.id) r,
    ]..sort((a, b) => b.elo.compareTo(a.elo));
    final chess = chessRatings.where((r) => r.id == entry.id).firstOrNull;
    final paper = widget.inset ? p.bg : p.surface;
    final line = Divider(height: 1, indent: 54, color: p.border);

    Widget box(List<Widget> children) => Material(
      color: paper,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return [
      if (own.isNotEmpty) ...[
        SectionTitle(s.strength),
        for (final r in own) _StrengthBar(rating: r, top: own.first.elo),
      ],
      SectionTitle(s.tools),
      box([
        LinkRow(
          icon: Icons.tune_rounded,
          title: s.options,
          sub: !options
              ? s.noOptionsShort
              : changed > 0
              ? s.optionsChanged(changed)
              : s.optionsSub,
          enabled: inst != null && options,
          onTap: () =>
              openPage(context, (_) => OptionsPage(model: model, entry: entry)),
        ),
        line,
        LinkRow(
          icon: Icons.apps_rounded,
          title: s.otherApps,
          sub: s.otherAppsSub,
          onTap: () => openPage(
            context,
            (_) => AppsGuidePage(store: store, entry: entry),
          ),
        ),
        line,
        LinkRow(
          icon: Icons.cable_rounded,
          title: s.connect,
          sub: s.connectSub,
          onTap: () => showConnectSheet(context, store, entry),
        ),
      ]),
      if (inst != null) ...[
        // The quickest way into any other program.
        SectionTitle(s.useElsewhere),
        Text(
          EngineStore.launchersSupported
              ? s.useElsewhereDesktop
              : s.useElsewhereAndroid,
          style: TextStyle(color: p.muted, height: 1.5),
        ),
        const SizedBox(height: 12),
        box([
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
              for (final g in entry.games.values) protocolTitle(g.protocol),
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
        ]),
      ],
      SectionTitle(s.details),
      box([
        if (chess != null)
          _InfoRow(label: s.strength, value: 'CCRL Blitz ${chess.elo}'),
        if (!entry.isCustom)
          _InfoRow(
            label: s.licenceLabel,
            value:
                '${entry.license}'
                ' (${entry.kind == 'open' ? s.openSource : s.freeware})',
          ),
        if (inst != null)
          _InfoRow(label: s.sizeLabel, value: formatBytes(inst.bytes)),
        if (info != null && info.name.isNotEmpty)
          _InfoRow(label: s.nameLabel, value: info.name),
        if (entry.build.isNotEmpty)
          _InfoRow(label: s.buildLabel, value: entry.build),
        if (inst != null)
          _InfoRow(label: s.connectProgram, value: inst.path, mono: true),
        if (entry.args.isNotEmpty)
          _InfoRow(
            label: s.arguments,
            value: store.argsFor(entry).join(' '),
            mono: true,
          ),
        if (entry.homepage.isNotEmpty)
          _InfoRow(label: s.homepage, value: entry.homepage, web: true),
        if (entry.source.isNotEmpty)
          _InfoRow(label: s.source, value: entry.source, web: true),
        if (entry.data.isNotEmpty)
          _InfoRow(label: s.dataFiles, value: entry.data.keys.join(', ')),
      ]),
      if (inst != null) ...[
        const SizedBox(height: 18),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: p.bad),
            onPressed: model.busy.containsKey(entry.id)
                ? null
                : () => _remove(context),
            icon: const Icon(Icons.delete_outline_rounded, size: 20),
            label: Text(s.remove),
          ),
        ),
      ],
    ];
  }
}

/// One game of a BoardCraft engine: how far it has come since the first
/// measured version.
class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.rating, required this.top});

  final Rating rating;
  final int top;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final gain = rating.elo - ownStart;
    final span = (top - ownStart).clamp(1, 1 << 20);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          GameBoard(rating.game, size: 40, square: true, radius: 9),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      rating.label.isEmpty
                          ? S.instance.game(rating.game)
                          : rating.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    Text(
                      S.instance.sinceFirst(gain),
                      style: TextStyle(color: p.muted, fontSize: 13.5),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: (gain / span).clamp(0.02, 1.0),
                    minHeight: 9,
                    color: p.accent,
                    backgroundColor: p.raised,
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.mono = false,
    this.web = false,
  });

  final String label;
  final String value;
  final bool mono;

  /// An address: a tap opens it; everything else is copied.
  final bool web;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return InkWell(
      onTap: () => web ? openOrCopy(context, value) : copyText(context, value),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 11, 14, 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 112,
              child: Text(label, style: TextStyle(color: p.muted)),
            ),
            Expanded(
              child: Text(
                value,
                textDirection: mono ? TextDirection.ltr : null,
                textAlign: mono && S.instance.rtl ? TextAlign.right : null,
                style: mono
                    ? monoStyle.copyWith(color: p.text, fontSize: 12.5)
                    : TextStyle(color: p.text, height: 1.4),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              web ? Icons.open_in_new_rounded : Icons.copy_rounded,
              size: 16,
              color: p.muted,
            ),
          ],
        ),
      ),
    );
  }
}

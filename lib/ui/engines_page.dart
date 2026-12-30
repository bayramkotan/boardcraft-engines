// The engines: a shelf with the boards they play on, and under it the
// engines of the board you pick, the installed ones first. A row installs,
// updates and tests in place; tapping it opens the engine's own page, which
// stands beside the list on wide screens.

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';

import '../catalog.dart';
import '../host.dart';
import '../prefs.dart';
import 'assistant_page.dart';
import 'boards.dart';
import 'engine_page.dart';
import 'game_pill.dart';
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

  String get _filter => m.filter;
  String _query = '';

  /// The engine beside the list on wide screens.
  String? _picked;

  void _open(EngineEntry e, bool beside) {
    if (beside) {
      setState(() => _picked = e.id);
    } else {
      openPage(context, (_) => EnginePage(model: m, entry: e));
    }
  }

  /// The engines of [filter], as the settings and the search allow.
  List<EngineEntry> _engines(String filter, [String q = '']) => [
    for (final e in m.engines)
      if ((Prefs.instance.showClosed ||
              e.kind != 'free' ||
              m.store.installed(e) != null) &&
          (filter == 'all' ||
              (filter == 'ai' ? e.ai : e.games.containsKey(filter))) &&
          (q.isEmpty ||
              '${e.name} ${e.author} ${e.id}'.toLowerCase().contains(q)))
        e,
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (m.catalog == null) {
      return Center(child: CircularProgressIndicator(color: p.accent));
    }
    return LayoutBuilder(
      builder: (context, box) {
        final beside = box.maxWidth >= 900;
        final shown = _engines(_filter, _query.trim().toLowerCase());
        final list = _list(shown, beside);
        if (!beside) return list;
        final picked =
            shown.where((e) => e.id == _picked).firstOrNull ??
            shown.where((e) => m.store.installed(e) != null).firstOrNull ??
            shown.firstOrNull;
        return Row(
          children: [
            SizedBox(width: (box.maxWidth * 0.38).clamp(400, 480), child: list),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(0, 14, 14, 14),
                child: Material(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: picked == null
                      ? Center(
                          child: Text(
                            s.pickEngine,
                            style: TextStyle(color: p.muted),
                          ),
                        )
                      : EngineView(
                          key: ValueKey(picked.id),
                          model: m,
                          entry: picked,
                          game: picked.games.containsKey(_filter)
                              ? _filter
                              : null,
                          inset: true,
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _list(List<EngineEntry> shown, bool beside) {
    final p = Palette.of(context);
    final store = m.store;
    final all = m.engines;
    final games = <String>{for (final e in all) ...e.games.keys}.toList();
    final here = [
      for (final e in shown)
        if (store.installed(e) != null) e,
    ];
    final rest = [
      for (final e in shown)
        if (store.installed(e) == null) e,
    ];
    final updates = store.updatable(m.catalog!);
    final pad = beside ? 24.0 : 20.0;
    final picked = beside
        ? (shown.any((e) => e.id == _picked)
              ? _picked
              : (here.firstOrNull ?? shown.firstOrNull)?.id)
        : null;

    Widget group(String title, List<EngineEntry> list) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(pad, 22, pad, 6),
          child: Text(title, style: titleStyle(14, p.text)),
        ),
        for (final e in list)
          EngineRow(
            model: m,
            entry: e,
            picked: e.id == picked,
            inset: pad - 12,
            onOpen: () => _open(e, beside),
          ),
      ],
    );

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: p.accent,
        onRefresh: m.refresh,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            PageWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(pad, 20, 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // On a wide window the name stands in the bar.
                              Text(
                                MediaQuery.sizeOf(context).width >= 840
                                    ? s.navEngines
                                    : s.appTitle,
                                style: titleStyle(19, p.text),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                s.engineCount(
                                  all.length,
                                  m.installedEngines.length,
                                ),
                                style: TextStyle(color: p.muted, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: beside ? 190 : 150,
                          ),
                          child: GamePill(
                            games: [
                              'all',
                              ...games,
                              if (all.any((e) => e.ai)) 'ai',
                            ],
                            value: _filter,
                            onChoose: m.showGame,
                          ),
                        ),
                        if (!EngineHost.supported)
                          IconButton(
                            tooltip: s.openFolder,
                            onPressed: () =>
                                EnginesModel.openFolder(store.root.path),
                            icon: Icon(
                              Icons.folder_open_rounded,
                              color: p.muted,
                            ),
                          ),
                        IconButton(
                          tooltip: s.refresh,
                          onPressed: m.refreshing ? null : m.refresh,
                          icon: m.refreshing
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
                    ),
                  ),
                  if (EngineHost.supported)
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(pad, 16, pad, 0),
                      child: _ServerStrip(model: m),
                    ),
                  if (m.oldApp)
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(pad, 12, pad, 0),
                      child: _OldAppStrip(model: m),
                    ),
                  if (updates.isNotEmpty)
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(pad, 12, pad, 0),
                      child: _UpdatesStrip(
                        count: updates.length,
                        busy: m.busy.isNotEmpty,
                        onUpdate: m.updateAll,
                      ),
                    ),
                  const SizedBox(height: 18),
                  _Shelf(
                    games: games,
                    ai: all.any((e) => e.ai),
                    selected: _filter,
                    pad: pad,
                    onSelect: (g) => m.showGame(g == _filter ? 'all' : g),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(pad, 14, pad, 0),
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: TextStyle(color: p.text),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: s.search,
                        prefixIcon: Icon(Icons.search_rounded, color: p.muted),
                        border: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  if (shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(40),
                      child: Text(
                        s.nothingFound,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted),
                      ),
                    ),
                  if (here.isNotEmpty) group(s.installed, here),
                  if (rest.isNotEmpty) group(s.canInstall, rest),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(pad, 24, pad, 0),
                    child: Panel(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          LinkRow(
                            icon: Icons.ios_share_rounded,
                            title: s.useAnEngine,
                            sub: s.assistantSub,
                            onTap: () => openPage(
                              context,
                              (_) => AssistantPage(model: m),
                            ),
                          ),
                          Divider(height: 1, indent: 54, color: p.border),
                          LinkRow(
                            icon: Icons.leaderboard_rounded,
                            title: s.compareEngines,
                            sub: s.compareSub,
                            onTap: () =>
                                openPage(context, (_) => RatingsPage(model: m)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The boards, side by side: tap one for its engines.
class _Shelf extends StatefulWidget {
  const _Shelf({
    required this.games,
    required this.ai,
    required this.selected,
    required this.pad,
    required this.onSelect,
  });

  final List<String> games;
  final bool ai;
  final String selected;
  final double pad;
  final ValueChanged<String> onSelect;

  @override
  State<_Shelf> createState() => _ShelfState();
}

class _ShelfState extends State<_Shelf> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _by(double d) => _scroll.animateTo(
    (_scroll.offset + d).clamp(0, _scroll.position.maxScrollExtent),
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutCubic,
  );

  /// An arrow at the end that has more boards (for a mouse).
  Widget _arrow(bool right) => ListenableBuilder(
    listenable: _scroll,
    builder: (context, _) {
      final p = Palette.of(context);
      final more =
          _scroll.hasClients &&
          _scroll.position.hasContentDimensions &&
          (right
              ? _scroll.offset < _scroll.position.maxScrollExtent - 4
              : _scroll.offset > 4);
      if (!more) return const SizedBox();
      return Align(
        alignment: right
            ? AlignmentDirectional.topEnd
            : AlignmentDirectional.topStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 27, 4, 0),
          child: Material(
            color: p.raised,
            elevation: 3,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _by(right ? 280 : -280),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  right
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  size: 24,
                  color: p.text,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  void initState() {
    super.initState();
    // The arrows need the first layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = S.instance;
    final text = MediaQuery.textScalerOf(context).scale(12.5);
    return SizedBox(
      height: 98 + text * 2.9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.stylus,
                PointerDeviceKind.trackpad,
              },
            ),
            child: ListView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: widget.pad - 6),
              children: [
                _tile(context, 'all', s.all),
                for (final g in widget.games) _tile(context, g, s.game(g)),
                if (widget.ai) _tile(context, 'ai', s.ai),
              ],
            ),
          ),
          if (!EngineHost.supported) ...[_arrow(false), _arrow(true)],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, String id, String label) {
    final p = Palette.of(context);
    final on = id == widget.selected;
    const size = 82.0;
    final Widget board = switch (id) {
      'all' => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: size,
          height: size,
          child: GridView.count(
            padding: EdgeInsets.zero,
            crossAxisCount: 2,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final g in const ['shogi', 'morris', 'fanorona', 'chess'])
                GameBoard(g, size: size / 2, square: true, radius: 0),
            ],
          ),
        ),
      ),
      'ai' => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: p.raised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: CustomPaint(painter: _NetPainter(p.muted, p.accent)),
      ),
      _ => GameBoard(id, size: size, square: true, radius: 14),
    };
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => widget.onSelect(id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: on ? p.accent : Colors.transparent,
                    width: 2.5,
                  ),
                ),
                child: board,
              ),
              const SizedBox(height: 3),
              SizedBox(
                width: size + 6,
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.2,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w400,
                    color: on ? p.text : p.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small network: the engines that taught themselves.
class _NetPainter extends CustomPainter {
  _NetPainter(this.line, this.dot);

  final Color line, dot;

  @override
  bool shouldRepaint(_NetPainter o) => o.line != line || o.dot != dot;

  @override
  void paint(Canvas canvas, Size size) {
    const layers = [3, 4, 2];
    final w = size.width;
    Offset at(int l, int i) => Offset(
      w * (0.2 + 0.3 * l),
      w * (0.5 + 0.2 * (i - (layers[l] - 1) / 2)),
    );
    final stroke = Paint()
      ..color = line.withAlpha(110)
      ..strokeWidth = 1;
    for (var l = 0; l < 2; l++) {
      for (var i = 0; i < layers[l]; i++) {
        for (var j = 0; j < layers[l + 1]; j++) {
          canvas.drawLine(at(l, i), at(l + 1, j), stroke);
        }
      }
    }
    for (var l = 0; l < 3; l++) {
      for (var i = 0; i < layers[l]; i++) {
        canvas.drawCircle(at(l, i), w * 0.062, Paint()..color = dot);
      }
    }
  }
}

/// The engine server (Android): a lamp, its state and a switch.
class _ServerStrip extends StatelessWidget {
  const _ServerStrip({required this.model});

  final EnginesModel model;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final on = model.hostOn;
    return Panel(
      onTap: () => model.setHost(!on),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 10, 8),
      child: Row(
        children: [
          Pulse(colour: on ? p.good : p.muted, active: on),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  on ? s.serverOn : s.serverOff,
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.text),
                ),
                if (!on)
                  Text(
                    s.serverHint,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: p.muted,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(value: on, onChanged: model.setHost),
        ],
      ),
    );
  }
}

/// The app of before v0.1.30 (another id) still holds the server's port.
class _OldAppStrip extends StatelessWidget {
  const _OldAppStrip({required this.model});

  final EnginesModel model;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Panel(
      highlight: p.bad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.oldAppTitle,
            style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
          ),
          const SizedBox(height: 4),
          Text(s.oldAppBody, style: TextStyle(color: p.muted, height: 1.4)),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: model.removeOldApp,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: Text(s.remove),
          ),
        ],
      ),
    );
  }
}

class _UpdatesStrip extends StatelessWidget {
  const _UpdatesStrip({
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
      padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 9, 9),
      child: Row(
        children: [
          Expanded(
            child: Text(
              s.updatesWaiting(count),
              style: TextStyle(fontWeight: FontWeight.w600, color: p.text),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: busy ? null : onUpdate,
            child: Text(s.updateAll),
          ),
        ],
      ),
    );
  }
}

/// One engine in the list.
class EngineRow extends StatelessWidget {
  const EngineRow({
    super.key,
    required this.model,
    required this.entry,
    required this.onOpen,
    this.picked = false,
    this.inset = 8,
  });

  final EnginesModel model;
  final EngineEntry entry;
  final VoidCallback onOpen;
  final bool picked;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final store = model.store;
    final inst = store.installed(entry);
    final busy = model.busy.containsKey(entry.id);
    final updatable = store.updateAvailable(entry);
    final note = model.notes[entry.id];
    final can = model.supported(entry);
    final (String line, Color colour) = note != null
        ? (note.$1, note.$2 ? p.good : p.bad)
        : !can && inst == null
        ? (s.notForDevice, p.muted)
        : (entry.isCustom ? s.ownEngine : entry.about(s.tr), p.muted);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Material(
        color: picked ? p.raised : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
            child: Row(
              children: [
                Opacity(
                  opacity: can || inst != null ? 1 : 0.45,
                  child: EngineMonogram(entry, size: 44),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 1),
                      MixedText(
                        line,
                        maxLines: note != null ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.35,
                          color: colour,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (busy)
                  _Progress(
                    value: model.busy[entry.id],
                    onCancel: () => model.cancel(entry),
                  )
                else if (inst == null && can)
                  _RowButton(
                    label: s.install,
                    onTap: () => model.install(entry),
                  )
                else if (updatable)
                  _RowButton(
                    label: s.update,
                    strong: true,
                    onTap: () => model.install(entry),
                  )
                else if (inst != null)
                  model.working.contains(entry.id)
                      ? SizedBox(
                          width: 48,
                          child: Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: p.accent,
                              ),
                            ),
                          ),
                        )
                      : IconButton(
                          tooltip: s.test,
                          onPressed: () => model.test(entry),
                          icon: Icon(Icons.bolt_rounded, color: p.accent),
                        ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowButton extends StatelessWidget {
  const _RowButton({
    required this.label,
    required this.onTap,
    this.strong = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: strong ? p.accent : p.accent.withAlpha(36),
          foregroundColor: strong ? p.onAccent : p.accent,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          minimumSize: const Size(0, 38),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(11)),
          ),
        ),
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }
}

/// The ring of a running download; tapping it stops the download.
class _Progress extends StatelessWidget {
  const _Progress({required this.value, required this.onCancel});

  final double? value;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final v = value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (v != null)
          Text(
            '${(v * 100).round()}%',
            style: TextStyle(fontWeight: FontWeight.w600, color: p.text),
          ),
        IconButton(
          tooltip: S.instance.cancel,
          onPressed: onCancel,
          icon: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  value: v,
                  strokeWidth: 3,
                  color: p.accent,
                  backgroundColor: p.raised,
                ),
              ),
              Icon(Icons.close_rounded, size: 17, color: p.text),
            ],
          ),
        ),
      ],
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
    return Row(
      children: [
        Icon(
          ok ? Icons.check_circle_rounded : Icons.error_rounded,
          size: 18,
          color: c,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontWeight: FontWeight.w600, color: c),
          ),
        ),
      ],
    );
  }
}

// Two helpers opened from the Engines page:
//  - the assistant: which program do you use, which engine, then the
//    steps for exactly that pair with the engine's program and arguments
//    ready to copy;
//  - the comparison: the engines' strength on the public rating lists and
//    BoardCraft's own measurements, with the difference between any two
//    and the score it predicts.

import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../catalog.dart';
import 'apps_guide.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

/// The platform name the app guides use.
String get _here => Platform.isAndroid
    ? 'android'
    : Platform.isWindows
    ? 'windows'
    : Platform.isMacOS
    ? 'macos'
    : 'linux';

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key, required this.model});

  final EnginesModel model;

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  GuiApp? _app;
  EngineEntry? _engine;
  bool _allPlatforms = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final m = widget.model;
    final apps = [
      for (final a in guiApps)
        if (_allPlatforms || a.platforms.contains(_here)) a,
    ];
    final app = _app;
    final fitting = app == null
        ? const <EngineEntry>[]
        : [
            for (final e in m.installedEngines)
              if (appsFor(e).contains(app)) e,
          ];
    final engine = _engine != null && fitting.contains(_engine)
        ? _engine
        : (fitting.length == 1 ? fitting.first : null);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(s.assistant),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          0,
          4,
          0,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Hero(
                    icon: Icons.assistant_rounded,
                    title: s.assistantTitle,
                    body: s.assistantIntro,
                  ),
                  _StepHead(
                    n: 1,
                    title: s.assistantWhichApp,
                    done: app != null,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in apps)
                        _AppTile(
                          app: a,
                          selected: identical(a, app),
                          onTap: () => setState(() {
                            _app = a;
                            _engine = null;
                          }),
                        ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () =>
                          setState(() => _allPlatforms = !_allPlatforms),
                      icon: Icon(
                        _allPlatforms
                            ? Icons.filter_alt_rounded
                            : Icons.devices_other_rounded,
                        size: 18,
                      ),
                      label: Text(
                        _allPlatforms
                            ? s.assistantThisDevice
                            : s.assistantAllApps,
                      ),
                    ),
                  ),
                  if (app != null) ...[
                    _StepHead(
                      n: 2,
                      title: s.assistantWhichEngine,
                      done: engine != null,
                    ),
                    if (fitting.isEmpty)
                      Panel(
                        child: Row(
                          children: [
                            Icon(Icons.info_outline_rounded, color: p.muted),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                s.assistantNoEngine(app.name),
                                style: TextStyle(color: p.muted, height: 1.45),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final e in fitting)
                            ChoiceChip(
                              avatar: EngineMonogram(e, size: 22),
                              label: Text(e.name),
                              selected: identical(e, engine),
                              onSelected: (_) => setState(() => _engine = e),
                            ),
                        ],
                      ),
                  ],
                  if (app != null && engine != null) ...[
                    _StepHead(
                      n: 3,
                      title: s.assistantDoThis(app.name),
                      done: false,
                    ),
                    Panel(
                      highlight: p.accent,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            s.thisEngine,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: p.text,
                            ),
                          ),
                          const SizedBox(height: 6),
                          CodeBlock(
                            m.store.installed(engine)?.path ??
                                m.store.exeOf(engine).path,
                          ),
                          if (engine.args.isNotEmpty) ...[
                            Text(
                              s.arguments,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: p.text,
                              ),
                            ),
                            const SizedBox(height: 6),
                            CodeBlock(m.store.argsFor(engine).join(' ')),
                          ],
                          const SizedBox(height: 6),
                          StepList(app.steps(s.tr)),
                          if (app.note(s.tr).isNotEmpty)
                            Text(
                              app.note(s.tr),
                              style: TextStyle(color: p.muted, height: 1.45),
                            ),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => copyText(context, app.url),
                              icon: const Icon(Icons.link_rounded, size: 18),
                              label: Text(app.url),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (Platform.isAndroid)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          s.assistantAndroidNote,
                          style: TextStyle(color: p.muted, height: 1.45),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title, body;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 6, bottom: 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          colors: [p.accent.withAlpha(60), p.accent.withAlpha(14)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: p.accent.withAlpha(80)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: p.accent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: p.onAccent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(body, style: TextStyle(color: p.muted, height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepHead extends StatelessWidget {
  const _StepHead({required this.n, required this.title, required this.done});

  final int n;
  final String title;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? p.good : p.accent,
            ),
            child: done
                ? Icon(Icons.check_rounded, size: 16, color: p.onAccent)
                : Text(
                    '$n',
                    style: TextStyle(
                      color: p.onAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: p.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppTile extends StatelessWidget {
  const _AppTile({
    required this.app,
    required this.selected,
    required this.onTap,
  });

  final GuiApp app;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Material(
      color: selected ? p.accent.withAlpha(40) : p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? p.accent : p.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 150,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w800, color: p.text),
                ),
                const SizedBox(height: 4),
                Text(
                  '${app.family} · ${app.games.map(s.game).join(', ')}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: p.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ ratings

/// A rating: the engine id (or a BoardCraft engine with its game), the
/// rating and the list it comes from.
class _Rating {
  const _Rating(this.id, this.label, this.elo, {this.note = ''});

  final String id;
  final String label;
  final int elo;
  final String note;
}

/// CCRL Blitz (2'+1"), best versions, 5 December 2026. Multi-core
/// versions where the list has them; Lc0 there runs on a graphics card.
const List<_Rating> _chess = [
  _Rating('stockfish', 'Stockfish', 3804),
  _Rating('obsidian', 'Obsidian', 3775),
  _Rating('berserk', 'Berserk', 3760),
  _Rating('caissa', 'Caissa', 3749),
  _Rating('stormphrax', 'Stormphrax', 3746),
  _Rating('rubichess', 'RubiChess', 3728),
  _Rating('ethereal', 'Ethereal', 3723),
  _Rating('lc0', 'Leela Chess Zero', 3697, note: 'gpu'),
  _Rating('koivisto', 'Koivisto', 3682),
];

/// BoardCraft's own engines on their own scale (first measured version =
/// 1500), from matches against the previous version.
const List<_Rating> _own = [
  _Rating('bc-classics', 'Classics · gomoku', 1658),
  _Rating('bc-mancala', 'Mancala · oware', 1622),
  _Rating('bc-classics', 'Classics · fanorona', 1594),
  _Rating('bc-classics', 'Classics · gomoku (standard)', 1589),
  _Rating('bc-shatranj', 'Shatranj · shatranj', 1566),
  _Rating('bc-mancala', 'Mancala · kalah', 1542),
  _Rating('bc-shatranj', 'Shatranj · makruk', 1526),
  _Rating('bc-classics', "Classics · nine men's morris", 1524),
  _Rating('bc-classics', 'Classics · fox and geese', 1524),
  _Rating('bc-mancala', 'Mancala · mangala', 1511),
  _Rating('bc-classics', 'Classics · alquerque', 1507),
];

/// The score [d] Elo predicts for the stronger side (0..1).
double expectedScore(int d) => 1 / (1 + math.pow(10, -d / 400));

class RatingsPage extends StatefulWidget {
  const RatingsPage({super.key, required this.model});

  final EnginesModel model;

  @override
  State<RatingsPage> createState() => _RatingsPageState();
}

class _RatingsPageState extends State<RatingsPage> {
  String _list = 'chess';
  int _ref = 0;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final m = widget.model;
    final rows = _list == 'chess' ? _chess : _own;
    final ref = rows[_ref.clamp(0, rows.length - 1)];
    final top = rows.map((r) => r.elo).reduce(math.max);
    final low = rows.map((r) => r.elo).reduce(math.min);
    final floor = low - (top - low) * 0.6 - 20;
    final installed = {for (final e in m.installedEngines) e.id};
    return Scaffold(
      appBar: AppBar(
        backgroundColor: p.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(s.compareEngines),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          0,
          4,
          0,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Hero(
                    icon: Icons.leaderboard_rounded,
                    title: s.compareTitle,
                    body: s.compareIntro,
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'chess',
                        icon: const Icon(Icons.public_rounded, size: 18),
                        label: Text(s.ratingsChess),
                      ),
                      ButtonSegment(
                        value: 'own',
                        icon: const Icon(Icons.home_work_outlined, size: 18),
                        label: Text(s.ratingsOwn),
                      ),
                    ],
                    selected: {_list},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) => setState(() {
                      _list = v.first;
                      _ref = 0;
                    }),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _list == 'chess'
                        ? s.ratingsChessSource
                        : s.ratingsOwnSource,
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 12.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final (i, r) in rows.indexed)
                    _RatingRow(
                      rating: r,
                      fraction: (r.elo - floor) / (top - floor),
                      diff: r.elo - ref.elo,
                      isRef: i == _ref.clamp(0, rows.length - 1),
                      installed: installed.contains(r.id),
                      onTap: () => setState(() => _ref = i),
                    ),
                  const SizedBox(height: 10),
                  Panel(
                    child: Row(
                      children: [
                        Icon(Icons.touch_app_rounded, color: p.accent),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            s.compareHow(ref.label),
                            style: TextStyle(color: p.muted, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_list == 'chess') ...[
                    const SizedBox(height: 12),
                    Text(
                      s.ratingsNotes,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.rating,
    required this.fraction,
    required this.diff,
    required this.isRef,
    required this.installed,
    required this.onTap,
  });

  final _Rating rating;
  final double fraction;
  final int diff;
  final bool isRef, installed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final score = (expectedScore(diff) * 100).round();
    final diffText = isRef
        ? s.reference
        : '${diff > 0 ? '+' : ''}$diff · $score%';
    final diffColour = isRef ? p.accent : (diff >= 0 ? p.good : p.bad);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isRef ? p.accent.withAlpha(26) : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: isRef ? p.accent : p.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: rating.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: p.text,
                              ),
                            ),
                            if (rating.note == 'gpu')
                              TextSpan(
                                text: '  ${s.ratingGpu}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: p.muted,
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (installed)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: p.good,
                        ),
                      ),
                    Text(
                      '${rating.elo}',
                      style: monoStyle.copyWith(
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Stack(
                          children: [
                            Container(height: 8, color: p.raised),
                            FractionallySizedBox(
                              widthFactor: fraction.clamp(0.02, 1.0),
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [p.accent.withAlpha(140), p.accent],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 92,
                      child: Text(
                        diffText,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: diffColour,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

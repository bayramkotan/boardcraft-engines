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
import 'ratings.dart';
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
      appBar: AppBar(),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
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
                  _Lead(title: s.assistantTitle, body: s.assistantIntro),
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
                    alignment: AlignmentDirectional.centerStart,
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
                            MixedText(
                              app.note(s.tr),
                              style: TextStyle(color: p.muted, height: 1.45),
                            ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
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

/// What the page is for, in a title and a sentence or two.
class _Lead extends StatelessWidget {
  const _Lead({required this.title, required this.body});

  final String title, body;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: titleStyle(20, p.text)),
        const SizedBox(height: 10),
        Text(body, style: TextStyle(color: p.muted, height: 1.5)),
      ],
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
          color: selected ? p.accent : Colors.transparent,
          width: 2,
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
                  app.games.map(s.game).join(', '),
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

/// What a rating is called: its own label or its game.
String ratingName(Rating r) =>
    r.label.isEmpty ? S.instance.game(r.game) : r.label;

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
    final rows = _list == 'chess' ? chessRatings : ownRatings;
    final ref = rows[_ref.clamp(0, rows.length - 1)];
    final top = rows.map((r) => r.elo).reduce(math.max);
    final low = rows.map((r) => r.elo).reduce(math.min);
    final floor = low - (top - low) * 0.6 - 20;
    final installed = {for (final e in m.installedEngines) e.id};
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: EdgeInsetsDirectional.fromSTEB(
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
                  _Lead(title: s.compareTitle, body: s.compareIntro),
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
                            s.compareHow(ratingName(ref)),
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

  final Rating rating;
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
        : '${diff > 0 ? '+' : ''}$diff ($score%)';
    final diffColour = isRef ? p.accent : (diff >= 0 ? p.good : p.bad);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isRef ? p.accent.withAlpha(26) : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isRef ? p.accent : Colors.transparent,
            width: 2,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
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
                              text: ratingName(rating),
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
                        padding: const EdgeInsetsDirectional.only(end: 8),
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
                              child: Container(height: 8, color: p.accent),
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
                        textAlign: TextAlign.end,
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

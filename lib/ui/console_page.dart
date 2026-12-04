// The console: start an installed engine and talk to it in its protocol —
// every line sent and received is shown, ready-made commands are one tap
// away, and while it searches its analysis (depth, score, speed, best
// line) is read out of the "info" lines and shown on top.

import 'dart:async';

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../prefs.dart';
import '../store.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class ConsolePage extends StatefulWidget {
  const ConsolePage({super.key, required this.model});

  final EnginesModel model;

  @override
  State<ConsolePage> createState() => _ConsolePageState();
}

class _ConsolePageState extends State<ConsolePage> {
  EnginesModel get m => widget.model;
  EngineStore get store => m.store;
  S get s => S.instance;

  String? _engineId;
  String? _game;
  EngineSession? _session;
  StreamSubscription<SessionLine>? _sub;
  final List<SessionLine> _log = [];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  bool _hideInfo = false;
  bool _searching = false;
  bool _handshook = false;

  /// The latest analysis line of each multipv number.
  final Map<int, InfoLine> _lines = {};
  InfoLine? _last;
  String? _bestMove;

  static const int _maxLog = 3000;

  EngineEntry? get _entry => _engineId == null ? null : m.byId(_engineId!);

  @override
  void initState() {
    super.initState();
    _takeRequest();
  }

  @override
  void didUpdateWidget(ConsolePage old) {
    super.didUpdateWidget(old);
    _takeRequest();
  }

  /// An engine page asked to open the console with its engine.
  void _takeRequest() {
    final want = m.consoleEngine;
    if (want != null) {
      m.consoleEngine = null;
      if (want != _engineId) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _choose(want));
      }
    }
  }

  @override
  void dispose() {
    _stop();
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _choose(String id) async {
    await _stop();
    if (!mounted) return;
    final e = m.byId(id);
    setState(() {
      _engineId = id;
      _game = e?.games.keys.first;
      _log.clear();
      _lines.clear();
      _last = null;
      _bestMove = null;
    });
  }

  String get _protocol =>
      _entry?.games[_game]?.protocol ??
      _entry?.games.values.first.protocol ??
      'uci';

  Future<void> _start() async {
    final e = _entry;
    if (e == null || _session != null) return;
    try {
      final session = await store.startSession(e);
      // The page was closed while the engine was starting: stop it again.
      if (!mounted) {
        await session.stop(quit: 'quit');
        return;
      }
      _sub = session.lines.listen(
        _onLine,
        onDone: () {
          if (!mounted) return;
          setState(() {
            _session = null;
            _searching = false;
            _handshook = false;
          });
        },
      );
      setState(() {
        _session = session;
        _handshook = false;
        _add(SessionLine(LineKind.note, s.consoleStarted(e.name)));
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _add(SessionLine(LineKind.error, s.failed('$err'))));
    }
  }

  Future<void> _stop() async {
    final session = _session;
    _session = null;
    await _sub?.cancel();
    _sub = null;
    if (session != null) {
      await session.stop(quit: 'quit');
    }
    if (mounted) {
      setState(() {
        _searching = false;
        _handshook = false;
      });
    }
  }

  void _add(SessionLine l) {
    _log.add(l);
    if (_log.length > _maxLog) _log.removeRange(0, _log.length - _maxLog);
  }

  void _onLine(SessionLine l) {
    if (!mounted) return;
    setState(() {
      _add(l);
      if (l.kind != LineKind.received) return;
      final t = l.text.trim();
      final (_, ok) = handshakeOf(_protocol);
      if (t == ok || t.startsWith(ok)) _handshook = true;
      final info = InfoLine.parse(t);
      if (info != null && (info.hasScore || info.pv.isNotEmpty)) {
        _lines[info.multiPv ?? 1] = info;
        _last = info;
      } else if (info != null && info.nodes != null) {
        _last = (_last ?? InfoLine())
          ..nodes = info.nodes
          ..nps = info.nps ?? _last?.nps
          ..time = info.time ?? _last?.time;
      }
      if (_protocol == 'gtp' && _searching && t.startsWith('=')) {
        _bestMove = t.substring(1).trim();
        _searching = false;
      }
      if (t.startsWith('bestmove')) {
        _bestMove = t.split(RegExp(r'\s+')).elementAtOrNull(1);
        _searching = false;
      }
    });
    _toEnd();
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _send(String line) {
    final session = _session;
    if (session == null || line.trim().isEmpty) return;
    session.send(line.trim());
    if (line.trim() == 'stop') _searching = false;
    _toEnd();
    setState(() {});
  }

  /// Handshake, the game's options, a new game, the start position and an
  /// endless search (GTP: a move for black on an empty 19x19 board).
  Future<void> _analyse() async {
    final e = _entry;
    if (e == null) return;
    if (_session == null) await _start();
    final session = _session;
    if (session == null || !mounted) return;
    final use = e.games[_game] ?? e.games.values.first;
    setState(() {
      _lines.clear();
      _last = null;
      _bestMove = null;
    });
    final proto = use.protocol;
    if (proto == 'gtp') {
      for (final c in const ['boardsize 19', 'komi 7.5', 'clear_board']) {
        session.send(c);
      }
      setState(() => _searching = true);
      session.send('genmove b');
      return;
    }
    final (hello, ok) = handshakeOf(proto);
    try {
      if (!_handshook) {
        await session.ask(hello, (l) => l == ok || l.startsWith(ok));
      }
      final options = {
        ...store.engineOptions(e),
        ...store.optionsFor(e, use),
        if (proto == 'uciFairy' &&
            !use.options.containsKey('UCI_Variant') &&
            _game != null)
          'UCI_Variant': _game!,
      };
      final info = store.cachedInfo(e);
      for (final o in options.entries) {
        final opt =
            info?.options.where((x) => x.name == o.key).firstOrNull ??
            EngineOption(name: o.key, type: 'string');
        session.send(opt.command(proto, o.value));
      }
      await session.ask('isready', (l) => l == 'readyok');
      if (!mounted) return;
      session.send(switch (proto) {
        'usi' => 'usinewgame',
        'ucci' => 'setoption newgame',
        _ => 'ucinewgame',
      });
      session.send('position startpos');
      setState(() => _searching = true);
      session.send('go infinite');
    } catch (err) {
      if (!mounted) return;
      setState(() => _add(SessionLine(LineKind.error, s.failed('$err'))));
    }
    _toEnd();
  }

  List<String> get _quick => switch (_protocol) {
    'usi' => const [
      'usi',
      'isready',
      'usinewgame',
      'position startpos',
      'go byoyomi 3000',
      'go infinite',
      'stop',
    ],
    'gtp' => const [
      'name',
      'version',
      'list_commands',
      'boardsize 19',
      'clear_board',
      'genmove b',
      'showboard',
    ],
    'ucci' => const [
      'ucci',
      'isready',
      'position startpos',
      'go depth 12',
      'stop',
    ],
    _ => const [
      'uci',
      'isready',
      'ucinewgame',
      'position startpos',
      'go depth 15',
      'go movetime 3000',
      'go infinite',
      'stop',
      'd',
      'bench',
    ],
  };

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final installed = m.installedEngines;
    if (_engineId != null && installed.every((e) => e.id != _engineId)) {
      _engineId = null;
    }
    final e = _entry;
    final running = _session != null;
    // With the keyboard up only the log and the input stay.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return SafeArea(
      bottom: false,
      child: PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!typing)
              PageTitle(
                s.navConsole,
                subtitle: s.consoleIntro,
                trailing: _log.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: s.copyLog,
                            onPressed: () => copyText(
                              context,
                              [
                                for (final l in _log)
                                  '${_prefix(l.kind)} ${l.text}',
                              ].join('\n'),
                            ),
                            icon: Icon(Icons.copy_all_rounded, color: p.muted),
                          ),
                          IconButton(
                            tooltip: s.clear,
                            onPressed: () => setState(_log.clear),
                            icon: Icon(
                              Icons.delete_sweep_outlined,
                              color: p.muted,
                            ),
                          ),
                        ],
                      ),
              ),
            if (installed.isEmpty)
              Expanded(child: _Empty(onGo: () => m.openTab(0)))
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _engineId,
                        key: ValueKey(_engineId),
                        isExpanded: true,
                        hint: Text(s.chooseEngine),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          fillColor: p.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          for (final x in installed)
                            DropdownMenuItem(
                              value: x.id,
                              child: Text(
                                x.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) _choose(v);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    running
                        ? OutlinedButton.icon(
                            onPressed: _stop,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: p.bad,
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(Icons.stop_rounded),
                            label: Text(s.stop),
                          )
                        : FilledButton.icon(
                            onPressed: e == null ? null : _start,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(s.start),
                          ),
                  ],
                ),
              ),
              if (e != null && e.games.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Wrap(
                    spacing: 6,
                    children: [
                      for (final g in e.games.keys)
                        ChoiceChip(
                          label: Text(s.game(g)),
                          selected: g == _game,
                          onSelected: (_) => setState(() => _game = g),
                        ),
                    ],
                  ),
                ),
              if (e != null && !typing)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _AnalysisCard(
                    lines: _lines,
                    last: _last,
                    bestMove: _bestMove,
                    searching: _searching,
                    gtp: _protocol == 'gtp',
                    onAnalyse: _analyse,
                    onStop: () => _protocol == 'gtp'
                        ? setState(() => _searching = false)
                        : _send('stop'),
                  ),
                ),
              const SizedBox(height: 10),
              if (e != null)
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final c in _quick)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(
                              c,
                              style: monoStyle.copyWith(
                                color: p.text,
                                fontSize: 12,
                              ),
                            ),
                            onPressed: running ? () => _send(c) : null,
                          ),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0C0F),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 6, 4, 0),
                        child: Row(
                          children: [
                            Pulse(
                              colour: running ? p.good : p.muted,
                              active: running && _searching,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                running
                                    ? '${e?.name ?? ''} · ${protocolFamily(_protocol)}'
                                    : s.consoleIdle,
                                style: monoStyle.copyWith(
                                  color: const Color(0xFF8C95A1),
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                            FilterChip(
                              visualDensity: VisualDensity.compact,
                              label: Text(
                                s.hideInfo,
                                style: const TextStyle(fontSize: 11.5),
                              ),
                              selected: _hideInfo,
                              onSelected: (v) => setState(() => _hideInfo = v),
                            ),
                          ],
                        ),
                      ),
                      Expanded(child: _logView()),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: TextField(
                  controller: _input,
                  focusNode: _focus,
                  enabled: running,
                  style: monoStyle.copyWith(color: p.text),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (v) {
                    _send(v);
                    _input.clear();
                    _focus.requestFocus();
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: running ? s.typeCommand : s.startFirst,
                    prefixIcon: Icon(
                      Icons.chevron_right_rounded,
                      color: p.accent,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.send_rounded, color: p.accent),
                      onPressed: running
                          ? () {
                              _send(_input.text);
                              _input.clear();
                            }
                          : null,
                    ),
                    filled: true,
                    fillColor: p.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _prefix(LineKind k) => switch (k) {
    LineKind.sent => '>',
    LineKind.received => '<',
    LineKind.error => '!',
    LineKind.note => '#',
  };

  Widget _logView() {
    final shown = _hideInfo
        ? [
            for (final l in _log)
              if (!(l.kind == LineKind.received && l.text.startsWith('info')))
                l,
          ]
        : _log;
    if (shown.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            s.consoleEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF6B7380), height: 1.5),
          ),
        ),
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final l = shown[i];
        final (colour, mark) = switch (l.kind) {
          LineKind.sent => (const Color(0xFFE0A84A), '›'),
          LineKind.received => (const Color(0xFFD5DAE0), '‹'),
          LineKind.error => (const Color(0xFFE5675C), '!'),
          LineKind.note => (const Color(0xFF5BC48D), '•'),
        };
        final size = Prefs.instance.consoleFont;
        String two(int v) => v.toString().padLeft(2, '0');
        final at = l.at;
        final time =
            '${two(at.hour)}:${two(at.minute)}:${two(at.second)}.'
            '${(at.millisecond ~/ 10).toString().padLeft(2, '0')} ';
        return Text.rich(
          TextSpan(
            children: [
              if (Prefs.instance.consoleTimes)
                TextSpan(
                  text: time,
                  style: monoStyle.copyWith(
                    color: const Color(0xFF6E7681),
                    fontSize: size - 1,
                  ),
                ),
              TextSpan(
                text: '$mark ',
                style: monoStyle.copyWith(color: colour, fontSize: size),
              ),
              TextSpan(
                text: l.text,
                style: monoStyle.copyWith(
                  color: l.kind == LineKind.received
                      ? const Color(0xFFBFC6CE)
                      : colour,
                  fontSize: size,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnalysisCard extends StatelessWidget {
  const _AnalysisCard({
    required this.lines,
    required this.last,
    required this.bestMove,
    required this.searching,
    required this.gtp,
    required this.onAnalyse,
    required this.onStop,
  });

  final Map<int, InfoLine> lines;
  final InfoLine? last;
  final String? bestMove;
  final bool searching;
  final bool gtp;
  final VoidCallback onAnalyse;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final top = lines[1];
    final keys = lines.keys.toList()..sort();
    double bar = 0.5;
    if (top?.mate != null) {
      bar = top!.mate! > 0 ? 1 : 0;
    } else if (top?.cp != null) {
      bar = (0.5 + top!.cp!.clamp(-1000, 1000) / 2000).toDouble();
    }
    Widget stat(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              color: p.muted,
              letterSpacing: 0.4,
            ),
          ),
          Text(
            value.isEmpty ? '–' : value,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: p.text,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      highlight: searching ? p.accent : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                top?.scoreText.isNotEmpty == true ? top!.scoreText : '0.00',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: p.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: bar,
                    minHeight: 8,
                    color: const Color(0xFFF2F2F2),
                    backgroundColor: const Color(0xFF2A2F36),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              searching
                  ? OutlinedButton.icon(
                      onPressed: onStop,
                      icon: const Icon(Icons.pause_rounded, size: 18),
                      label: Text(s.stop),
                    )
                  : FilledButton.icon(
                      onPressed: onAnalyse,
                      icon: const Icon(Icons.insights_rounded, size: 18),
                      label: Text(gtp ? s.askMove : s.analyse),
                    ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              stat(
                s.depthLabel,
                [
                  if (top?.depth != null) '${top!.depth}',
                  if (top?.selDepth != null) '${top!.selDepth}',
                ].join('/'),
              ),
              stat(
                s.speedLabel,
                last?.nps == null ? '' : '${compactNumber(last!.nps!)}/s',
              ),
              stat(
                s.nodesLabel,
                last?.nodes == null ? '' : compactNumber(last!.nodes!),
              ),
              stat(
                s.timeLabel,
                last?.time == null
                    ? ''
                    : '${(last!.time! / 1000).toStringAsFixed(1)} s',
              ),
            ],
          ),
          if (keys.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final k in keys.take(4))
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${lines[k]!.scoreText.padRight(6)} ',
                        style: monoStyle.copyWith(
                          color: p.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      TextSpan(
                        text: lines[k]!.pv.take(14).join(' '),
                        style: monoStyle.copyWith(color: p.text, fontSize: 12),
                      ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          if (bestMove != null) ...[
            const SizedBox(height: 8),
            Text(
              s.bestMove(bestMove!),
              style: TextStyle(color: p.good, fontWeight: FontWeight.w700),
            ),
          ],
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onGo});

  final VoidCallback onGo;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.terminal_rounded, size: 56, color: p.accent),
            const SizedBox(height: 14),
            Text(
              s.consoleNoEngine,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, height: 1.5),
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onGo, child: Text(s.navEngines)),
          ],
        ),
      ),
    );
  }
}

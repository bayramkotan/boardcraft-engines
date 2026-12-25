// The console: start an installed engine and talk to it in its protocol —
// every line sent and received is shown, ready-made commands are one tap
// away, and while it searches its analysis (depth, score, speed, best
// lines) is read out of the "info" lines and shown on top, with the moves
// it thinks about on the board of the games that have one here.

import 'dart:async';

import 'package:flutter/material.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../prefs.dart';
import '../store.dart';
import 'boards.dart';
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
      // Three lines are more to look at than one.
      if (info?.options.any((x) => x.name == 'MultiPV') ?? false) {
        options.putIfAbsent('MultiPV', () => '3');
      }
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
    // With the keyboard up only the log and the input stay.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final title = PageTitle(
      s.navConsole,
      subtitle: e == null ? s.consoleIntro : null,
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 12),
      trailing: _log.isEmpty
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: s.copyLog,
                  onPressed: () => copyText(
                    context,
                    [for (final l in _log) '${_prefix(l.kind)} ${l.text}']
                        .join('\n'),
                  ),
                  icon: Icon(Icons.copy_all_rounded, color: p.muted),
                ),
                IconButton(
                  tooltip: s.clear,
                  onPressed: () => setState(_log.clear),
                  icon: Icon(Icons.delete_sweep_outlined, color: p.muted),
                ),
              ],
            ),
    );
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, box) {
          if (installed.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                title,
                Expanded(child: _Empty(onGo: () => m.openTab(0))),
              ],
            );
          }
          if (box.maxWidth >= 900) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: (box.maxWidth * .36).clamp(380, 470),
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 20),
                    children: [
                      title,
                      _picker(installed),
                      if (e != null) ...[
                        ..._gameChoice(e),
                        _analysis(tall: true),
                      ],
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                    child: _terminal(),
                  ),
                ),
              ],
            );
          }
          return PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!typing) ...[
                  title,
                  _picker(installed),
                  if (e != null) ...[
                    ..._gameChoice(e),
                    if (box.maxHeight > 560) _analysis(tall: false),
                  ],
                ],
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                    child: _terminal(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The installed engines, side by side.
  Widget _picker(List<EngineEntry> installed) {
    final p = Palette.of(context);
    final text = MediaQuery.textScalerOf(context).scale(12.5);
    return SizedBox(
      height: 66 + text * 1.5,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final x in installed)
            Semantics(
              button: true,
              selected: x.id == _engineId,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  if (x.id != _engineId) _choose(x.id);
                },
                child: SizedBox(
                  width: 88,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: x.id == _engineId
                                ? p.accent
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: EngineMonogram(x, size: 44),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        x.name.replaceFirst('BoardCraft ', ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.2,
                          fontWeight: x.id == _engineId
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: x.id == _engineId ? p.text : p.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Which game, for engines that play several.
  List<Widget> _gameChoice(EngineEntry e) {
    if (e.games.length < 2) return const [];
    final p = Palette.of(context);
    return [
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            for (final g in e.games.keys)
              Tooltip(
                message: s.game(g),
                child: InkWell(
                  borderRadius: BorderRadius.circular(11),
                  onTap: () => setState(() {
                    _game = g;
                    _lines.clear();
                    _last = null;
                    _bestMove = null;
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: g == _game ? p.accent : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        GameBoard(g, size: 34, square: true, radius: 7),
                        if (g == _game)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 9),
                            child: Text(
                              s.game(g),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: p.text,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
  }

  Widget _analysis({required bool tall}) => Padding(
    padding: EdgeInsets.fromLTRB(tall ? 20 : 12, 10, tall ? 20 : 12, 0),
    child: _AnalysisCard(
      game: _game ?? '',
      tall: tall,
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
  );

  /// The conversation: its state on top, the lines, ready-made commands
  /// and the input, in one dark window in every theme.
  Widget _terminal() {
    final p = Palette.of(context);
    final e = _entry;
    final running = _session != null;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final glass = dark
        ? Color.lerp(p.bg, const Color(0xFF000000), 0.5)!
        : p.text;
    const pale = Color(0xFFE9E6DA), dim = Color(0xFF9DB3B5);
    return Material(
      color: glass,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 0),
            child: Row(
              children: [
                Pulse(
                  colour: running ? const Color(0xFF7BD88F) : dim,
                  active: running && _searching,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    e == null
                        ? s.chooseEngine
                        : running
                        ? '${e.name}, ${protocolFamily(_protocol)}'
                        : '${e.name}, ${s.consoleIdle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: dim, fontSize: 13),
                  ),
                ),
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: _hideInfo ? const Color(0xFFF2B950) : dim,
                  ),
                  onPressed: () => setState(() => _hideInfo = !_hideInfo),
                  child: Text(s.hideInfo),
                ),
                if (e != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: running
                          ? const Color(0xFFFF8A78)
                          : const Color(0xFF7BD88F),
                    ),
                    onPressed: running ? _stop : _start,
                    icon: Icon(
                      running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                      size: 20,
                    ),
                    label: Text(running ? s.stop : s.start),
                  ),
              ],
            ),
          ),
          Expanded(child: _logView(dim)),
          if (running)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 6),
                children: [
                  for (final c in _quick)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0x1FFFFFFF),
                          foregroundColor: pale,
                          minimumSize: const Size(0, 34),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          textStyle: monoStyle,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(9)),
                          ),
                        ),
                        onPressed: () => _send(c),
                        child: Text(c),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: TextField(
              controller: _input,
              focusNode: _focus,
              enabled: running,
              style: monoStyle.copyWith(color: pale, fontSize: 13.5),
              cursorColor: const Color(0xFFF2B950),
              textInputAction: TextInputAction.send,
              onSubmitted: (v) {
                _send(v);
                _input.clear();
                _focus.requestFocus();
              },
              decoration: InputDecoration(
                isDense: true,
                hintText: running ? s.typeCommand : s.startFirst,
                hintStyle: const TextStyle(color: dim),
                fillColor: const Color(0x14FFFFFF),
                prefixIcon: const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFFF2B950),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.send_rounded),
                  color: const Color(0xFFF2B950),
                  disabledColor: const Color(0x4493A39B),
                  onPressed: running
                      ? () {
                          _send(_input.text);
                          _input.clear();
                        }
                      : null,
                ),
                border: _noLine,
                enabledBorder: _noLine,
                disabledBorder: _noLine,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _noLine = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(13)),
    borderSide: BorderSide.none,
  );

  static String _prefix(LineKind k) => switch (k) {
    LineKind.sent => '>',
    LineKind.received => '<',
    LineKind.error => '!',
    LineKind.note => '#',
  };

  Widget _logView(Color dim) {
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
            style: TextStyle(color: dim, height: 1.5),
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
          LineKind.sent => (const Color(0xFFF2B950), '›'),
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
    required this.game,
    required this.tall,
    required this.lines,
    required this.last,
    required this.bestMove,
    required this.searching,
    required this.gtp,
    required this.onAnalyse,
    required this.onStop,
  });

  final String game;

  /// In the side column: the board over the numbers, not beside them.
  final bool tall;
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
    Widget stat(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: p.muted)),
        Text(
          value.isEmpty ? '–' : value,
          maxLines: 1,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: p.text,
            fontSize: 15,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    final stats = [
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
    ];
    final score = Text(
      top?.scoreText.isNotEmpty == true ? top!.scoreText : '0.00',
      style: titleStyle(
        24,
        p.text,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
    final button = searching
        ? OutlinedButton.icon(
            onPressed: onStop,
            icon: const Icon(Icons.pause_rounded, size: 20),
            label: Text(s.stop),
          )
        : FilledButton.icon(
            onPressed: onAnalyse,
            icon: const Icon(Icons.insights_rounded, size: 20),
            label: Text(gtp ? s.askMove : s.analyse),
          );
    // Who stands better: ivory against the dark side.
    final balance = ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: LinearProgressIndicator(
        value: bar,
        minHeight: 9,
        color: const Color(0xFFF6EFDD),
        backgroundColor: const Color(0xFF1B363C),
      ),
    );
    Widget? board(double size) => hasStart(game)
        ? ThinkingBoard(
            game,
            size: size,
            colour: const Color(0xFFE8792B),
            moves: [
              for (final k in keys.take(4))
                if (lines[k]!.pv.isNotEmpty) lines[k]!.pv.first,
            ],
          )
        : null;
    final pvs = [
      for (final k in keys.take(tall ? 4 : 3))
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Row(
            children: [
              SizedBox(
                width: 58,
                child: Text(
                  lines[k]!.scoreText,
                  maxLines: 1,
                  style: TextStyle(
                    color: p.accent,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  lines[k]!.pv.take(14).join(' '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.text),
                ),
              ),
            ],
          ),
        ),
    ];
    final best = bestMove == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              s.bestMove(bestMove!),
              style: TextStyle(color: p.good, fontWeight: FontWeight.w700),
            ),
          );
    if (tall) {
      return LayoutBuilder(
        builder: (context, box) {
          final b = board(box.maxWidth.clamp(200, 400));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (b != null) ...[Center(child: b), const SizedBox(height: 16)],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [score, button],
              ),
              const SizedBox(height: 12),
              balance,
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: stats,
              ),
              const SizedBox(height: 8),
              ...pvs,
              if (best != null) best,
            ],
          );
        },
      );
    }
    final b = board(164);
    return Panel(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (b != null) ...[b, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: score),
                        if (b == null) button,
                      ],
                    ),
                    const SizedBox(height: 8),
                    balance,
                    const SizedBox(height: 10),
                    if (b == null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: stats,
                      )
                    else ...[
                      Row(
                        children: [
                          Expanded(child: stats[0]),
                          Expanded(child: stats[1]),
                        ],
                      ),
                      const SizedBox(height: 10),
                      button,
                    ],
                  ],
                ),
              ),
            ],
          ),
          ...pvs,
          if (best != null) best,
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
            const GameBoard('morris', size: 150, live: true),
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

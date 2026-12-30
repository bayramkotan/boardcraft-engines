// The board of the console: the position the engine is asked about. Moves
// are played on it by tapping, a position can be typed in as FEN, SFEN or
// BoardCraft's position code.

import 'package:flutter/material.dart';

import '../console_position.dart';
import '../database.dart';
import 'boards.dart';
import 'database_view.dart' show HandRow;
import 'game_pill.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class ConsoleBoard extends StatefulWidget {
  const ConsoleBoard({
    super.key,
    required this.position,
    required this.game,
    required this.rules,
    this.arrows = const [],
    this.typed = true,
  });

  final ConsolePosition position;
  final String game;

  /// The rules to choose from.
  final List<String> rules;
  final List<(int, int)> arrows;

  /// A position can be typed in (go programs know only moves).
  final bool typed;

  @override
  State<ConsoleBoard> createState() => _ConsoleBoardState();
}

class _ConsoleBoardState extends State<ConsoleBoard> {
  ConsolePosition get pos => widget.position;
  S get s => S.instance;

  final _text = TextEditingController();
  int? _from;
  int _drop = 0;
  bool _bad = false;

  @override
  void initState() {
    super.initState();
    _text.text = pos.fen;
    pos.addListener(_changed);
  }

  @override
  void dispose() {
    pos.removeListener(_changed);
    _text.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {
      _text.text = pos.fen;
      _from = null;
      _drop = 0;
      _bad = false;
    });
  }

  Future<void> _tap(int sq) async {
    final hits = [
      for (final m in pos.legal)
        if (m['to'] == sq &&
            (_drop > 0
                ? m['drop'] == _drop
                : _from == null
                ? (m['from'] as num) < 0 && m['drop'] == 0
                : m['from'] == _from))
          '${m['move']}',
    ];
    if (hits.length == 1) return pos.play(hits.first);
    if (hits.length > 1) {
      // Promotions, ways of a jump, men taken by a mill.
      final m = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(s.dbWhichMove),
          children: [
            for (final h in hits)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, h),
                child: Text(h),
              ),
          ],
        ),
      );
      if (m != null) await pos.play(m);
      return;
    }
    final own = [
      for (final m in pos.legal)
        if (m['from'] == sq) m,
    ];
    // In mancala a pit is a whole move.
    if (widget.game == 'mangala' && own.isNotEmpty) {
      return pos.play('${own.first['move']}');
    }
    setState(() {
      _drop = 0;
      _from = own.isEmpty || _from == sq ? null : sq;
    });
  }

  Future<void> _set() async {
    final ok = await pos.set(_text.text);
    if (mounted) setState(() => _bad = !ok);
  }

  Widget _hand(int side) => HandRow(
    game: widget.game,
    rules: pos.rules,
    code: pos.code,
    fen: pos.fen,
    side: side,
    picked: pos.side == side ? _drop : 0,
    onPick: pos.side == side
        ? (t) => setState(() {
            _from = null;
            _drop = _drop == t ? 0 : t;
          })
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (pos.now == null) {
      return AspectRatio(
        aspectRatio: PositionBoard.aspectOf(widget.game, pos.rules),
        child: Center(child: CircularProgressIndicator(color: p.accent)),
      );
    }
    final g = DbGame.of(widget.game);
    return Ltr(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.rules.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: GamePill(
                  games: widget.rules,
                  value: pos.rules,
                  label: s.dbRules,
                  onChoose: pos.show,
                ),
              ),
            ),
          _hand(1),
          PositionBoard(
            game: widget.game,
            rules: pos.rules,
            code: pos.code,
            before: pos.before,
            picked: _from,
            arrows: widget.arrows,
            targets: {
              for (final m in pos.legal)
                if (_drop > 0
                    ? m['drop'] == _drop
                    : _from != null && m['from'] == _from)
                  (m['to'] as num).toInt(),
            },
            onTap: _tap,
          ),
          _hand(0),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.dbToMove(s.dbSide(pos.side == 0 ? g.first : g.second)),
                  style: TextStyle(color: p.muted, fontSize: 13.5),
                ),
              ),
              IconButton(
                tooltip: s.positionStart,
                onPressed: pos.atStart ? null : pos.reset,
                icon: const Icon(Icons.first_page_rounded),
              ),
              IconButton(
                tooltip: s.dbBack,
                onPressed: pos.moves.isEmpty ? null : pos.back,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: s.positionCopy,
                onPressed: () => copyText(context, pos.fen),
                icon: const Icon(Icons.copy_rounded, size: 20),
              ),
            ],
          ),
          if (widget.typed)
            TextField(
              controller: _text,
              style: monoStyle.copyWith(color: p.text, fontSize: 12.5),
              autocorrect: false,
              enableSuggestions: false,
              onSubmitted: (_) => _set(),
              decoration: InputDecoration(
                isDense: true,
                hintText: s.positionHint,
                errorText: _bad ? s.positionBad : null,
                suffixIcon: TextButton(
                  onPressed: _set,
                  child: Text(s.positionSet),
                ),
              ),
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

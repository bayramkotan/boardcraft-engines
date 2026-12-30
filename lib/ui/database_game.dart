// A game of a database on its board: play it through, read its notes, copy
// it, correct it or delete it.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database.dart';
import 'boards.dart';
import 'database_view.dart';
import 'databases_page.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

class DbGamePage extends StatefulWidget {
  const DbGamePage({
    super.key,
    required this.model,
    required this.db,
    required this.id,
  });

  final DatabaseModel model;
  final GameDatabase db;
  final int id;

  @override
  State<DbGamePage> createState() => _DbGamePageState();
}

class _DbGamePageState extends State<DbGamePage> {
  S get s => S.instance;
  Json? _game;
  String? _error;
  int _at = 0;
  bool _changed = false;
  final _keys = FocusNode();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _keys.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final r = await widget.model.run([
        'show',
        widget.db.name,
        '${widget.id}',
        '--positions',
      ]);
      if (mounted) setState(() => _game = r);
    } catch (x) {
      if (mounted) setState(() => _error = '$x');
    }
  }

  List<String> get _moves => [for (final m in _game!['moves'] as List) '$m'];

  void _go(int i) =>
      setState(() => _at = i.clamp(0, (_game!['moves'] as List).length));

  Future<void> _edit() async {
    final a = await editGame(context, DbGame.of(widget.db.game), _game);
    if (a == null) return;
    try {
      await widget.model.run(['edit', widget.db.name, '${widget.id}', ...a]);
      _changed = true;
      await _load();
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  Future<void> _delete() async {
    try {
      await widget.model.run(['delete', widget.db.name, '${widget.id}']);
      if (!mounted) return;
      showNote(context, s.dbInTrash);
      Navigator.of(context).pop(true);
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final j = _game;
    return PopScope(
      canPop: !_changed,
      onPopInvokedWithResult: (did, _) {
        if (!did) {
          _changed = false;
          Navigator.of(context).pop(true);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.db.title),
          actions: [
            if (j != null) ...[
              IconButton(
                tooltip: s.dbCopyRecord,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: '${j['record']}'));
                  showNote(context, s.copied);
                },
                icon: const Icon(Icons.copy_rounded),
              ),
              IconButton(
                tooltip: s.dbEdit,
                onPressed: _edit,
                icon: const Icon(Icons.edit_rounded),
              ),
              IconButton(
                tooltip: s.dbDelete,
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              const SizedBox(width: 6),
            ],
          ],
        ),
        body: _error != null
            ? Center(
                child: Text(s.failed(_error!), style: TextStyle(color: p.bad)),
              )
            : j == null
            ? Center(child: CircularProgressIndicator(color: p.accent))
            : Focus(
                focusNode: _keys,
                autofocus: true,
                onKeyEvent: (_, e) {
                  if (e is KeyUpEvent) return KeyEventResult.ignored;
                  final to = switch (e.logicalKey) {
                    LogicalKeyboardKey.arrowRight => _at + 1,
                    LogicalKeyboardKey.arrowLeft => _at - 1,
                    LogicalKeyboardKey.home => 0,
                    LogicalKeyboardKey.end => _moves.length,
                    _ => null,
                  };
                  if (to == null) return KeyEventResult.ignored;
                  _go(to);
                  return KeyEventResult.handled;
                },
                child: SafeArea(top: false, child: _body(p, j)),
              ),
      ),
    );
  }

  Widget _body(Palette p, Json j) {
    final g = DbGame.of(widget.db.game);
    final rules = '${j['rules']}';
    final codes = j['codes'] as List;
    final fens = j['positions'] as List;
    final moves = _moves;
    final n = moves.length;
    final board = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _player(p, j, 1),
        HandRow(
          game: g.id,
          rules: rules,
          code: '${codes[_at]}',
          fen: '${fens[_at]}',
          side: 1,
        ),
        PositionBoard(
          game: g.id,
          rules: rules,
          code: '${codes[_at]}',
          before: _at > 0 ? '${codes[_at - 1]}' : null,
        ),
        HandRow(
          game: g.id,
          rules: rules,
          code: '${codes[_at]}',
          fen: '${fens[_at]}',
          side: 0,
        ),
        _player(p, j, 0),
        if (n > 0)
          Slider(
            value: _at.toDouble(),
            max: n.toDouble(),
            onChanged: (v) => _go(v.round()),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (icon, tip, to) in [
              (Icons.first_page_rounded, s.dbFirstPosition, 0),
              (Icons.chevron_left_rounded, s.dbBack, _at - 1),
              (Icons.chevron_right_rounded, s.dbForward, _at + 1),
              (Icons.last_page_rounded, s.dbLastPosition, n),
            ])
              IconButton(
                iconSize: 30,
                tooltip: tip,
                onPressed: to < 0 || to > n || to == _at ? null : () => _go(to),
                icon: Icon(icon),
              ),
          ],
        ),
      ],
    );
    final tags = j['tags'] as Json;
    final facts = [
      ('${j['event'] ?? ''}', s.dbEvent),
      ('${j['date'] ?? ''}', s.dbDate),
      ('${j['eco'] ?? ''} ${j['opening'] ?? ''}'.trim(), s.dbOpening),
      if (g.rules.length > 1) (s.dbRules(rules), s.dbRulesLabel),
      for (final e in tags.entries) ('${e.value}', e.key),
    ];
    final notes = j['notes'] as String?;
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Ltr(
          child: Wrap(
            children: [
              for (final (i, m) in moves.indexed)
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => _go(i + 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: i + 1 == _at ? p.accent.withAlpha(56) : null,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          if (i.isEven)
                            TextSpan(
                              text: '${i ~/ 2 + 1}. ',
                              style: TextStyle(color: p.muted),
                            ),
                          TextSpan(text: m),
                        ],
                      ),
                      style: TextStyle(
                        color: p.text,
                        fontWeight: i + 1 == _at
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 0, 4),
                child: Text(
                  '${j['result']}'.replaceAll('1/2', '½'),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: p.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (notes != null) ...[
          SectionTitle(s.dbNotes, top: 22),
          SelectableText(notes, style: TextStyle(color: p.text, height: 1.5)),
        ],
        const SizedBox(height: 18),
        for (final (v, k) in facts)
          if (v.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 112,
                    child: Text(
                      k,
                      style: TextStyle(color: p.muted, fontSize: 13.5),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      v,
                      style: TextStyle(color: p.text, fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 780) {
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 28),
            children: [
              Ltr(child: board),
              const SizedBox(height: 8),
              side,
            ],
          );
        }
        final a = PositionBoard.aspectOf(g.id, rules);
        final hands = g.id == 'shogi' || rules == 'crazyhouse' ? 84 : 0;
        final room = box.maxHeight - 200 - hands;
        final w = (box.maxWidth * .56)
            .clamp(280.0, (room * a).clamp(280.0, 860.0))
            .toDouble();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: w + 28,
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(28, 2, 0, 16),
                child: Ltr(child: board),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(28, 10, 28, 28),
                child: side,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _player(Palette p, Json j, int i) {
    final name = '${j[i == 0 ? 'first' : 'second']}';
    final elo = (j[i == 0 ? 'firstElo' : 'secondElo'] as num).toInt();
    final g = DbGame.of(widget.db.game);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Flexible(
            child: Text(
              name.isEmpty ? s.dbSide(i == 0 ? g.first : g.second) : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15.5,
                color: p.text,
              ),
            ),
          ),
          if (elo > 0) ...[
            const SizedBox(width: 8),
            Text('$elo', style: TextStyle(color: p.muted)),
          ],
        ],
      ),
    );
  }
}

/// Asks for the facts of a game; bc-db's options for what was changed, or
/// null when cancelled. [game] null: a new one.
Future<List<String>?> editGame(BuildContext context, DbGame g, Json? game) =>
    showDialog<List<String>>(
      context: context,
      builder: (_) => _EditDialog(game: g, data: game),
    );

class _EditDialog extends StatefulWidget {
  const _EditDialog({required this.game, this.data});

  final DbGame game;
  final Json? data;

  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  S get s => S.instance;

  static const _fields = [
    ('first', 'first'),
    ('first-elo', 'firstElo'),
    ('second', 'second'),
    ('second-elo', 'secondElo'),
    ('event', 'event'),
    ('date', 'date'),
    ('opening', 'opening'),
  ];

  String _old(String key) {
    final v = widget.data?[key];
    return v == null || v == 0 ? '' : '$v';
  }

  late final _c = {
    for (final (k, j) in _fields) k: TextEditingController(text: _old(j)),
  };
  late String _result = '${widget.data?['result'] ?? '*'}';
  bool _badDate = false;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final date = _c['date']!.text.trim();
    if (date.isNotEmpty &&
        !RegExp(r'^\d{4}([.\-/]\d{1,2}([.\-/]\d{1,2})?)?$').hasMatch(date)) {
      setState(() => _badDate = true);
      return;
    }
    final out = <String>[];
    for (final (k, j) in _fields) {
      final v = _c[k]!.text.trim();
      if (v == _old(j)) continue;
      out.addAll(['--$k', v.isEmpty && k.endsWith('elo') ? '0' : v]);
    }
    if (_result != '${widget.data?['result'] ?? '*'}') {
      out.addAll(['--result', _result]);
    }
    Navigator.pop(context, widget.data != null && out.isEmpty ? null : out);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    Widget f(String k, String label, {bool number = false, String? error}) =>
        TextField(
          controller: _c[k],
          keyboardType: number ? TextInputType.number : null,
          inputFormatters: number
              ? [FilteringTextInputFormatter.digitsOnly]
              : null,
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            errorText: error,
          ),
        );
    Widget pair(Widget a, Widget b) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: a),
          const SizedBox(width: 10),
          Expanded(flex: 3, child: b),
        ],
      ),
    );
    return AlertDialog(
      title: Text(widget.data == null ? s.dbKeepLine : s.dbEdit),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              pair(
                f('first', s.dbSide(g.first)),
                f('first-elo', 'Elo', number: true),
              ),
              pair(
                f('second', s.dbSide(g.second)),
                f('second-elo', 'Elo', number: true),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: '1-0', label: Text('1-0')),
                    ButtonSegment(value: '1/2-1/2', label: Text('½-½')),
                    ButtonSegment(value: '0-1', label: Text('0-1')),
                    ButtonSegment(value: '*', label: Text('?')),
                  ],
                  selected: {_result},
                  onSelectionChanged: (v) => setState(() => _result = v.first),
                ),
              ),
              pair(
                f('event', s.dbEvent),
                f('date', s.dbDate, error: _badDate ? '2026.12.27' : null),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: f('opening', s.dbOpening),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(s.dbSave)),
      ],
    );
  }
}

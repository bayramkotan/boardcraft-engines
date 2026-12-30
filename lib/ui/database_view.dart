// One database: its games, the opening tree on the board, the numbers and
// the players, and what can be done with it (more games, export, backup,
// doubles, trash, delete).

import 'dart:async';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../database.dart';
import '../host.dart';
import 'boards.dart';
import 'database_game.dart';
import 'databases_page.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

/// What the list of games is narrowed to; [args] are bc-db's filters.
class DbFilter {
  String text = '', player = '', against = '', event = '', opening = '';
  String from = '', to = '', elo = '', result = '', rules = '';
  bool both = false, notes = false;

  /// Moves from the start: the position they lead to, by any order.
  List<String> line = [];
  String lineRules = '';

  List<String> args({bool withText = true}) => [
    if (withText && text.trim().isNotEmpty) ...['--text', text.trim()],
    if (player.trim().isNotEmpty) ...['--player', player.trim()],
    if (against.trim().isNotEmpty) ...['--against', against.trim()],
    if (event.trim().isNotEmpty) ...['--event', event.trim()],
    if (opening.trim().isNotEmpty) ...['--opening', opening.trim()],
    if (from.trim().isNotEmpty) ...['--from', from.trim()],
    if (to.trim().isNotEmpty) ...['--to', to.trim()],
    if (elo.trim().isNotEmpty) ...['--elo', elo.trim(), if (both) '--both'],
    if (result.isNotEmpty) ...['--result', result],
    if (line.isNotEmpty) ...['--moves', line.join(' ')],
    if (rules.isNotEmpty || line.isNotEmpty && lineRules.isNotEmpty) ...[
      '--rules',
      rules.isNotEmpty ? rules : lineRules,
    ],
    if (notes) '--notes',
  ];

  int get count => [
    player.trim().isNotEmpty,
    against.trim().isNotEmpty,
    event.trim().isNotEmpty,
    opening.trim().isNotEmpty,
    from.trim().isNotEmpty || to.trim().isNotEmpty,
    elo.trim().isNotEmpty,
    result.isNotEmpty,
    rules.isNotEmpty,
    notes,
  ].where((x) => x).length;
}

class DatabaseView extends StatefulWidget {
  const DatabaseView({
    super.key,
    required this.model,
    required this.name,
    this.back = false,
  });

  final DatabaseModel model;
  final String name;

  /// Shows a back arrow (a page of its own on phones).
  final bool back;

  @override
  State<DatabaseView> createState() => _DatabaseViewState();
}

class _DatabaseViewState extends State<DatabaseView> {
  DatabaseModel get d => widget.model;
  S get s => S.instance;
  int _tab = 0;
  final DbFilter _filter = DbFilter();

  /// Counts up when the filter changes: the list starts again.
  int _asked = 0;

  /// The line on the tree's board.
  final List<String> _line = [];
  String _rules = '';

  void _find(void Function() change) => setState(() {
    change();
    _asked++;
    _tab = 0;
  });

  Future<void> _do(Future<void> Function() job) async {
    try {
      await job();
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  Future<void> _more(GameDatabase db) async {
    final files = await pickRecords(d);
    if (files.isEmpty || !mounted) return;
    await importInto(context, d, db.name, files);
  }

  Future<void> _export(GameDatabase db, {bool copy = false}) async {
    final g = DbGame.of(db.game);
    final args = copy ? <String>[] : _filter.args();
    if (EngineHost.supported) {
      // Android has no save dialog: the folder other apps can read.
      if (!await d.mayExport()) return;
      final out = '/storage/emulated/0/Download/${db.name}.${g.ext}';
      await _do(() async {
        final r = await d.run(['export', db.name, out, ...args]);
        if (mounted) {
          showNote(
            context,
            s.dbSaved(grouped((r['games'] as num).toInt()), out),
          );
        }
      });
      return;
    }
    final loc = await getSaveLocation(suggestedName: '${db.name}.${g.ext}');
    if (loc == null) return;
    await _do(() async {
      final r = await d.run(['export', db.name, loc.path, ...args]);
      if (mounted) {
        showNote(
          context,
          s.dbSaved(grouped((r['games'] as num).toInt()), loc.path),
        );
      }
    });
  }

  Future<void> _backup(GameDatabase db) async {
    final String path;
    if (EngineHost.supported) {
      if (!await d.mayExport()) return;
      path = '/storage/emulated/0/Download/${db.name}.bcdb';
    } else {
      final loc = await getSaveLocation(suggestedName: '${db.name}.bcdb');
      if (loc == null) return;
      path = loc.path;
    }
    await _do(() async {
      final f = File(path);
      if (f.existsSync()) f.deleteSync();
      await d.run(['backup', db.name, path]);
      if (mounted) showNote(context, s.dbBackedUp(path));
    });
  }

  Future<void> _title(GameDatabase db) async {
    final t = await askText(context, s.dbRename, s.nameLabel, db.title);
    if (t == null || t.trim().isEmpty) return;
    await _do(() async {
      await d.run(['title', db.name, t.trim()]);
      await d.changed(db.name);
    });
  }

  Future<void> _doubles(GameDatabase db) async {
    await _do(() async {
      final r = await d.run(['dedupe', db.name]);
      final n = (r['doubles'] as num).toInt();
      if (!mounted) return;
      if (n == 0) {
        showNote(context, s.dbNoDoubles);
        return;
      }
      if (!await confirm(
        context,
        s.dbDoublesFound(grouped(n)),
        s.dbDoublesBody,
        s.dbDelete,
      )) {
        return;
      }
      await d.run(['dedupe', db.name, '--yes']);
      await d.changed(db.name);
    });
  }

  Future<void> _check(GameDatabase db) async {
    await _do(() async {
      final r = await d.run(['check', db.name]);
      final bad = r['problems'] as List;
      if (bad.isNotEmpty) {
        await d.run(['reindex', db.name]);
        await d.changed(db.name);
      }
      if (mounted) {
        showNote(context, bad.isEmpty ? s.dbHealthy : s.dbMended);
      }
    });
  }

  Future<void> _remove(GameDatabase db) async {
    if (!await confirm(
      context,
      s.dbRemoveTitle(db.title),
      s.dbRemoveBody(grouped(db.games)),
      s.dbDelete,
    )) {
      return;
    }
    await _do(() async {
      await d.run(['remove', db.name, '--yes']);
      if (mounted && widget.back) Navigator.of(context).pop();
      await d.load();
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (context, _) {
      final p = Palette.of(context);
      final db = d.byName(widget.name);
      if (db == null) return const SizedBox();
      if (_rules.isEmpty) {
        _rules = db.rules.isNotEmpty
            ? db.rules
            : DbGame.of(db.game).rules.first;
      }
      final version = d.changes[db.name] ?? 0;
      final tabs = [s.dbTabGames, s.dbTabTree, s.dbTabStats, s.dbTabPlayers];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              widget.back ? 6 : 24,
              14,
              10,
              0,
            ),
            child: Row(
              children: [
                if (widget.back)
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        db.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle(17, p.text),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${s.game(db.game)}, ${s.dbGames(grouped(db.games))}',
                        style: TextStyle(color: p.muted, fontSize: 13.5),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: s.dbImportMore,
                  onPressed: d.running == null ? () => _more(db) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
                PopupMenuButton<Future<void> Function()>(
                  onSelected: (f) => f(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: () => _export(db),
                      child: Text(
                        _filter.args().isEmpty
                            ? s.dbExport
                            : s.dbExportFiltered,
                      ),
                    ),
                    PopupMenuItem(
                      value: () => _backup(db),
                      child: Text(s.dbBackup),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: () => _title(db),
                      child: Text(s.dbRename),
                    ),
                    PopupMenuItem(
                      value: () => _doubles(db),
                      child: Text(s.dbFindDoubles),
                    ),
                    PopupMenuItem(
                      value: () => _check(db),
                      child: Text(s.dbCheck),
                    ),
                    PopupMenuItem(
                      value: () => openPage(
                        context,
                        (_) => _TrashPage(model: d, name: db.name),
                      ),
                      child: Text(s.dbTrash),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: () => _remove(db),
                      child: Text(
                        s.dbDeleteDatabase,
                        style: TextStyle(color: p.bad),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _Tabs(
            names: tabs,
            selected: _tab,
            pad: widget.back ? 14 : 18,
            onSelect: (i) => setState(() => _tab = i),
          ),
          Expanded(
            child: switch (_tab) {
              0 => _GamesTab(
                key: ValueKey('g$version/$_asked'),
                model: d,
                db: db,
                filter: _filter,
                onChanged: () => setState(() => _asked++),
              ),
              1 => _TreeTab(
                key: ValueKey('t$version/$_asked'),
                model: d,
                db: db,
                line: _line,
                rules: _rules,
                filter: _filter,
                onRules: (r) => setState(() {
                  _rules = r;
                  _line.clear();
                }),
                onGames: () => _find(() {
                  _filter.line = [..._line];
                  _filter.lineRules = _rules;
                }),
              ),
              2 => _StatsTab(
                key: ValueKey('s$version/$_asked'),
                model: d,
                db: db,
                filter: _filter,
              ),
              _ => _PlayersTab(
                key: ValueKey('p$version'),
                model: d,
                db: db,
                onPlayer: (n) => _find(() => _filter.player = n),
              ),
            },
          ),
        ],
      );
    },
  );
}

/// The four views of a database, on one line with a mark under the open one.
class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.names,
    required this.selected,
    required this.pad,
    required this.onSelect,
  });

  final List<String> names;
  final int selected;
  final double pad;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: pad - 8),
        child: Row(
          children: [
            for (final (i, n) in names.indexed)
              Semantics(
                button: true,
                selected: i == selected,
                child: InkWell(
                  onTap: () => onSelect(i),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    padding: const EdgeInsetsDirectional.fromSTEB(0, 14, 0, 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2.5,
                          color: i == selected ? p.accent : Colors.transparent,
                        ),
                      ),
                    ),
                    child: Text(
                      n,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: i == selected ? p.text : p.muted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for one line of text.
Future<String?> askText(
  BuildContext context,
  String title,
  String label,
  String value,
) {
  final c = TextEditingController(text: value);
  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 380,
        child: TextField(
          controller: c,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(S.instance.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, c.text),
          child: Text(S.instance.dbSave),
        ),
      ],
    ),
  );
}

/// Won by the first side, drawn, won by the second: one bar in the colours
/// of the two sides' men.
class ResultBar extends StatelessWidget {
  const ResultBar({
    super.key,
    required this.game,
    required this.first,
    required this.draws,
    required this.second,
    this.height = 16,
    this.numbers = true,
  });

  final String game;
  final int first, draws, second;
  final double height;
  final bool numbers;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final n = first + draws + second;
    if (n == 0) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: p.raised,
          borderRadius: BorderRadius.circular(4),
        ),
      );
    }
    final (light, dark) = (const Color(0xFFF3EAD3), const Color(0xFF2A2420));
    // Who begins with the dark men.
    final darkFirst = const {
      'go',
      'gomoku',
      'checkers',
      'konane',
      'hnefatafl',
    }.contains(game);
    Widget part(int k, Color fill, Color ink) => k == 0
        ? const SizedBox()
        : Expanded(
            flex: (k * 1000 / n).round().clamp(1, 1000),
            child: Container(
              color: fill,
              alignment: Alignment.center,
              // Only where it fits.
              child: !numbers
                  ? null
                  : LayoutBuilder(
                      builder: (context, box) => box.maxWidth < height * 2.1
                          ? const SizedBox()
                          : Text(
                              '${(k * 100 / n).round()}%',
                              softWrap: false,
                              style: TextStyle(
                                fontSize: height * .68,
                                height: 1,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                    ),
            ),
          );
    return Ltr(
      child: Semantics(
        label:
            '${(first * 100 / n).round()}% / ${(draws * 100 / n).round()}% / ${(second * 100 / n).round()}%',
        child: Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: p.border),
            borderRadius: BorderRadius.circular(4),
          ),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
          child: Row(
            children: [
              part(first, darkFirst ? dark : light, darkFirst ? light : dark),
              part(draws, const Color(0xFF8C8478), const Color(0xFF17120D)),
              part(second, darkFirst ? light : dark, darkFirst ? dark : light),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- games

class _GamesTab extends StatefulWidget {
  const _GamesTab({
    super.key,
    required this.model,
    required this.db,
    required this.filter,
    required this.onChanged,
  });

  final DatabaseModel model;
  final GameDatabase db;
  final DbFilter filter;
  final VoidCallback onChanged;

  @override
  State<_GamesTab> createState() => _GamesTabState();
}

/// The order stays while the app runs.
String _sort = 'date';
bool _up = false;

class _GamesTabState extends State<_GamesTab> {
  S get s => S.instance;
  static const _size = 50;
  final List<GameLine> _games = [];
  Json? _head;
  String? _error;
  bool _loading = false;
  late final _text = TextEditingController(text: widget.filter.text);
  Timer? _typing;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _typing?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _load({bool again = false}) async {
    if (_loading && !again) return;
    _loading = true;
    final run = ++_run;
    if (again) _games.clear();
    try {
      final r = await widget.model.run([
        'ls',
        widget.db.name,
        ...widget.filter.args(),
        '--sort',
        _sort,
        _up ? '--up' : '--down',
        '--limit',
        '$_size',
        '--page',
        '${_games.length ~/ _size + 1}',
      ]);
      if (!mounted || run != _run) return;
      setState(() {
        _head = r;
        _error = null;
        _games.addAll([
          for (final x in r['games'] as List) GameLine(x as Json),
        ]);
      });
    } catch (x) {
      if (mounted && run == _run) setState(() => _error = '$x');
    } finally {
      if (run == _run) _loading = false;
    }
  }

  Future<void> _filters() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(filter: widget.filter, db: widget.db),
    );
    if (ok ?? false) widget.onChanged();
  }

  Future<void> _open(GameLine g) async {
    final gone = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            DbGamePage(model: widget.model, db: widget.db, id: g.id),
      ),
    );
    if (gone ?? false) await widget.model.changed(widget.db.name);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final f = widget.filter;
    final total = (_head?['total'] as num?)?.toInt() ?? 0;
    int n(String k) => (_head?[k] as num?)?.toInt() ?? 0;
    final sorts = {
      'date': s.dbSortDate,
      'elo': s.dbSortElo,
      'first': s.dbSortPlayer,
      'event': s.dbSortEvent,
      'opening': s.dbSortOpening,
      'length': s.dbSortLength,
      'id': s.dbSortAdded,
    };
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  onChanged: (v) {
                    f.text = v;
                    _typing?.cancel();
                    _typing = Timer(
                      const Duration(milliseconds: 300),
                      () => _load(again: true),
                    );
                  },
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: s.dbSearchHint,
                    fillColor: p.raised,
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
              const SizedBox(width: 4),
              Badge.count(
                count: f.count,
                isLabelVisible: f.count > 0,
                backgroundColor: p.accent,
                textColor: p.onAccent,
                child: IconButton(
                  tooltip: s.dbFilters,
                  onPressed: _filters,
                  icon: const Icon(Icons.tune_rounded),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: s.dbSort,
                icon: const Icon(Icons.swap_vert_rounded),
                onSelected: (k) {
                  setState(() {
                    if (_sort == k) {
                      _up = !_up;
                    } else {
                      _sort = k;
                      _up = const {'first', 'event', 'opening'}.contains(k);
                    }
                  });
                  _load(again: true);
                },
                itemBuilder: (_) => [
                  for (final e in sorts.entries)
                    PopupMenuItem(
                      value: e.key,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 26,
                            child: e.key == _sort
                                ? Icon(
                                    _up
                                        ? Icons.arrow_upward_rounded
                                        : Icons.arrow_downward_rounded,
                                    size: 18,
                                    color: p.accent,
                                  )
                                : null,
                          ),
                          Text(e.value),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (f.line.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.dbWithPosition(numbered(f.line)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: p.text, fontSize: 13.5),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    f.line = [];
                    widget.onChanged();
                  },
                  child: Text(s.clear),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 10),
          child: Row(
            children: [
              Text(
                s.dbGames(grouped(total)),
                style: TextStyle(fontSize: 13, color: p.muted),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ResultBar(
                  game: widget.db.game,
                  first: n('first'),
                  draws: n('draws'),
                  second: n('second'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      s.failed(_error!),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.bad),
                    ),
                  ),
                )
              : _head == null
              ? Center(child: CircularProgressIndicator(color: p.accent))
              : _games.isEmpty
              ? Center(
                  child: Text(s.dbNoGames, style: TextStyle(color: p.muted)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: _games.length + (_games.length < total ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == _games.length) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => mounted ? _load() : null,
                      );
                      return const SizedBox(height: 60);
                    }
                    return GameTile(
                      line: _games[i],
                      many: DbGame.of(widget.db.game).rules.length > 1,
                      onTap: () => _open(_games[i]),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// "1. e4 e5 2. Nf3"
String numbered(List<String> moves) =>
    [for (final (i, m) in moves.indexed) i.isEven ? '${i ~/ 2 + 1}. $m' : m]
        .join(' ');

/// A game in a list: the two players under each other with their points,
/// and what it was on the right.
class GameTile extends StatelessWidget {
  const GameTile({
    super.key,
    required this.line,
    required this.many,
    required this.onTap,
  });

  final GameLine line;
  final bool many;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final (a, b) = switch (line.result) {
      '1-0' => ('1', '0'),
      '0-1' => ('0', '1'),
      '1/2-1/2' => ('½', '½'),
      _ => ('–', '–'),
    };
    Widget side(String name, int elo, String point) {
      final won = point == '1';
      return Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              point,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: won ? p.accent : p.muted,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              name.isEmpty ? '?' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: won ? FontWeight.w700 : FontWeight.w500,
                color: p.text,
              ),
            ),
          ),
          if (elo > 0) ...[
            const SizedBox(width: 7),
            Text('$elo', style: TextStyle(fontSize: 12.5, color: p.muted)),
          ],
        ],
      );
    }

    final what = [
      if (many) s.dbRules(line.rules),
      if (line.opening.isNotEmpty) line.opening else line.event,
    ].where((x) => x.isNotEmpty).join(', ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 9, 18, 9),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  side(line.first, line.firstElo, a),
                  const SizedBox(height: 3),
                  side(line.second, line.secondElo, b),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    what,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: p.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (line.date.isNotEmpty) line.date,
                      s.dbMoves((line.plies + 1) ~/ 2),
                      if (line.notes) s.dbNoted,
                    ].join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: p.muted),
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

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.filter, required this.db});

  final DbFilter filter;
  final GameDatabase db;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  S get s => S.instance;
  DbFilter get f => widget.filter;
  late final _c = {
    'player': TextEditingController(text: f.player),
    'against': TextEditingController(text: f.against),
    'event': TextEditingController(text: f.event),
    'opening': TextEditingController(text: f.opening),
    'from': TextEditingController(text: f.from),
    'to': TextEditingController(text: f.to),
    'elo': TextEditingController(text: f.elo),
  };
  late String _result = f.result, _rules = f.rules;
  late bool _both = f.both, _notes = f.notes;

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _clear() => setState(() {
    for (final c in _c.values) {
      c.clear();
    }
    _result = _rules = '';
    _both = _notes = false;
  });

  void _apply() {
    f
      ..player = _c['player']!.text
      ..against = _c['against']!.text
      ..event = _c['event']!.text
      ..opening = _c['opening']!.text
      ..from = _c['from']!.text
      ..to = _c['to']!.text
      ..elo = _c['elo']!.text
      ..result = _result
      ..rules = _rules
      ..both = _both
      ..notes = _notes;
    Navigator.pop(context, true);
  }

  Widget _field(String k, String label, {bool number = false}) => TextField(
    controller: _c[k],
    keyboardType: number ? TextInputType.number : null,
    onSubmitted: (_) => _apply(),
    decoration: InputDecoration(labelText: label, isDense: true),
  );

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final g = DbGame.of(widget.db.game);
    Widget pair(Widget a, Widget b) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: a),
          const SizedBox(width: 12),
          Expanded(child: b),
        ],
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          22,
          2,
          22,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(s.dbFilters, style: titleStyle(17, p.text)),
                ),
                TextButton(onPressed: _clear, child: Text(s.clear)),
              ],
            ),
            const SizedBox(height: 14),
            pair(_field('player', s.dbPlayer), _field('against', s.dbAgainst)),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (k, label) in [
                    ('1-0', s.dbSideWins(s.dbSide(g.first))),
                    ('draw', s.dbDraw),
                    ('0-1', s.dbSideWins(s.dbSide(g.second))),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _result == k,
                      onSelected: (on) => setState(() => _result = on ? k : ''),
                    ),
                ],
              ),
            ),
            pair(
              _field('from', s.dbFrom, number: true),
              _field('to', s.dbTo, number: true),
            ),
            pair(
              _field('elo', s.dbMinElo, number: true),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: _both,
                onChanged: (v) => setState(() => _both = v),
                title: Text(s.dbBothPlayers),
              ),
            ),
            pair(_field('event', s.dbEvent), _field('opening', s.dbOpening)),
            if (g.rules.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _RulesMenu(
                  game: g,
                  value: _rules,
                  all: true,
                  onChanged: (v) => setState(() => _rules = v),
                ),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _notes,
              onChanged: (v) => setState(() => _notes = v),
              title: Text(s.dbOnlyNoted),
            ),
            const SizedBox(height: 10),
            FilledButton(onPressed: _apply, child: Text(s.dbShowGames)),
          ],
        ),
      ),
    );
  }
}

class _RulesMenu extends StatelessWidget {
  const _RulesMenu({
    required this.game,
    required this.value,
    required this.onChanged,
    this.all = false,
  });

  final DbGame game;
  final String value;
  final bool all;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    key: ValueKey(value),
    initialValue: value,
    isExpanded: true,
    isDense: true,
    decoration: InputDecoration(
      labelText: S.instance.dbRulesLabel,
      isDense: true,
    ),
    items: [
      if (all) DropdownMenuItem(value: '', child: Text(S.instance.all)),
      for (final r in game.rules)
        DropdownMenuItem(value: r, child: Text(S.instance.dbRules(r))),
    ],
    onChanged: (v) => onChanged(v ?? ''),
  );
}

// ---------------------------------------------------------------- tree

class _TreeTab extends StatefulWidget {
  const _TreeTab({
    super.key,
    required this.model,
    required this.db,
    required this.line,
    required this.rules,
    required this.filter,
    required this.onRules,
    required this.onGames,
  });

  final DatabaseModel model;
  final GameDatabase db;

  /// Shared with the page, so the line stays when another view is opened.
  final List<String> line;
  final String rules;
  final DbFilter filter;
  final ValueChanged<String> onRules;
  final VoidCallback onGames;

  @override
  State<_TreeTab> createState() => _TreeTabState();
}

class _TreeTabState extends State<_TreeTab> {
  S get s => S.instance;
  Json? _now;
  String? _before;
  String? _error;
  int? _from;

  /// A piece in hand chosen to be dropped.
  int _drop = 0;
  int _run = 0;

  List<String> get line => widget.line;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_TreeTab old) {
    super.didUpdateWidget(old);
    if (old.rules != widget.rules) {
      _before = null;
      _load();
    }
  }

  List<String> get _args {
    // The list's filters narrow the tree, except its own position.
    final a = widget.filter.args();
    for (final k in const ['--moves', '--rules']) {
      final i = a.indexOf(k);
      if (i >= 0) a.removeRange(i, i + 2);
    }
    return [
      'tree',
      widget.db.name,
      '--rules',
      widget.rules,
      '--legal',
      if (line.isNotEmpty) ...['--moves', line.join(' ')],
      ...a,
    ];
  }

  Future<void> _load() async {
    final run = ++_run;
    try {
      final r = await widget.model.run(_args);
      if (!mounted || run != _run) return;
      setState(() {
        _now = r;
        _error = null;
        _from = null;
        _drop = 0;
      });
    } catch (x) {
      if (mounted && run == _run) setState(() => _error = '$x');
    }
  }

  void _play(String move) {
    _before = _now?['code'] as String?;
    line.add(move);
    _load();
  }

  void _back([int? to]) {
    if (line.isEmpty) return;
    _before = null;
    line.removeRange(to ?? line.length - 1, line.length);
    _load();
  }

  List<Json> get _legal => [
    for (final x in _now?['legal'] as List? ?? []) x as Json,
  ];

  Future<void> _tap(int sq) async {
    final legal = _legal;
    final hits = [
      for (final m in legal)
        if (m['to'] == sq &&
            (_drop > 0
                ? m['drop'] == _drop
                : _from == null
                ? (m['from'] as num) < 0 && m['drop'] == 0
                : m['from'] == _from))
          m,
    ];
    if (hits.length == 1) return _play('${hits.first['move']}');
    if (hits.length > 1) {
      // Promotions, ways of a jump, men taken by a mill.
      final m = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(s.dbWhichMove),
          children: [
            for (final h in hits)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, '${h['move']}'),
                child: Text('${h['move']}'),
              ),
          ],
        ),
      );
      if (m != null) _play(m);
      return;
    }
    final own = [
      for (final m in legal)
        if (m['from'] == sq) m,
    ];
    // In mancala a pit is a whole move.
    if (widget.db.game == 'mangala' && own.isNotEmpty) {
      return _play('${own.first['move']}');
    }
    setState(() {
      _drop = 0;
      _from = own.isEmpty || _from == sq ? null : sq;
    });
  }

  Future<void> _keep() async {
    final rec = await editGame(context, DbGame.of(widget.db.game), null);
    if (rec == null) return;
    try {
      final r = await widget.model.run([
        'add',
        widget.db.name,
        '--rules',
        widget.rules,
        '--moves',
        line.join(' '),
        ...rec,
      ]);
      await widget.model.changed(widget.db.name);
      if (mounted) showNote(context, s.dbGameAdded('${r['id']}'));
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final g = DbGame.of(widget.db.game);
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(s.failed(_error!), style: TextStyle(color: p.bad)),
        ),
      );
    }
    final now = _now;
    if (now == null) {
      return Center(child: CircularProgressIndicator(color: p.accent));
    }
    final targets = <int>{
      for (final m in _legal)
        if (_drop > 0
            ? m['drop'] == _drop
            : _from != null && m['from'] == _from)
          (m['to'] as num).toInt(),
    };
    final code = '${now['code']}';
    final side = (now['side'] as num).toInt();
    final board = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (g.rules.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _RulesMenu(
              game: g,
              value: widget.rules,
              onChanged: widget.onRules,
            ),
          ),
        HandRow(
          game: g.id,
          rules: widget.rules,
          code: code,
          fen: '${now['position']}',
          side: 1,
          picked: side == 1 ? _drop : 0,
          onPick: side == 1 ? _pickHand : null,
        ),
        PositionBoard(
          game: g.id,
          rules: widget.rules,
          code: code,
          before: _before,
          picked: _from,
          targets: targets,
          onTap: _tap,
        ),
        HandRow(
          game: g.id,
          rules: widget.rules,
          code: code,
          fen: '${now['position']}',
          side: 0,
          picked: side == 0 ? _drop : 0,
          onPick: side == 0 ? _pickHand : null,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                s.dbToMove(s.dbSide(side == 0 ? g.first : g.second)),
                style: TextStyle(color: p.muted, fontSize: 13.5),
              ),
            ),
            IconButton(
              tooltip: s.dbFirstPosition,
              onPressed: line.isEmpty ? null : () => _back(0),
              icon: const Icon(Icons.first_page_rounded),
            ),
            IconButton(
              tooltip: s.dbBack,
              onPressed: line.isEmpty ? null : _back,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
          ],
        ),
      ],
    );
    final moves = [for (final x in now['moves'] as List) x as Json];
    final total = (now['total'] as num).toInt();
    final eco = now['eco'] as String?;
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (eco != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '$eco  ${now['opening']}',
              style: TextStyle(fontWeight: FontWeight.w600, color: p.text),
            ),
          ),
        if (line.isNotEmpty)
          Ltr(
            child: Wrap(
              children: [
                for (final (i, m) in line.indexed)
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: i == line.length - 1 ? null : () => _back(i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 3,
                      ),
                      child: Text(
                        i.isEven ? '${i ~/ 2 + 1}. $m' : m,
                        style: TextStyle(
                          color: i == line.length - 1 ? p.accent : p.text,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        if (moves.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22),
            child: Text(
              s.dbNoneFromHere,
              style: TextStyle(color: p.muted, height: 1.4),
            ),
          )
        else ...[
          for (final m in moves.take(24))
            _BranchRow(
              game: g.id,
              data: m,
              total: total,
              onTap: () => _play('${m['move']}'),
            ),
          if (moves.length > 24)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 8, start: 6),
              child: Text(
                s.dbMoreMoves(moves.length - 24),
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
            ),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (total > 0)
              FilledButton(
                onPressed: line.isEmpty ? null : widget.onGames,
                child: Text(s.dbGamesHere(grouped(total))),
              ),
            OutlinedButton(
              onPressed: line.isEmpty ? null : _keep,
              child: Text(s.dbKeepLine),
            ),
          ],
        ),
        if (now['total'] != null && !widget.db.complete)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(
              s.dbIndexNote,
              style: TextStyle(color: p.muted, fontSize: 12.5, height: 1.4),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 700;
        final a = PositionBoard.aspectOf(g.id, widget.rules);
        if (!wide) {
          return ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 28),
            children: [
              Ltr(child: board),
              const SizedBox(height: 10),
              table,
            ],
          );
        }
        // The whole board is seen without scrolling.
        final room = box.maxHeight - (g.rules.length > 1 ? 180 : 120);
        final w = (box.maxWidth * .5)
            .clamp(280.0, (room * a).clamp(280.0, 720.0))
            .toDouble();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: w + 24,
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 18, 0, 20),
                child: Ltr(child: board),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(22, 18, 22, 28),
                child: table,
              ),
            ),
          ],
        );
      },
    );
  }

  void _pickHand(int t) => setState(() {
    _from = null;
    _drop = _drop == t ? 0 : t;
  });
}

class _BranchRow extends StatelessWidget {
  const _BranchRow({
    required this.game,
    required this.data,
    required this.total,
    required this.onTap,
  });

  final String game;
  final Json data;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    int n(String k) => (data[k] as num?)?.toInt() ?? 0;
    final share = total == 0 ? 0.0 : n('games') * 100 / total;
    return Ltr(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          child: Row(
            children: [
              SizedBox(
                width: 72,
                child: Text(
                  '${data['move']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
                ),
              ),
              SizedBox(
                width: 58,
                child: Text(
                  grouped(n('games')),
                  textAlign: TextAlign.end,
                  style: TextStyle(color: p.text),
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  '${share < 1 ? '<1' : share.round()}%',
                  textAlign: TextAlign.end,
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: ResultBar(
                  game: game,
                  first: n('first'),
                  draws: n('draws'),
                  second: n('second'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pieces in hand (shogi, crazyhouse) and men still to be placed (morris).
class HandRow extends StatelessWidget {
  const HandRow({
    super.key,
    required this.game,
    required this.rules,
    required this.code,
    required this.fen,
    required this.side,
    this.picked = 0,
    this.onPick,
  });

  final String game, rules, code, fen;
  final int side, picked;
  final ValueChanged<int>? onPick;

  List<(int, String, int)> get _hand {
    final part = code.split(';').elementAtOrNull(2 + side) ?? '';
    if (game == 'shogi') {
      final n = part.split('.');
      const names = ['', '玉', '飛', '角', '金', '銀', '桂', '香', '歩'];
      return [
        for (var t = 2; t < 9 && t < n.length; t++)
          if ((int.tryParse(n[t]) ?? 0) > 0) (t, names[t], int.parse(n[t])),
      ];
    }
    if (rules == 'crazyhouse') {
      final m = RegExp(r'\[([^\]]*)\]').firstMatch(fen)?[1] ?? '';
      const letters = ['', 'P', 'N', 'B', 'R', 'Q'];
      return [
        for (var t = 1; t < letters.length; t++)
          if ((side == 0 ? letters[t] : letters[t].toLowerCase())
                  .allMatches(m)
                  .length
              case final k when k > 0)
            (t, letters[t], k),
      ];
    }
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final left = game == 'morris'
        ? int.tryParse(code.split(';').elementAtOrNull(2 + side) ?? '') ?? 0
        : 0;
    if (left > 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(
          S.instance.dbMenToPlace(left),
          style: TextStyle(fontSize: 13, color: p.muted),
        ),
      );
    }
    final hand = _hand;
    if (hand.isEmpty) {
      return SizedBox(
        height: game == 'shogi' || rules == 'crazyhouse' ? 42 : 0,
      );
    }
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          for (final (t, name, n) in hand)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onPick == null ? null : () => onPick!(t),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8E3B4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      width: 2,
                      color: picked == t ? p.accent : const Color(0xFF7A5120),
                    ),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: name,
                          style: TextStyle(
                            fontFamily: game == 'shogi' ? 'BoardPieces' : null,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (n > 1) TextSpan(text: ' $n'),
                      ],
                    ),
                    style: const TextStyle(
                      height: 1.1,
                      fontSize: 15,
                      color: Color(0xFF241609),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- stats

class _StatsTab extends StatefulWidget {
  const _StatsTab({
    super.key,
    required this.model,
    required this.db,
    required this.filter,
  });

  final DatabaseModel model;
  final GameDatabase db;
  final DbFilter filter;

  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  S get s => S.instance;
  late final Future<Json> _data = widget.model.run([
    'stats',
    widget.db.name,
    ...widget.filter.args(),
  ]);

  @override
  Widget build(BuildContext context) => FutureBuilder<Json>(
    future: _data,
    builder: (context, snap) {
      final p = Palette.of(context);
      final j = snap.data;
      if (snap.hasError) {
        return Center(
          child: Text(
            s.failed('${snap.error}'),
            style: TextStyle(color: p.bad),
          ),
        );
      }
      if (j == null) {
        return Center(child: CircularProgressIndicator(color: p.accent));
      }
      int n(Object? v) => (v as num?)?.toInt() ?? 0;
      final g = DbGame.of(widget.db.game);
      final total = n(j['games']);
      Widget group(String title, String key, String Function(String) name) {
        final list = [
          for (final x in j[key] as List)
            if ('${(x as Json)['name']}'.isNotEmpty && x['name'] != '0') x,
        ];
        final shown = key == 'years' && list.length > 12
            ? list.sublist(list.length - 12)
            : list.take(10).toList();
        if (shown.isEmpty ||
            shown.length == 1 && n(shown.first['games']) == total) {
          return const SizedBox();
        }
        final most = shown
            .map((x) => n(x['games']))
            .reduce((a, b) => a > b ? a : b);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(title, top: 26),
            for (final x in shown)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Text(
                        name('${x['name']}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.text, fontSize: 14),
                      ),
                    ),
                    SizedBox(
                      width: 78,
                      child: Text(
                        grouped(n(x['games'])),
                        textAlign: TextAlign.end,
                        style: TextStyle(color: p.muted, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 6,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        // As long as it has games.
                        child: FractionallySizedBox(
                          widthFactor: (n(x['games']) / most).clamp(.06, 1),
                          child: ResultBar(
                            game: g.id,
                            first: n(x['first']),
                            draws: n(x['draws']),
                            second: n(x['second']),
                            height: 14,
                            numbers: n(x['games']) / most > .45,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      }

      String share(Object? v) =>
          total == 0 ? '–' : '${(n(v) * 100 / total).toStringAsFixed(1)}%';
      final plies = j['plies'] as Json;
      return ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 22, 24, 32),
        children: [
          ResultBar(
            game: g.id,
            first: n(j['first']),
            draws: n(j['draws']),
            second: n(j['second']),
            height: 30,
            numbers: false,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (name, v) in [
                (s.dbSide(g.first), j['first']),
                (s.dbDraw, j['draws']),
                (s.dbSide(g.second), j['second']),
              ])
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$name ',
                        style: TextStyle(color: p.muted),
                      ),
                      TextSpan(
                        text: share(v),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            s.dbLengths(
              ((plies['average'] as num) / 2).round(),
              (n(plies['shortest']) + 1) ~/ 2,
              (n(plies['longest']) + 1) ~/ 2,
            ),
            style: TextStyle(color: p.muted, height: 1.4),
          ),
          group(s.dbRulesLabel, 'rules', s.dbRules),
          group(s.dbOpenings, 'openings', (x) => x),
          group(s.dbYears, 'years', (x) => x),
          group(
            s.dbRatings,
            'ratings',
            (x) => '$x–${(int.tryParse(x) ?? 0) + 199}',
          ),
          group(s.dbEvents, 'events', (x) => x),
        ],
      );
    },
  );
}

// ------------------------------------------------------------- players

class _PlayersTab extends StatefulWidget {
  const _PlayersTab({
    super.key,
    required this.model,
    required this.db,
    required this.onPlayer,
  });

  final DatabaseModel model;
  final GameDatabase db;
  final ValueChanged<String> onPlayer;

  @override
  State<_PlayersTab> createState() => _PlayersTabState();
}

class _PlayersTabState extends State<_PlayersTab> {
  S get s => S.instance;
  List<Json>? _players;
  Timer? _typing;
  int _run = 0;

  @override
  void initState() {
    super.initState();
    _load('');
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  Future<void> _load(String q) async {
    final run = ++_run;
    try {
      final r = await widget.model.run([
        'players',
        widget.db.name,
        if (q.trim().isNotEmpty) q.trim(),
        '--limit',
        '200',
      ]);
      if (mounted && run == _run) {
        setState(
          () => _players = [for (final x in r['players'] as List) x as Json],
        );
      }
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  Future<void> _rename(String name) async {
    final t = await askText(context, s.dbRenamePlayer, s.nameLabel, name);
    if (t == null || t.trim().isEmpty || t == name) return;
    try {
      await widget.model.run(['rename', widget.db.name, name, t.trim()]);
      await widget.model.changed(widget.db.name);
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final list = _players;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 6),
          child: TextField(
            onChanged: (v) {
              _typing?.cancel();
              _typing = Timer(
                const Duration(milliseconds: 250),
                () => _load(v),
              );
            },
            decoration: InputDecoration(
              isDense: true,
              hintText: s.dbSearchPlayer,
              fillColor: p.raised,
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
        Expanded(
          child: list == null
              ? Center(child: CircularProgressIndicator(color: p.accent))
              : list.isEmpty
              ? Center(
                  child: Text(s.dbNoPlayers, style: TextStyle(color: p.muted)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: list.length,
                  itemBuilder: (context, i) => _row(p, list[i]),
                ),
        ),
      ],
    );
  }

  Widget _row(Palette p, Json x) {
    int n(String k) => (x[k] as num?)?.toInt() ?? 0;
    final name = '${x['name']}';
    final known = n('won') + n('drew') + n('lost');
    final score = known == 0 ? 0 : (n('won') + n('drew') / 2) * 100 / known;
    if (name.isEmpty) return const SizedBox();
    return InkWell(
      onTap: () => widget.onPlayer(name),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 6, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    s.dbPlayerLine(
                      grouped(n('games')),
                      grouped(n('won')),
                      grouped(n('drew')),
                      grouped(n('lost')),
                    ),
                    style: TextStyle(fontSize: 13, color: p.muted),
                  ),
                ],
              ),
            ),
            if (n('elo') > 0)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 16),
                child: Text('${n('elo')}', style: TextStyle(color: p.muted)),
              ),
            Text(
              '${score.round()}%',
              style: TextStyle(fontWeight: FontWeight.w700, color: p.text),
            ),
            PopupMenuButton<int>(
              onSelected: (_) => _rename(name),
              itemBuilder: (_) => [
                PopupMenuItem(value: 1, child: Text(s.dbRenamePlayer)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- trash

class _TrashPage extends StatefulWidget {
  const _TrashPage({required this.model, required this.name});

  final DatabaseModel model;
  final String name;

  @override
  State<_TrashPage> createState() => _TrashPageState();
}

class _TrashPageState extends State<_TrashPage> {
  S get s => S.instance;
  List<GameLine>? _games;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await widget.model.run(['trash', widget.name]);
      if (mounted) {
        setState(
          () => _games = [
            for (final x in r['games'] as List) GameLine(x as Json),
          ],
        );
      }
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  Future<void> _do(List<String> args) async {
    try {
      await widget.model.run(args);
      await widget.model.changed(widget.name);
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final list = _games;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.dbTrash),
        actions: [
          if (list != null && list.isNotEmpty) ...[
            TextButton(
              onPressed: () => _do(['restore', widget.name]),
              child: Text(s.dbRestoreAll),
            ),
            TextButton(
              onPressed: () async {
                if (await confirm(
                  context,
                  s.dbEmptyTrash,
                  s.dbEmptyTrashBody,
                  s.dbDelete,
                )) {
                  await _do(['trash', widget.name, '--empty']);
                }
              },
              child: Text(s.dbEmptyTrash, style: TextStyle(color: p.bad)),
            ),
          ],
        ],
      ),
      body: list == null
          ? Center(child: CircularProgressIndicator(color: p.accent))
          : list.isEmpty
          ? Center(
              child: Text(s.dbTrashEmpty, style: TextStyle(color: p.muted)),
            )
          : PageWidth(
              child: ListView(
                children: [
                  for (final g in list)
                    Row(
                      children: [
                        Expanded(
                          child: GameTile(line: g, many: false, onTap: null),
                        ),
                        IconButton(
                          tooltip: s.dbRestore,
                          onPressed: () =>
                              _do(['restore', widget.name, '${g.id}']),
                          icon: const Icon(Icons.undo_rounded),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}

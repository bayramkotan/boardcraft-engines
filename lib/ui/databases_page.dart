// The databases: the games you keep, of every board. Like the engines, a
// list with its page beside it on wide screens; at the end the example
// databases that come with the app and places to find more games.

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../database.dart';
import '../host.dart';
import 'boards.dart';
import 'database_view.dart';
import 'model.dart';
import 'palette.dart';
import 'strings.dart';
import 'widgets.dart';

/// 12345 -> 12.345 or 12,345.
String grouped(int n) {
  final t = '$n', o = StringBuffer();
  final sep = switch (S.instance.lang) {
    'en' || 'ja' || 'zh' => ',',
    'fr' || 'ru' => '\u202f',
    _ => '.',
  };
  for (var i = 0; i < t.length; i++) {
    if (i > 0 && (t.length - i) % 3 == 0) o.write(sep);
    o.write(t[i]);
  }
  return '$o';
}

void showNote(BuildContext context, String text) =>
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 4)),
    );

/// Asks a yes or no question before something is taken away.
Future<bool> confirm(
  BuildContext context,
  String title,
  String body,
  String yes,
) async {
  final p = Palette.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body, style: TextStyle(color: p.muted, height: 1.4)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(S.instance.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: p.bad,
            foregroundColor: p.bg,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Asks for files of game records; the paths, empty when cancelled.
Future<List<String>> pickRecords(DatabaseModel d) async {
  const ext = [
    'pgn', 'pdn', 'sgf', 'kif', 'kifu', 'ki2', 'csa', 'usi', 'psq', //
    'zst', 'gz', 'zip',
  ];
  final files = await openFiles(
    acceptedTypeGroups: Platform.isAndroid
        ? const []
        : [
            const XTypeGroup(
              label: 'PGN, PDN, SGF, KIF, CSA, ZIP',
              extensions: ext,
            ),
          ],
  );
  final out = <String>[];
  for (final f in files) {
    if (f.path.isNotEmpty && File(f.path).existsSync()) {
      out.add(f.path);
    } else {
      // Android gives some files without a path: a copy is read.
      final name = f.name.split(RegExp(r'[\\/]')).last;
      final t = File('${d.dir.path}${Platform.pathSeparator}tmp-$name');
      t.parent.createSync(recursive: true);
      t.writeAsBytesSync(await f.readAsBytes());
      out.add(t.path);
    }
  }
  return out;
}

/// Copies made by [pickRecords] are not kept.
void dropCopies(DatabaseModel d, List<String> files) {
  for (final f in files) {
    if (f.startsWith('${d.dir.path}${Platform.pathSeparator}tmp-')) {
      try {
        File(f).deleteSync();
      } catch (_) {}
    }
  }
}

/// Imports [files] and says how it went.
Future<void> importInto(
  BuildContext context,
  DatabaseModel d,
  String name,
  List<String> files, {
  String? title,
  String? game,
  bool noDoubles = true,
}) async {
  final s = S.instance;
  try {
    final r = await d.import(
      name,
      files,
      title: title,
      game: game,
      noDoubles: noDoubles,
    );
    if (!context.mounted || r == null) return;
    await _showReport(context, r);
  } catch (x) {
    if (context.mounted) showNote(context, s.failed('$x'));
  } finally {
    dropCopies(d, files);
  }
}

Future<void> _showReport(BuildContext context, Json r) async {
  final s = S.instance;
  int n(String k) => (r[k] as num?)?.toInt() ?? 0;
  final reasons = [for (final x in r['reasons'] as List? ?? []) '$x'];
  if (n('refused') + n('otherGame') + n('cut') == 0) {
    showNote(
      context,
      '${s.dbAdded(grouped(n('added')))}'
      '${n('doubles') > 0 ? ' ${s.dbDoublesLeft(grouped(n('doubles')))}' : ''}',
    );
    return;
  }
  await showDialog<void>(
    context: context,
    builder: (context) {
      final p = Palette.of(context);
      Widget line(String t, [Color? c]) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: TextStyle(color: c ?? p.text, height: 1.4)),
      );
      return AlertDialog(
        title: Text(s.dbAdded(grouped(n('added')))),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (n('doubles') > 0)
                  line(s.dbDoublesLeft(grouped(n('doubles')))),
                if (n('otherGame') > 0)
                  line(s.dbOtherGame(grouped(n('otherGame')))),
                if (n('refused') > 0) line(s.dbRefused(grouped(n('refused')))),
                for (final x in reasons.take(8))
                  Text(x, style: monoStyle.copyWith(color: p.muted)),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.dbOk),
          ),
        ],
      );
    },
  );
}

class DatabasesPage extends StatefulWidget {
  const DatabasesPage({super.key, required this.model});

  final EnginesModel model;

  @override
  State<DatabasesPage> createState() => _DatabasesPageState();
}

class _DatabasesPageState extends State<DatabasesPage> {
  DatabaseModel get d => widget.model.databases;
  S get s => S.instance;

  String? _picked;
  bool _adding = false;

  @override
  void initState() {
    super.initState();
    if (d.list == null) d.load();
  }

  Future<void> _import() async {
    final files = await pickRecords(d);
    if (files.isEmpty || !mounted) return;
    final first = files.first
        .split(RegExp(r'[\\/]'))
        .last
        .replaceAll(RegExp(r'^tmp-|(\.(zst|gz|zip|[a-z0-9]{3,4}))+$'), '');
    final r = await showDialog<(String, String?, bool)>(
      context: context,
      builder: (_) => _NewDatabase(title: first, files: files.length),
    );
    if (r == null || !mounted) {
      dropCopies(d, files);
      return;
    }
    final name = d.freeName(r.$1);
    setState(() => _picked = name);
    await importInto(
      context,
      d,
      name,
      files,
      title: r.$1,
      game: r.$2,
      noDoubles: r.$3,
    );
  }

  Future<void> _create() async {
    final r = await showDialog<(String, String?, bool)>(
      context: context,
      builder: (_) => const _NewDatabase(),
    );
    if (r == null) return;
    try {
      await d.create(r.$1, r.$2 ?? 'chess');
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  Future<void> _example(DbGame g) async {
    try {
      await d.addExample(g, s.dbExampleTitle(s.game(g.id)));
    } catch (x) {
      if (mounted) showNote(context, s.failed('$x'));
    }
  }

  Future<void> _allExamples(List<DbGame> games) async {
    setState(() => _adding = true);
    for (final g in games) {
      if (!mounted || !_adding) break;
      await _example(g);
    }
    if (mounted) setState(() => _adding = false);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (context, _) {
      final p = Palette.of(context);
      if (d.problem != null) return _problem(p);
      final list = d.list;
      if (list == null) {
        return Center(child: CircularProgressIndicator(color: p.accent));
      }
      return LayoutBuilder(
        builder: (context, box) {
          final beside = box.maxWidth >= 980;
          if (!beside) return _list(p, list, false, null);
          final picked =
              list.where((x) => x.name == _picked).firstOrNull ??
              list.firstOrNull;
          return Row(
            children: [
              SizedBox(
                width: (box.maxWidth * 0.3).clamp(330, 400),
                child: _list(p, list, true, picked?.name),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                  child: Material(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: picked == null
                        ? _empty(p)
                        : DatabaseView(
                            key: ValueKey(picked.name),
                            model: d,
                            name: picked.name,
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );

  Widget _problem(Palette p) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              d.problem == 'missing' ? s.dbMissing : s.failed(d.problem!),
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, height: 1.45),
            ),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: d.load, child: Text(s.dbRetry)),
          ],
        ),
      ),
    ),
  );

  Widget _empty(Palette p) => Center(
    child: Padding(
      padding: const EdgeInsets.all(36),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GameBoard('chess', size: 210, live: true),
            const SizedBox(height: 22),
            Text(
              s.dbEmptyTitle,
              textAlign: TextAlign.center,
              style: titleStyle(18, p.text),
            ),
            const SizedBox(height: 8),
            Text(
              s.dbEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.muted, height: 1.45),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _list(
    Palette p,
    List<GameDatabase> list,
    bool beside,
    String? picked,
  ) {
    final pad = beside ? 24.0 : 20.0;
    final running = d.running;
    final total = list.fold<int>(0, (a, x) => a + x.games);
    final left = [
      for (final g in DbGame.all)
        if (d.byName(DatabaseModel.exampleName(g.id)) == null) g,
    ];
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          PageWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 20, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.navDatabases, style: titleStyle(19, p.text)),
                            const SizedBox(height: 5),
                            Text(
                              s.dbTotal(grouped(total)),
                              style: TextStyle(color: p.muted, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      if (!EngineHost.supported)
                        IconButton(
                          tooltip: s.openFolder,
                          onPressed: () => EnginesModel.openFolder(d.dir.path),
                          icon: Icon(Icons.folder_open_rounded, color: p.muted),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 16, pad, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: running == null ? _import : null,
                          child: Text(
                            s.dbImport,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: running == null ? _create : null,
                        child: Text(s.dbNew),
                      ),
                    ],
                  ),
                ),
                if (running != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, 12, pad, 0),
                    child: _Running(
                      job: running,
                      title: d.byName(running.name)?.title ?? running.name,
                      onStop: () {
                        _adding = false;
                        running.cancel();
                      },
                    ),
                  ),
                const SizedBox(height: 10),
                for (final x in list)
                  if (running == null ||
                      !running.isNew ||
                      x.name != running.name)
                    _Row(
                      db: x,
                      picked: x.name == picked,
                      inset: pad - 12,
                      onTap: () => beside
                          ? setState(() => _picked = x.name)
                          : openPage(
                              context,
                              (_) => Scaffold(
                                body: SafeArea(
                                  bottom: false,
                                  child: DatabaseView(
                                    model: d,
                                    name: x.name,
                                    back: true,
                                  ),
                                ),
                              ),
                            ),
                    ),
                if (list.isEmpty && !beside) _empty(p),
                if (left.isNotEmpty) ...[
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, 22, pad - 8, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.dbExamples,
                            style: titleStyle(14, p.text),
                          ),
                        ),
                        if (left.length > 1)
                          TextButton(
                            onPressed: running == null && !_adding
                                ? () => _allExamples(left)
                                : null,
                            child: Text(s.dbAddAll),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(pad, 2, pad, 12),
                    child: Text(
                      s.dbExamplesSub,
                      style: TextStyle(
                        color: p.muted,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad - 4),
                    child: Wrap(
                      spacing: 2,
                      runSpacing: 6,
                      children: [
                        for (final g in left)
                          _ExampleTile(
                            game: g.id,
                            onTap: running == null ? () => _example(g) : null,
                          ),
                      ],
                    ),
                  ),
                ],
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 24, pad, 10),
                  child: Text(s.dbSources, style: titleStyle(14, p.text)),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, x) in _sources.indexed) ...[
                          if (i > 0)
                            Divider(height: 1, indent: 62, color: p.border),
                          _SourceRow(source: x),
                        ],
                      ],
                    ),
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

/// Places with games under a clear licence: (game, name, licence, address).
const List<(String, String, String, String)> _sources = [
  ('chess', 'Lichess', 'CC0', 'https://database.lichess.org/'),
  (
    'chessvariants',
    'Lichess variants',
    'CC0',
    'https://database.lichess.org/#variants',
  ),
  (
    'chess',
    'Lichess broadcasts',
    'CC BY-SA 4.0',
    'https://database.lichess.org/#broadcasts',
  ),
  (
    'go',
    "Joe's Go Database",
    'Public domain',
    'https://pjreddie.com/projects/jgdb/',
  ),
  (
    'go',
    'Andries Brouwer, Go games',
    'Public domain',
    'https://homepages.cwi.nl/~aeb/go/games/',
  ),
];

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.source});

  final (String, String, String, String) source;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final (game, name, licence, url) = source;
    return InkWell(
      onTap: () => EngineHost.supported
          ? copyText(context, url)
          : EnginesModel.openFolder(url),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
        child: Row(
          children: [
            GameBoard(game, size: 34, square: true, radius: 8),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                  Text(licence, style: TextStyle(fontSize: 13, color: p.muted)),
                ],
              ),
            ),
            Icon(
              EngineHost.supported
                  ? Icons.copy_rounded
                  : Icons.open_in_new_rounded,
              size: 19,
              color: p.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({required this.game, required this.onTap});

  final String game;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Opacity(
      opacity: onTap == null ? .5 : 1,
      child: Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: SizedBox(
            width: 88,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Column(
                children: [
                  GameBoard(game, size: 54, square: true, radius: 11),
                  const SizedBox(height: 5),
                  Text(
                    S.instance.game(game),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.db,
    required this.picked,
    required this.inset,
    required this.onTap,
  });

  final GameDatabase db;
  final bool picked;
  final double inset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset, vertical: 1),
      child: Semantics(
        button: true,
        selected: picked,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Ink(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
            decoration: BoxDecoration(
              color: picked ? p.raised : null,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                GameBoard(
                  db.game.isEmpty ? 'chess' : db.game,
                  size: 48,
                  square: true,
                  radius: 11,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        db.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15.5,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        db.error ??
                            '${s.dbGames(grouped(db.games))}, ${formatBytes(db.bytes)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: db.error == null ? p.muted : p.bad,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The import that is going on.
class _Running extends StatelessWidget {
  const _Running({
    required this.job,
    required this.title,
    required this.onStop,
  });

  final DbImport job;
  final String title;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final rate = job.seconds > 0 ? (job.read / job.seconds).round() : 0;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.dbReading(title),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.text),
                ),
              ),
              TextButton(onPressed: onStop, child: Text(s.stop)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                minHeight: 5,
                backgroundColor: p.raised,
                color: p.accent,
              ),
            ),
          ),
          if (job.read > 0) ...[
            const SizedBox(height: 8),
            Text(
              s.dbReadSoFar(grouped(job.read), grouped(rate)),
              style: TextStyle(fontSize: 13, color: p.muted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Name and game of a new database; with files, how they come in.
class _NewDatabase extends StatefulWidget {
  const _NewDatabase({this.title = '', this.files = 0});

  final String title;
  final int files;

  @override
  State<_NewDatabase> createState() => _NewDatabaseState();
}

class _NewDatabaseState extends State<_NewDatabase> {
  late final _name = TextEditingController(text: widget.title);
  late String? _game = widget.files > 0 ? null : 'chess';
  bool _noDoubles = true;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.instance;
    final p = Palette.of(context);
    final many = widget.files > 0;
    return AlertDialog(
      title: Text(many ? s.dbImport : s.dbNewTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              TextField(
                controller: _name,
                autofocus: !many,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: s.nameLabel),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String?>(
                initialValue: _game,
                isExpanded: true,
                decoration: InputDecoration(labelText: s.dbGame),
                items: [
                  if (many)
                    DropdownMenuItem(value: null, child: Text(s.dbGameAuto)),
                  for (final g in DbGame.all)
                    DropdownMenuItem(value: g.id, child: Text(s.game(g.id))),
                ],
                onChanged: (v) => setState(() => _game = v),
              ),
              if (many) ...[
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _noDoubles,
                  onChanged: (v) => setState(() => _noDoubles = v),
                  title: Text(s.dbSkipDoubles),
                ),
              ] else
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    s.dbNewHint,
                    style: TextStyle(color: p.muted, height: 1.4),
                  ),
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
        FilledButton(
          onPressed: _name.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, (
                  _name.text.trim(),
                  _game,
                  _noDoubles,
                )),
          child: Text(many ? s.dbImport : s.dbCreate),
        ),
      ],
    );
  }
}

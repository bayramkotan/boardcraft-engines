// "Connect": how one engine is started and talked to — its program, the
// command line on Linux, Windows, macOS and Android, a first session in
// its protocol, and how to add it to other GUIs (Arena, Cute Chess,
// Sabaki...). Everything can be copied.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../catalog.dart';
import '../engine_protocol.dart';
import '../host.dart';
import '../store.dart';
import 'apps_guide.dart';
import 'palette.dart';
import 'strings.dart';

/// Shows the guide for [e] as a tall sheet.
Future<void> showConnectSheet(
  BuildContext context,
  EngineStore store,
  EngineEntry e,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Palette.of(context).bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.92,
      child: ConnectGuide(store: store, entry: e),
    ),
  );
}

/// The lines a GUI sends first, and what the engine answers.
List<(String, String)> firstSession(String game, GameUse use) {
  final opts = [
    for (final o in use.options.entries)
      if (!o.value.contains('{data:'))
        ('setoption name ${o.key} value ${o.value}', ''),
  ];
  switch (use.protocol) {
    case 'usi':
      return [
        ('usi', 'id name …  ·  usiok'),
        ...opts,
        ('isready', 'readyok'),
        ('usinewgame', ''),
        ('position startpos moves 7g7f', ''),
        ('go btime 0 wtime 0 byoyomi 2000', 'info …  ·  bestmove 3c3d'),
        ('quit', ''),
      ];
    case 'gtp':
      return [
        ('name', '= KataGo'),
        ('boardsize 19', '='),
        ('komi 7.5', '='),
        ('play B Q16', '='),
        ('genmove W', '= D4'),
        ('quit', '='),
      ];
    case 'hub':
      return [
        ('hub', 'id name=Scan version=3.1 …  ·  wait'),
        ('init', 'ready'),
        ('pos pos=Wbbbbbbbbbbbbbbbbbbbbeeeeeeeeeewwwwwwwwwwwwwwwwwwww', ''),
        ('level move-time=1', ''),
        ('go think', 'info depth=16 …  ·  done move=34-30'),
        ('quit', ''),
      ];
    case 'uciBoard' when game.endsWith('draughts') || game == 'checkers':
      return [
        ('uci', 'id name BoardCraft Draughts 1.0  ·  uciok'),
        ('setoption name UCI_Variant value $game', ''),
        ('isready', 'readyok'),
        ('position startpos', ''),
        ('go movetime 1000', 'info depth 12 … pv 40-32  ·  bestmove 40-32'),
        ('quit', ''),
      ];
    case 'uciBoard':
      return [
        ('uci', 'id name BoardCraft Classics 2.1  ·  uciok'),
        ('setoption name UCI_Variant value $game', ''),
        ('isready', 'readyok'),
        ('position startpos', ''),
        ('go movetime 1000', 'info depth 6 … pv -1-24  ·  bestmove -1-24'),
        ('quit', ''),
      ];
    case 'uciMancala':
      return [
        ('uci', 'id name BoardCraft Mancala 2.1  ·  uciok'),
        ('setoption name UCI_Variant value mangala', ''),
        ('isready', 'readyok'),
        ('position startpos moves 3', ''),
        ('go movetime 1000', 'info depth 14 … pv 6 1 4  ·  bestmove 6'),
        ('quit', ''),
      ];
    default:
      final fen = switch (game) {
        'xiangqi' => 'position fen rnbakabnr/9/1c5c1/p1p1p1p1p/9/9/P1P1P1P1P/1C5C1/9/RNBAKABNR w',
        'shatranj' => 'position startpos moves e2e3',
        _ => 'position startpos moves e2e4',
      };
      return [
        ('uci', 'id name …  ·  uciok'),
        ...opts,
        ('isready', 'readyok'),
        ('ucinewgame', ''),
        (fen, ''),
        ('go movetime 1000', 'info depth 20 score cp 31 … pv …  ·  bestmove …'),
        ('quit', ''),
      ];
  }
}

/// Other programs that speak [protocol] (BoardCraft id) for [game].
List<(String, String)> otherGuis(String game, String protocol) {
  switch (protocol) {
    case 'usi':
      return const [
        ('Shogidokoro', 'http://shogidokoro.starfree.jp'),
        ('ShogiGUI', 'http://shogigui.siganus.com'),
        ('Electron Shogi', 'https://github.com/sunfish-shogi/electron-shogi'),
      ];
    case 'gtp':
      return const [
        ('Sabaki', 'https://sabaki.yichuanshen.de'),
        ('Lizzie', 'https://github.com/featurecat/lizzie'),
        ('KaTrain', 'https://github.com/sanderland/katrain'),
      ];
    case 'uciMancala':
    case 'uciBoard':
      return const [];
    case 'uciXiangqi':
    case 'uciFairy':
      if (game == 'xiangqi') {
        return const [
          ('VinXiangQi', 'https://github.com/bupticybee/VinXiangQi'),
          ('Cute Chess (variants)', 'https://github.com/cutechess/cutechess'),
        ];
      }
      return const [
        ('Cute Chess (variants)', 'https://github.com/cutechess/cutechess'),
        ('PyChess', 'https://pychess.github.io'),
        ('Fairy-Stockfish GUIs', 'https://fairy-stockfish.github.io/about/'),
      ];
    default:
      return const [
        ('Arena', 'http://www.playwitharena.de'),
        ('Cute Chess', 'https://github.com/cutechess/cutechess'),
        ('BanksiaGUI', 'https://banksiagui.com'),
        ('Lucas Chess', 'https://lucaschess.pythonanywhere.com'),
        ('En Croissant', 'https://encroissant.org'),
        ('Nibbler', 'https://github.com/rooklift/nibbler'),
        ('Scid vs. PC', 'https://scidvspc.sourceforge.net'),
      ];
  }
}

class ConnectGuide extends StatefulWidget {
  final EngineStore store;
  final EngineEntry entry;

  const ConnectGuide({super.key, required this.store, required this.entry});

  @override
  State<ConnectGuide> createState() => _ConnectGuideState();
}

class _ConnectGuideState extends State<ConnectGuide> {
  final s = S.instance;
  late String game = widget.entry.games.keys.first;
  late String os = Platform.isWindows
      ? 'windows'
      : Platform.isMacOS
      ? 'macos'
      : Platform.isAndroid
      ? 'android'
      : 'linux';

  EngineEntry get e => widget.entry;

  String _quote(String p) => p.contains(' ') ? '"$p"' : p;

  /// The program's path on [os]: the real one on this device, the usual
  /// one elsewhere.
  String _path(String os) {
    final here =
        (Platform.isWindows && os == 'windows') ||
        (Platform.isLinux && os == 'linux') ||
        (Platform.isMacOS && os == 'macos');
    if (here) return widget.store.exeOf(e).path;
    return switch (os) {
      'windows' =>
        '%APPDATA%\\boardcraft-engines\\engines\\${e.id}\\${e.id}.exe',
      'macos' =>
        '~/Library/Application Support/boardcraft-engines/engines/${e.id}/${e.id}',
      _ => '~/.local/share/boardcraft-engines/engines/${e.id}/${e.id}',
    };
  }

  String _commandLine(String os) {
    final args = widget.store.argsFor(e).map(_quote).join(' ');
    final p = _path(os);
    final exe = os == 'windows' ? '& "$p"' : _quote(p);
    return args.isEmpty ? exe : '$exe $args';
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final use = e.games[game]!;
    final installed = widget.store.installed(e) != null;
    final family = protocolFamily(use.protocol);
    final options = widget.store.optionsFor(e, use);
    final guis = otherGuis(game, use.protocol);
    final built = e.files.containsKey(switch (os) {
      'windows' => 'windows-x64',
      'android' => 'android-arm64',
      'macos' => 'macos-arm64',
      _ => 'linux-x64',
    });
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          width: 42,
          height: 4,
          decoration: BoxDecoration(
            color: p.border,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              20,
              14,
              20,
              28 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.accent.withAlpha(36),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.cable_rounded, color: p.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                          ),
                        ),
                        Text(
                          '$family · ${s.connectSub}',
                          style: TextStyle(fontSize: 12.5, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (e.games.length > 1) ...[
                const SizedBox(height: 14),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final g in e.games.keys)
                      ChoiceChip(
                        label: Text(s.game(g)),
                        selected: g == game,
                        onSelected: (_) => setState(() => game = g),
                      ),
                  ],
                ),
              ],
              _Section(s.connectHow, Icons.route_rounded),
              _Steps([
                s.connectStep1(family),
                s.connectStep2,
                if (use.options.isNotEmpty) s.connectStep3,
                s.connectStep4(family),
              ]),
              _Section(s.connectStart, Icons.terminal_rounded),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'linux', label: Text('Linux')),
                  ButtonSegment(value: 'windows', label: Text('Windows')),
                  ButtonSegment(value: 'macos', label: Text('macOS')),
                  ButtonSegment(value: 'android', label: Text('Android')),
                ],
                selected: {os},
                onSelectionChanged: (v) => setState(() => os = v.first),
              ),
              const SizedBox(height: 10),
              if (os == 'android') ...[
                _Note(s.connectAndroid.replaceAll('47811', '$hostPort')),
                _Code(
                  '# ${s.connectAndroidShell}\nnc 127.0.0.1 $hostPort\nrun ${e.id}',
                ),
                _Note(s.connectAndroidApps),
              ] else if (os == 'macos' && !built) ...[
                _Note(s.connectMacos),
                if (e.source.isNotEmpty) _Code(e.source),
              ] else ...[
                if (!built) _Note(s.notForDevice),
                _Label(s.connectProgram),
                _Code(_path(os)),
                _Label(s.connectCommand),
                _Code(_commandLine(os)),
                if (e.args.isNotEmpty) _Note(s.connectArgs),
                if (!installed && os == _thisOs) _Note(s.connectInstallFirst),
              ],
              if (options.isNotEmpty) ...[
                _Label(s.connectOptions),
                _Code(
                  [
                    for (final o in options.entries)
                      'setoption name ${o.key} value ${o.value}',
                  ].join('\n'),
                ),
              ],
              _Section(s.connectSession(family), Icons.forum_outlined),
              _Session(firstSession(game, use)),
              _Section(s.connectOtherGuis, Icons.apps_rounded),
              if (guis.isEmpty)
                _Note(s.connectNoGui)
              else ...[
                _Note(s.connectGuiHow(family)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FilledButton.tonalIcon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            AppsGuidePage(store: widget.store, entry: e),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_rounded),
                    label: Text(s.stepByStep),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (name, url) in guis)
                      ActionChip(
                        avatar: const Icon(Icons.link_rounded, size: 16),
                        label: Text(name),
                        onPressed: () => _copy(context, url),
                      ),
                  ],
                ),
              ],
              _Section(s.connectBoardCraft, Icons.extension_rounded),
              _Note(s.connectBoardCraftBody),
            ],
          ),
        ),
      ],
    );
  }

  String get _thisOs => Platform.isWindows
      ? 'windows'
      : Platform.isMacOS
      ? 'macos'
      : Platform.isAndroid
      ? 'android'
      : 'linux';
}

void _copy(BuildContext context, String text) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Text('${S.instance.copied}: $text'),
      duration: const Duration(seconds: 2),
    ),
  );
}

class _Section extends StatelessWidget {
  final String title;
  final IconData icon;

  const _Section(this.title, this.icon);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: p.accent),
          const SizedBox(width: 8),
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w800,
              color: p.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: Palette.of(context).text,
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  final String text;

  const _Note(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: TextStyle(height: 1.45, color: Palette.of(context).muted),
    ),
  );
}

class _Steps extends StatelessWidget {
  final List<String> steps;

  const _Steps(this.steps);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: p.onAccent,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    steps[i],
                    style: TextStyle(color: p.text, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A copyable block of monospaced text.
class _Code extends StatelessWidget {
  final String text;

  const _Code(this.text);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SelectableText(
              text,
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontFamily: 'monospace',
                fontFamilyFallback: const ['Consolas', 'Menlo', 'Courier'],
                fontSize: 12.5,
                height: 1.5,
                color: p.text,
              ),
            ),
          ),
          IconButton(
            tooltip: S.instance.copy,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.copy_rounded, size: 17, color: p.muted),
            onPressed: () => _copy(context, text),
          ),
        ],
      ),
    );
  }
}

/// A protocol conversation: what the GUI sends (>) and the engine says (<).
class _Session extends StatelessWidget {
  final List<(String, String)> lines;

  const _Session(this.lines);

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final mono = TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: const ['Consolas', 'Menlo', 'Courier'],
      fontSize: 12.5,
      height: 1.55,
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (send, answer) in lines) ...[
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '›  ',
                    style: mono.copyWith(color: p.accent),
                  ),
                  TextSpan(
                    text: send,
                    style: mono.copyWith(color: p.text),
                  ),
                ],
              ),
            ),
            if (answer.isNotEmpty)
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '‹  ',
                      style: mono.copyWith(color: p.good),
                    ),
                    TextSpan(
                      text: answer,
                      style: mono.copyWith(color: p.muted),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

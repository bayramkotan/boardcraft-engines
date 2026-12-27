// The frame of the app: five places — Engines, Databases, Console,
// Learn and Settings — in a bar at the bottom on phones and at the side on wide
// screens, as in BoardCraft. Pages stay alive while another is shown, so a
// console session keeps running; pages opened inside a place keep the bar.

import 'package:flutter/material.dart';

import '../prefs.dart';
import '../store.dart' show appVersion;
import 'bc_icons.dart';
import 'boards.dart';
import 'console_page.dart';
import 'databases_page.dart';
import 'engines_page.dart';
import 'learn_page.dart';
import 'model.dart';
import 'palette.dart';
import 'settings_page.dart';
import 'strings.dart';

class Shell extends StatefulWidget {
  const Shell({super.key, required this.model});

  final EnginesModel model;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  EnginesModel get model => widget.model;
  S get s => S.instance;

  final List<GlobalKey<NavigatorState>> _places = List.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );

  /// Opens a place; pressing the place you are in goes back to its first
  /// page.
  void _go(int i) {
    if (i == model.tab) {
      _places[i].currentState?.popUntil((r) => r.isFirst);
    }
    model.openTab(i);
  }

  Widget _place(int i, WidgetBuilder page) => NavigatorPopHandler<Object?>(
    enabled: model.tab == i,
    onPopWithResult: (_) => _places[i].currentState?.maybePop(),
    child: HeroControllerScope.none(
      child: Navigator(
        key: _places[i],
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => ListenableBuilder(
            listenable: Listenable.merge([model, Prefs.instance]),
            builder: (context, _) => page(context),
          ),
        ),
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    model.addListener(_changed);
    Prefs.instance.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => model.load(askServer: _askServer),
    );
  }

  @override
  void dispose() {
    model.removeListener(_changed);
    Prefs.instance.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Asks whether to start the engine server; can remember the answer.
  Future<bool> _askServer() async {
    if (!mounted) return false;
    final p = Palette.of(context);
    var remember = false;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          icon: Icon(Icons.dns_rounded, color: p.accent),
          title: Text(s.serverAsk),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.serverAskBody, style: TextStyle(color: p.muted)),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: remember,
                onChanged: (v) => setLocal(() => remember = v ?? false),
                title: Text(s.rememberChoice),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.no),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(s.start),
            ),
          ],
        ),
      ),
    );
    final answer = yes ?? false;
    if (remember) model.setServerChoice(answer ? 'start' : 'off');
    return answer;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final items = [
      (BcGlyph.engines, s.navEngines),
      (BcGlyph.databases, s.navDatabases),
      (BcGlyph.console, s.navConsole),
      (BcGlyph.learn, s.navLearn),
      (BcGlyph.settings, s.navSettings),
    ];
    final body = IndexedStack(
      index: model.tab,
      children: [
        _place(0, (_) => EnginesPage(model: model)),
        _place(1, (_) => DatabasesPage(model: model)),
        _place(2, (_) => ConsolePage(model: model)),
        _place(3, (_) => LearnPage(model: model)),
        _place(4, (_) => SettingsPage(model: model)),
      ],
    );
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 840;
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            Material(
              color: p.surface,
              child: SafeArea(
                right: false,
                child: _SideMenu(
                  model: model,
                  items: items,
                  names: width >= 1150,
                  onSelect: _go,
                  onGame: (g) {
                    _places[0].currentState?.popUntil((r) => r.isFirst);
                    model.showGame(g);
                  },
                ),
              ),
            ),
          Expanded(key: const ValueKey('body'), child: body),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : _PlaceBar(items: items, selected: model.tab, onSelect: _go),
    );
  }
}

/// The menu at the side of a wide window: the places with their names, and
/// under the engines the games they play. In a narrower one the pictures
/// only.
class _SideMenu extends StatelessWidget {
  const _SideMenu({
    required this.model,
    required this.items,
    required this.names,
    required this.onSelect,
    required this.onGame,
  });

  final EnginesModel model;
  final List<(BcGlyph, String)> items;
  final bool names;
  final ValueChanged<int> onSelect;
  final ValueChanged<String> onGame;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final s = S.instance;
    final logo = Image.asset(
      'assets/icon.png',
      width: 34,
      height: 34,
      filterQuality: FilterQuality.medium,
    );
    final games = <String>{for (final e in model.engines) ...e.games.keys}
        .toList();
    return SizedBox(
      width: names ? 236 : 76,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              names ? 16 : 0,
              16,
              names ? 10 : 0,
              14,
            ),
            child: names
                ? Row(
                    children: [
                      logo,
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('BoardCraft', style: titleStyle(14, p.text)),
                            Text(
                              'Engines',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: p.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Center(child: logo),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                for (final (i, (glyph, label)) in items.indexed) ...[
                  _entry(p, i, glyph, label),
                  if (i == 0 && names && model.tab == 0)
                    Container(
                      margin: const EdgeInsets.fromLTRB(31, 2, 10, 8),
                      padding: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(color: p.border, width: 1.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _game(p, 'all', s.all),
                          for (final g in games) _game(p, g, s.game(g)),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
          if (names)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 12, 16),
              child: Text(
                '${s.engineCount(model.engines.length, model.installedEngines.length)}\n'
                'BoardCraft Engines v$appVersion',
                style: TextStyle(fontSize: 12, height: 1.5, color: p.muted),
              ),
            ),
        ],
      ),
    );
  }

  Widget _entry(Palette p, int i, BcGlyph glyph, String label) {
    final here = i == model.tab;
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Semantics(
        button: true,
        selected: here,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onSelect(i),
          child: Ink(
            height: 44,
            padding: EdgeInsets.symmetric(horizontal: names ? 12 : 0),
            decoration: BoxDecoration(
              color: here ? p.raised : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: names
                  ? MainAxisAlignment.start
                  : MainAxisAlignment.center,
              children: [
                BcIcon(glyph, size: 22, color: here ? p.accent : p.muted),
                if (names) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: here ? p.text : p.muted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return names ? row : Tooltip(message: label, child: row);
  }

  Widget _game(Palette p, String id, String label) {
    final on = model.filter == id;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(7),
        onTap: () => onGame(id),
        child: Ink(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: on ? p.accent.withAlpha(26) : null,
            borderRadius: BorderRadius.circular(7),
          ),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 20,
                child: id == 'all'
                    ? BcIcon(
                        BcGlyph.engines,
                        size: 20,
                        color: on ? p.accent : p.muted,
                      )
                    : GameBoard(id, size: 20, square: true, radius: 5),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    color: on ? p.accent : p.text.withAlpha(215),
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

/// The main menu of a phone: the places on one bar, and a draughts man that
/// slides to the one you are in.
class _PlaceBar extends StatelessWidget {
  const _PlaceBar({
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  final List<(BcGlyph, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    // The bar grows with the text.
    final h = 56 + 14 * MediaQuery.textScalerOf(context).scale(12) / 12;
    final n = items.length;
    final still = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 10),
          child: SizedBox(
            height: h,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedAlign(
                    duration: Duration(milliseconds: still ? 0 : 300),
                    curve: Curves.easeInOutCubic,
                    alignment: Alignment(-1 + 2 * selected / (n - 1), -1),
                    child: FractionallySizedBox(
                      widthFactor: 1 / n,
                      child: Center(
                        heightFactor: 1,
                        child: CustomPaint(
                          size: const Size(46, 46),
                          painter: _ManPainter(p.accent),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, (glyph, label)) in items.indexed)
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: i == selected,
                          child: InkResponse(
                            onTap: () => onSelect(i),
                            radius: 40,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 46,
                                  child: Center(
                                    child: BcIcon(
                                      glyph,
                                      size: 25,
                                      color: i == selected
                                          ? p.onAccent
                                          : p.muted,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // A long name gets smaller, not cut.
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      label,
                                      maxLines: 1,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 1.1,
                                        fontWeight: FontWeight.w600,
                                        color: i == selected ? p.text : p.muted,
                                      ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A draughts man seen from above, turned on a lathe.
class _ManPainter extends CustomPainter {
  _ManPainter(this.colour);

  final Color colour;

  @override
  bool shouldRepaint(_ManPainter old) => old.colour != colour;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(
      c.translate(0, 2),
      r,
      Paint()..color = Color.lerp(colour, const Color(0xFF000000), 0.45)!,
    );
    canvas.drawCircle(c, r, Paint()..color = colour);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Color.lerp(colour, const Color(0xFF000000), 0.22)!;
    canvas.drawCircle(c, r - 3.5, ring);
  }
}

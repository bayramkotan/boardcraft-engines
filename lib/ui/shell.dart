// The frame of the app: five places — Engines, Databases, Console,
// Learn and Settings — in a bar at the bottom on phones and along the top on
// wide screens, as in BoardCraft. Pages stay alive while another is shown, so a
// console session keeps running; pages opened inside a place keep the bar.

import 'package:flutter/material.dart';

import '../prefs.dart';
import 'bc_icons.dart';
import 'console_page.dart';
import 'databases_page.dart';
import 'engines_page.dart';
import 'learn_page.dart';
import 'model.dart';
import 'palette.dart';
import 'settings_page.dart';
import 'strings.dart';
import 'widgets.dart';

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
      body: Column(
        children: [
          if (wide) _TopBar(selected: model.tab, items: items, onSelect: _go),
          Expanded(key: const ValueKey('body'), child: body),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : _PlaceBar(items: items, selected: model.tab, onSelect: _go),
    );
  }
}

/// The bar along the top of a wide window: the places as tabs, and the
/// settings at the end. The games of the engines stand on the
/// shelf of their page.
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.selected,
    required this.items,
    required this.onSelect,
  });

  final int selected;
  final List<(BcGlyph, String)> items;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final last = items.length - 1;
    final (settings, settingsName) = items[last];
    return Material(
      color: p.surface,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 60,
          child: LayoutBuilder(
            builder: (context, box) {
              final roomy = box.maxWidth >= 1080;
              return Row(
                children: [
                  const SizedBox(width: 18),
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onSelect(0),
                    child: Ltr(
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/icon.png',
                            width: 34,
                            height: 34,
                            filterQuality: FilterQuality.medium,
                          ),
                          if (roomy) ...[
                            const SizedBox(width: 11),
                            Text('BoardCraft', style: titleStyle(16, p.text)),
                            const SizedBox(width: 6),
                            Text('Engines', style: titleStyle(16, p.accent)),
                          ],
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: roomy ? 30 : 14),
                  for (final (i, (glyph, label)) in items.indexed)
                    if (i < last) _tab(p, i, glyph, label),
                  const Spacer(),
                  Tooltip(
                    message: settingsName,
                    child: InkResponse(
                      radius: 24,
                      onTap: () => onSelect(last),
                      child: Padding(
                        padding: const EdgeInsets.all(9),
                        child: BcIcon(
                          settings,
                          size: 24,
                          color: selected == last ? p.accent : p.muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _tab(Palette p, int i, BcGlyph glyph, String label) {
    final on = i == selected;
    return Semantics(
      button: true,
      selected: on,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
        child: Material(
          color: on ? p.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(13),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelect(i),
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              child: Row(
                children: [
                  BcIcon(glyph, size: 21, color: on ? p.onAccent : p.muted),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: on ? p.onAccent : p.text,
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
                    alignment: AlignmentDirectional(
                      -1 + 2 * selected / (n - 1),
                      -1,
                    ),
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

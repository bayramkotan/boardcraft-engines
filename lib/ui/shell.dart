// The frame of the app: four places — Engines, Console, Learn and
// Settings — in a bar at the bottom on phones and at the side on wide
// screens. The place you are in is marked by a man that slides along the
// bar, as on a board. Pages stay alive while another is shown, so a
// console session keeps running; pages opened inside a place keep the bar.

import 'package:flutter/material.dart';

import '../prefs.dart';
import 'console_page.dart';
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
    4,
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
      (Icons.grid_view_outlined, Icons.grid_view_rounded, s.navEngines),
      (Icons.terminal_outlined, Icons.terminal_rounded, s.navConsole),
      (Icons.school_outlined, Icons.school_rounded, s.navLearn),
      (Icons.tune_outlined, Icons.tune_rounded, s.navSettings),
    ];
    final body = IndexedStack(
      index: model.tab,
      children: [
        _place(0, (_) => EnginesPage(model: model)),
        _place(1, (_) => ConsolePage(model: model)),
        _place(2, (_) => LearnPage(model: model)),
        _place(3, (_) => SettingsPage(model: model)),
      ],
    );
    final wide = MediaQuery.sizeOf(context).width >= 840;
    final bar = _PlaceBar(
      items: items,
      selected: model.tab,
      onSelect: _go,
      axis: wide ? Axis.vertical : Axis.horizontal,
    );
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            ColoredBox(
              color: p.surface,
              child: SafeArea(
                right: false,
                child: Column(
                  children: [
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(
                        'assets/icon.png',
                        width: 46,
                        height: 46,
                      ),
                    ),
                    const SizedBox(height: 26),
                    bar,
                  ],
                ),
              ),
            ),
          Expanded(key: const ValueKey('body'), child: body),
        ],
      ),
      bottomNavigationBar: wide ? null : bar,
    );
  }
}

/// The places of the app, with a man standing on the one shown.
class _PlaceBar extends StatelessWidget {
  const _PlaceBar({
    required this.items,
    required this.selected,
    required this.onSelect,
    required this.axis,
  });

  final List<(IconData, IconData, String)> items;
  final int selected;
  final ValueChanged<int> onSelect;
  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final side = axis == Axis.vertical;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    // The height of a cell grows with the text.
    final cell = side ? 62 + 16 * scale : 54 + 14 * scale;
    final still = MediaQuery.disableAnimationsOf(context);
    final n = items.length;
    final cells = [
      for (var i = 0; i < n; i++)
        Semantics(
          selected: i == selected,
          button: true,
          child: InkResponse(
            onTap: () => onSelect(i),
            radius: 44,
            highlightShape: BoxShape.circle,
            child: SizedBox(
              width: side ? 96 : null,
              height: cell,
              child: Column(
                children: [
                  SizedBox(
                    height: 46,
                    child: Icon(
                      i == selected ? items[i].$2 : items[i].$1,
                      size: 23,
                      color: i == selected ? p.onAccent : p.muted,
                    ),
                  ),
                  Text(
                    items[i].$3,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: FontWeight.w600,
                      color: i == selected ? p.text : p.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
    final man = AnimatedAlign(
      duration: Duration(milliseconds: still ? 0 : 320),
      curve: Curves.easeInOutCubic,
      alignment: side
          ? Alignment(0, -1 + 2 * selected / (n - 1))
          : Alignment(-1 + 2 * selected / (n - 1), 0),
      child: SizedBox(
        width: side ? 96 : null,
        height: cell,
        child: FractionallySizedBox(
          widthFactor: side ? 1 : 1 / n,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 1),
              child: CustomPaint(
                size: const Size(44, 44),
                painter: _ManPainter(p.accent),
              ),
            ),
          ),
        ),
      ),
    );
    if (side) {
      return SizedBox(
        width: 96,
        height: cell * n,
        child: Stack(
          children: [
            man,
            Column(children: cells),
          ],
        ),
      );
    }
    return ColoredBox(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SizedBox(
            height: cell,
            child: Stack(
              children: [
                Positioned.fill(child: man),
                Row(children: [for (final c in cells) Expanded(child: c)]),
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

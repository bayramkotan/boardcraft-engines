// The frame of the app: four places — Engines, Console, Learn and
// Settings — in a bar at the bottom on phones and a rail at the side on
// wide screens. Pages stay alive while another is shown, so a console
// session keeps running.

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
    final pages = [
      EnginesPage(model: model),
      ConsolePage(model: model),
      LearnPage(model: model),
      SettingsPage(model: model),
    ];
    final items = [
      (Icons.memory_outlined, Icons.memory_rounded, s.navEngines),
      (Icons.terminal_outlined, Icons.terminal_rounded, s.navConsole),
      (Icons.school_outlined, Icons.school_rounded, s.navLearn),
      (Icons.tune_outlined, Icons.tune_rounded, s.navSettings),
    ];
    final body = IndexedStack(index: model.tab, children: pages);
    final wide = MediaQuery.sizeOf(context).width >= 840;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: model.tab,
              onDestinationSelected: model.openTab,
              labelType: NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset('assets/icon.png', width: 42, height: 42),
                ),
              ),
              destinations: [
                for (final (off, on, label) in items)
                  NavigationRailDestination(
                    icon: Icon(off),
                    selectedIcon: Icon(on),
                    label: Text(label),
                  ),
              ],
            ),
            VerticalDivider(width: 1, color: p.border),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: model.tab,
        onDestinationSelected: model.openTab,
        height: 68,
        destinations: [
          for (final (off, on, label) in items)
            NavigationDestination(
              icon: Icon(off),
              selectedIcon: Icon(on),
              label: label,
            ),
        ],
      ),
    );
  }
}

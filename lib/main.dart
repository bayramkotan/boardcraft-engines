import 'package:flutter/material.dart';

import 'prefs.dart';
import 'screenshots.dart';
import 'store.dart';
import 'ui/model.dart';
import 'ui/palette.dart';
import 'ui/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await EngineStore.open();
  await Prefs.instance.load(store.root);
  final model = EnginesModel(store);
  runApp(EnginesApp(model: model));
  // README screenshots (BCE_SCREENSHOTS=<folder>, the screenshots workflow).
  if (screenshotDir != null) takeScreenshots(model);
}

class EnginesApp extends StatelessWidget {
  const EnginesApp({super.key, required this.model});

  final EnginesModel model;

  @override
  Widget build(BuildContext context) {
    final prefs = Prefs.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([screenshotTheme, prefs]),
      builder: (context, _) => MaterialApp(
        title: 'BoardCraft Engines',
        debugShowCheckedModeBanner: false,
        navigatorKey: screenshotNavigator,
        theme: buildTheme(Brightness.light, prefs.accent),
        darkTheme: buildTheme(Brightness.dark, prefs.accent),
        themeMode: screenshotDir == null
            ? themeModeOf(prefs.theme)
            : screenshotTheme.value,
        builder: (context, child) => screenshotFrame(context, child!),
        home: Shell(model: model),
      ),
    );
  }
}

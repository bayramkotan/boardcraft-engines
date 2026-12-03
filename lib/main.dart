import 'package:flutter/material.dart';

import 'screenshots.dart';
import 'ui/home.dart';
import 'ui/palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EnginesApp());
  // README screenshots (BCE_SCREENSHOTS=<folder>, the screenshots workflow).
  if (screenshotDir != null) takeScreenshots();
}

class EnginesApp extends StatelessWidget {
  const EnginesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: screenshotTheme,
      builder: (context, mode, _) => MaterialApp(
        title: 'BoardCraft Engines',
        debugShowCheckedModeBanner: false,
        navigatorKey: screenshotNavigator,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: screenshotDir == null ? ThemeMode.system : mode,
        builder: (context, child) => screenshotFrame(context, child!),
        home: const HomePage(),
      ),
    );
  }
}

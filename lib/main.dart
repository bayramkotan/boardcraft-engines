import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'desktop_icon.dart';
import 'prefs.dart';
import 'screenshots.dart';
import 'store.dart';
import 'ui/model.dart';
import 'ui/palette.dart';
import 'ui/shell.dart';
import 'ui/strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await EngineStore.open();
  await Prefs.instance.load(store.root);
  final model = EnginesModel(store);
  runApp(EnginesApp(model: model));
  if (kReleaseMode && screenshotDir == null) {
    unawaited(refreshDesktopIcon(store));
  }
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
        theme: buildTheme(
          Brightness.light,
          prefs.accent,
          false,
          prefs.density == 'compact',
        ),
        darkTheme: buildTheme(
          Brightness.dark,
          prefs.accent,
          prefs.theme == 'black',
          prefs.density == 'compact',
        ),
        themeMode: screenshotDir == null
            ? themeModeOf(prefs.theme)
            : screenshotTheme.value,
        // The text size chosen in the settings, on top of the system's.
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          final factor = (mq.textScaler.scale(1) * prefs.textFactor).clamp(
            0.8,
            2.2,
          );
          return MediaQuery(
            data: mq.copyWith(textScaler: TextScaler.linear(factor)),
            child: Directionality(
              textDirection: S.instance.rtl
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: screenshotFrame(context, child!),
            ),
          );
        },
        home: Shell(model: model),
      ),
    );
  }
}

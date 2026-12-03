// Screenshots for the README, taken by the app itself: started with the
// environment variable BCE_SCREENSHOTS=<folder> (the screenshots workflow
// runs the Linux build under a virtual screen), the app draws itself in a
// phone-sized frame, shows the catalogue and the Connect guide in the
// dark and the light theme, an engine's page, the guides for other apps,
// Learn, the console and the settings, saves each as a PNG and quits.

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'ui/apps_guide.dart';
import 'ui/connect_sheet.dart';
import 'ui/engine_page.dart';
import 'ui/learn_content.dart';
import 'ui/learn_page.dart';
import 'ui/model.dart';

/// The folder screenshots go to, or null in normal use.
final String? screenshotDir = Platform.environment['BCE_SCREENSHOTS'];

final GlobalKey _frame = GlobalKey();
final GlobalKey<NavigatorState> screenshotNavigator = GlobalKey();

/// The theme while screenshots are taken.
final ValueNotifier<ThemeMode> screenshotTheme = ValueNotifier(ThemeMode.dark);

Widget screenshotFrame(BuildContext context, Widget child) {
  if (screenshotDir == null) return child;
  const size = Size(412, 892);
  return ColoredBox(
    color: const Color(0xFF000000),
    child: Center(
      child: FittedBox(
        child: SizedBox.fromSize(
          size: size,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(size: size, padding: EdgeInsets.zero),
            child: RepaintBoundary(key: _frame, child: child),
          ),
        ),
      ),
    ),
  );
}

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

Future<void> _shot(String name) async {
  await _wait(1500);
  final box = _frame.currentContext?.findRenderObject();
  if (box is! RenderRepaintBoundary) return;
  final image = await box.toImage(pixelRatio: 2.5);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  if (data == null) return;
  File('$screenshotDir${Platform.pathSeparator}engines-$name.png')
      .writeAsBytesSync(data.buffer.asUint8List());
}

Future<void> _push(Widget page) async {
  screenshotNavigator.currentState?.push(
    MaterialPageRoute<void>(builder: (_) => page),
  );
  await _wait(1400);
}

void _pop() => screenshotNavigator.currentState?.maybePop();

/// Takes the screenshots and quits.
Future<void> takeScreenshots(EnginesModel model) async {
  final dir = screenshotDir;
  if (dir == null) return;
  Directory(dir).createSync(recursive: true);
  try {
    // The catalogue comes from the repository; give it time.
    await _wait(9000);
    final stockfish = model.byId('stockfish');
    final mancala = model.byId('bc-mancala');
    for (final (mode, name) in const [
      (ThemeMode.dark, 'dark'),
      (ThemeMode.light, 'light'),
    ]) {
      screenshotTheme.value = mode;
      model.openTab(0);
      await _shot('home-$name');
      final ctx = screenshotNavigator.currentContext;
      if (stockfish != null && ctx != null && ctx.mounted) {
        unawaited(showConnectSheet(ctx, model.store, stockfish));
        await _wait(1200);
        await _shot('connect-$name');
        _pop();
        await _wait(800);
      }
    }
    screenshotTheme.value = ThemeMode.dark;
    final ctx = screenshotNavigator.currentContext;
    if (mancala != null && ctx != null && ctx.mounted) {
      unawaited(showConnectSheet(ctx, model.store, mancala));
      await _wait(1200);
      await _shot('connect-mancala');
      _pop();
      await _wait(800);
    }
    if (stockfish != null) {
      await _push(EnginePage(model: model, entry: stockfish));
      await _shot('engine');
      _pop();
      await _wait(600);
      await _push(AppsGuidePage(store: model.store, entry: stockfish));
      await _shot('apps');
      _pop();
      await _wait(600);
    }
    model.openTab(2);
    await _shot('learn');
    await _push(LessonPage(lesson: lessons[2], model: model));
    await _shot('lesson');
    _pop();
    await _wait(600);
    model.openTab(1);
    await _shot('console');
    model.openTab(3);
    await _shot('settings');
    model.openTab(0);
  } catch (e) {
    stderr.writeln('screenshots: $e');
  }
  await _wait(400);
  exit(0);
}

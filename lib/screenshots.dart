// Screenshots for the README, taken by the app itself: started with the
// environment variable BCE_SCREENSHOTS=<folder> (the screenshots workflow
// runs the Linux build under a virtual screen), the app draws itself in a
// phone-sized frame, shows the catalogue and the Connect guide in the
// dark and the light theme, saves each as a PNG and quits.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The folder screenshots go to, or null in normal use.
final String? screenshotDir = Platform.environment['BCE_SCREENSHOTS'];

final GlobalKey _frame = GlobalKey();
final GlobalKey<NavigatorState> screenshotNavigator = GlobalKey();

/// The theme while screenshots are taken.
final ValueNotifier<ThemeMode> screenshotTheme = ValueNotifier(ThemeMode.dark);

/// Opens the Connect guide of an engine (set by the home page).
void Function(String id)? openConnectFor;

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

/// Takes the screenshots and quits.
Future<void> takeScreenshots() async {
  final dir = screenshotDir;
  if (dir == null) return;
  Directory(dir).createSync(recursive: true);
  try {
    // The catalogue comes from the repository; give it time.
    await _wait(9000);
    for (final (mode, name) in const [
      (ThemeMode.dark, 'dark'),
      (ThemeMode.light, 'light'),
    ]) {
      screenshotTheme.value = mode;
      await _shot('home-$name');
      openConnectFor?.call('stockfish');
      await _wait(1200);
      await _shot('connect-$name');
      screenshotNavigator.currentState?.maybePop();
      await _wait(800);
    }
    openConnectFor?.call('bc-mancala');
    await _wait(1200);
    screenshotTheme.value = ThemeMode.dark;
    await _shot('connect-mancala');
  } catch (e) {
    stderr.writeln('screenshots: $e');
  }
  await _wait(400);
  exit(0);
}

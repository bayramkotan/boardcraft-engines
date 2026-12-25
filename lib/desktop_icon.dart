// The app's icon on the desktop.
//
// Linux: a window under Wayland has no icon of its own; the desktop takes
// it from the .desktop file whose name is the app's id. A program that is
// only unpacked (tar.gz, AppImage) has none, so the app writes its own
// entry, for this user only, and keeps it up to date.
//
// Windows: Explorer keeps old icons in a cache, also for a program that
// was replaced. The first start of a version asks it to read them again.

import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import 'store.dart';

/// The id of the Linux app (tool/setup_linux.py sets the same one).
const String linuxAppId = 'tech.kotan.boardcraft_engines';

/// The menu entry that starts [program].
String desktopEntry(String program, String icon) {
  // Reserved characters of the Exec key.
  final quoted = program
      .replaceAllMapped(RegExp(r'[\\"`$]'), (m) => '\\\\${m[0]}')
      .replaceAll('%', '%%');
  return '[Desktop Entry]\n'
      'Type=Application\n'
      'Name=BoardCraft Engines\n'
      'Comment=Download and run chess, shogi, xiangqi, go and draughts engines\n'
      'Exec="$quoted"\n'
      'Icon=$icon\n'
      'Categories=Game;BoardGame;\n'
      'StartupWMClass=$linuxAppId\n'
      'Terminal=false\n';
}

/// Never stops the app: without it only the icon is missing or old.
Future<void> refreshDesktopIcon(EngineStore store) async {
  try {
    if (Platform.isLinux) {
      await _linux();
    } else if (Platform.isWindows) {
      final mark = File('${store.root.path}\\icon_version');
      if (mark.existsSync() && mark.readAsStringSync() == appVersion) return;
      await Process.run('ie4uinit.exe', ['-show']);
      mark.writeAsStringSync(appVersion);
    }
  } catch (_) {}
}

Future<void> _linux() async {
  final env = Platform.environment;
  final home = env['HOME'] ?? '';
  final set = env['XDG_DATA_HOME'] ?? '';
  if (set.isEmpty && home.isEmpty) return;
  final data = set.isNotEmpty ? set : '$home/.local/share';
  // An AppImage runs from a mount that goes away; the file itself stays.
  final program = env['APPIMAGE'] ?? Platform.resolvedExecutable;

  final bytes = (await rootBundle.load('assets/icon.png')).buffer.asUint8List();
  final icon = File('$data/icons/hicolor/512x512/apps/$linuxAppId.png');
  final sameIcon = icon.existsSync() && _same(icon.readAsBytesSync(), bytes);
  if (!sameIcon) {
    icon.parent.createSync(recursive: true);
    icon.writeAsBytesSync(bytes);
  }
  final entry = File('$data/applications/$linuxAppId.desktop');
  final text = desktopEntry(program, icon.path);
  final sameEntry = entry.existsSync() && entry.readAsStringSync() == text;
  if (!sameEntry) {
    entry.parent.createSync(recursive: true);
    entry.writeAsStringSync(text);
  }
  if (sameIcon && sameEntry) return;
  // KDE and others keep a list of the entries; whichever is there renews it.
  for (final (tool, args) in [
    ('update-desktop-database', [entry.parent.path]),
    ('kbuildsycoca6', <String>[]),
  ]) {
    try {
      await Process.run(tool, args);
    } catch (_) {}
  }
}

bool _same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

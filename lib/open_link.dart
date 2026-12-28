// Opens a web page in the browser: on Android through MainActivity
// (channel boardcraft_engines/host, tool/android/MainActivity.kt), on
// the desktop with the system's own command.

import 'dart:io';

import 'package:flutter/services.dart';

const _channel = MethodChannel('boardcraft_engines/host');

/// False when no browser could be opened.
Future<bool> openLink(String url) async {
  try {
    if (Platform.isAndroid) {
      return await _channel.invokeMethod<bool>('browse', {'url': url}) ?? false;
    }
    final (program, args) = Platform.isWindows
        ? ('rundll32', ['url.dll,FileProtocolHandler', url])
        : (Platform.isMacOS ? 'open' : 'xdg-open', [url]);
    await Process.start(program, args, mode: ProcessStartMode.detached);
    return true;
  } catch (_) {
    return false;
  }
}

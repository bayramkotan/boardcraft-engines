// The engine server on Android: a foreground service of this app that
// runs the installed engines for BoardCraft (only this app may run
// programs from its own folder). BoardCraft connects to 127.0.0.1:47811
// (or the port chosen in Settings when "Custom port" is on)
// and sends one line:
//   list            -> the registry (JSON), then the connection closes
//   run <id>        -> the engine starts; from then on every line is
//                      passed to it and every line it prints comes back
// The service itself is Kotlin (tool/android/EngineHostService.kt); this
// file only starts, stops and asks about it.

import 'dart:io';

import 'package:flutter/services.dart';

import 'prefs.dart';

/// The server's port: the default 47811 unless a custom port is turned on
/// in Settings.
int get hostPort =>
    Prefs.instance.customPort ? Prefs.instance.port : Prefs.defaultPort;

class EngineHost {
  static const _channel = MethodChannel('boardcraft_engines/host');

  static bool get supported => Platform.isAndroid;

  static Future<bool> running() async {
    if (!supported) return false;
    try {
      final s = await Socket.connect(
        InternetAddress.loopbackIPv4,
        hostPort,
        timeout: const Duration(milliseconds: 600),
      );
      s.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> start() async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('start', {'port': hostPort});
    } catch (_) {}
  }

  static Future<void> stop() async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }
}

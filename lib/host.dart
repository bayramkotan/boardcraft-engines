// The engine server on Android: a foreground service of this app that
// runs the installed engines for BoardCraft (only this app may run
// programs from its own folder). BoardCraft connects to 127.0.0.1:47811
// and sends one line:
//   list            -> the registry (JSON), then the connection closes
//   run <id>        -> the engine starts; from then on every line is
//                      passed to it and every line it prints comes back
// The service itself is Kotlin (tool/android/EngineHostService.kt); this
// file only starts, stops and asks about it.

import 'dart:io';

import 'package:flutter/services.dart';

const int hostPort = 47811;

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
      await _channel.invokeMethod<void>('start');
    } catch (_) {}
  }

  static Future<void> stop() async {
    if (!supported) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
  }
}

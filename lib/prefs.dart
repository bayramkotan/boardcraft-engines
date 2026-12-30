// The app's own settings: language, look (theme, accent, text size,
// density), what the app does on its own (catalogue at start, engine
// updates), the defaults every engine gets (threads, hash), launchers for
// other programs and the console. Kept in prefs.json in the app folder;
// every screen listens to it.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class Prefs extends ChangeNotifier {
  Prefs._();

  static final Prefs instance = Prefs._();

  File? _file;

  /// 'system' or a language code (the keys of S.languages).
  String language = 'system';

  /// 'system', 'dark', 'light' or 'black' (dark with true black, for
  /// OLED screens).
  String theme = 'system';

  /// One of [accents].
  String accent = 'brass';

  /// Text size: one of [textScales].
  String textScale = 'normal';

  /// 'comfortable' or 'compact' (tighter lists and buttons).
  String density = 'comfortable';

  /// Fetch the newest catalogue when the app opens.
  bool catalogAtStart = true;

  /// Show the free closed-source engines (downloaded from their authors).
  bool showClosed = true;

  /// Threads and hash (MB) every engine gets unless it has its own value
  /// (0: the engine's own default).
  int defaultThreads = 0;
  int defaultHash = 0;

  /// Desktop: a launcher for every installed engine in one folder, so
  /// other programs can use a path that never changes.
  bool launchers = true;

  /// Console: text size and the time in front of every line.
  double consoleFont = 12;
  bool consoleTimes = false;

  /// Android engine server: its own port instead of the default (47811)
  /// only when [customPort] is on; BoardCraft has the same setting.
  bool customPort = false;
  int port = defaultPort;

  static const int defaultPort = 47811;

  /// Minutes without an engine after which the engine server of Android
  /// stops by itself; 0: it stays on (read by EngineHostService.kt).
  int serverIdle = 10;

  /// A port a user may choose (not a privileged one).
  static bool validPort(int p) => p >= 1024 && p <= 65535;

  static const Map<String, double> textScales = {
    'small': 0.9,
    'normal': 1.0,
    'large': 1.15,
    'larger': 1.3,
  };

  /// The text size as a factor.
  double get textFactor => textScales[textScale] ?? 1.0;

  /// Lessons of Learn already opened.
  Set<String> read = {};

  /// Accent colours: name -> (dark theme, light theme) ARGB.
  static const Map<String, (int, int)> accents = {
    'brass': (0xFFF2B950, 0xFF9A5608),
    'emerald': (0xFF4CC38A, 0xFF1F8A5B),
    'ocean': (0xFF5AA9F0, 0xFF1F6FB8),
    'violet': (0xFFA98BF5, 0xFF6B4BC8),
    'coral': (0xFFF0806A, 0xFFC4513B),
    'slate': (0xFFAEB8C4, 0xFF4F5B69),
    'rose': (0xFFF07AA4, 0xFFC03B6E),
    'teal': (0xFF4FC9C2, 0xFF13857F),
    'amber': (0xFFF5C451, 0xFF875B00),
  };

  Future<void> load(Directory root) async {
    final f = File('${root.path}${Platform.pathSeparator}prefs.json');
    _file = f;
    try {
      final j = jsonDecode(f.readAsStringSync());
      if (j is Map) {
        language = '${j['language'] ?? language}';
        theme = '${j['theme'] ?? theme}';
        accent = '${j['accent'] ?? accent}';
        read = {for (final x in (j['read'] as List?) ?? const []) '$x'};
        textScale = '${j['textScale'] ?? textScale}';
        density = '${j['density'] ?? density}';
        catalogAtStart = j['catalogAtStart'] != false;
        showClosed = j['showClosed'] != false;
        defaultThreads = _int(j['defaultThreads']);
        defaultHash = _int(j['defaultHash']);
        launchers = j['launchers'] != false;
        consoleFont = (j['consoleFont'] is num)
            ? (j['consoleFont'] as num).toDouble().clamp(9, 20)
            : 12;
        consoleTimes = j['consoleTimes'] == true;
        customPort = j['customPort'] == true;
        final pt = j['port'];
        final idle = j['serverIdle'];
        serverIdle = idle is num ? idle.toInt().clamp(0, 1440) : 10;
        port = pt is num && validPort(pt.toInt()) ? pt.toInt() : defaultPort;
      }
    } catch (_) {
      // Older versions kept only the theme, in its own file.
      try {
        final old = File('${root.path}${Platform.pathSeparator}theme');
        final v = old.readAsStringSync().trim();
        if (v == 'dark' || v == 'light') theme = v;
      } catch (_) {}
    }
    if (!accents.containsKey(accent)) accent = 'brass';
    if (!const {'dark', 'light', 'black'}.contains(theme)) theme = 'system';
    if (!textScales.containsKey(textScale)) textScale = 'normal';
    if (density != 'compact') density = 'comfortable';
  }

  static int _int(Object? v) => v is num ? v.toInt().clamp(0, 65536) : 0;

  void _save() {
    try {
      _file?.writeAsStringSync(
        jsonEncode({
          'language': language,
          'theme': theme,
          'accent': accent,
          'read': read.toList(),
          'textScale': textScale,
          'density': density,
          'catalogAtStart': catalogAtStart,
          'showClosed': showClosed,
          'defaultThreads': defaultThreads,
          'defaultHash': defaultHash,
          'launchers': launchers,
          'consoleFont': consoleFont,
          'consoleTimes': consoleTimes,
          'customPort': customPort,
          'port': port,
          'serverIdle': serverIdle,
        }),
      );
    } catch (_) {}
    notifyListeners();
  }

  void setLanguage(String v) {
    language = v;
    _save();
  }

  void setTheme(String v) {
    theme = v;
    _save();
  }

  void markRead(String lesson) {
    if (read.add(lesson)) _save();
  }

  void setAccent(String v) {
    accent = v;
    _save();
  }

  /// Changes one setting by name and saves (the settings page).
  void set(void Function(Prefs p) change) {
    change(this);
    _save();
  }

  /// Every setting back to its default (language and lessons stay).
  void reset() {
    theme = 'system';
    accent = 'brass';
    textScale = 'normal';
    density = 'comfortable';
    catalogAtStart = true;
    showClosed = true;
    defaultThreads = 0;
    defaultHash = 0;
    launchers = true;
    consoleFont = 12;
    consoleTimes = false;
    customPort = false;
    port = defaultPort;
    serverIdle = 10;
    _save();
  }

  /// The language to show: the chosen one, or the system's when it is one
  /// of ours, else English.
  String get languageCode {
    if (language != 'system') return language;
    final sys = Platform.localeName.toLowerCase().split(RegExp('[-_.]')).first;
    const ours = {
      'en', 'tr', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ja', 'zh', //
      'ar', 'fa', 'ur', 'hi', 'id', 'az', 'ko',
    };
    return ours.contains(sys) ? sys : 'en';
  }
}

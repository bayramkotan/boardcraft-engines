// The app's own settings: language, light or dark look and accent colour.
// Kept in prefs.json in the app folder; every screen listens to it.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class Prefs extends ChangeNotifier {
  Prefs._();

  static final Prefs instance = Prefs._();

  File? _file;

  /// 'system' or a language code (en, tr, de, es, fr, it, pt, ru, ja, zh).
  String language = 'system';

  /// 'system', 'dark' or 'light'.
  String theme = 'system';

  /// One of [accents].
  String accent = 'brass';

  /// Lessons of Learn already opened.
  Set<String> read = {};

  /// Accent colours: name -> (dark theme, light theme) ARGB.
  static const Map<String, (int, int)> accents = {
    'brass': (0xFFE0A84A, 0xFFB37A1C),
    'emerald': (0xFF4CC38A, 0xFF1F8A5B),
    'ocean': (0xFF5AA9F0, 0xFF1F6FB8),
    'violet': (0xFFA98BF5, 0xFF6B4BC8),
    'coral': (0xFFF0806A, 0xFFC4513B),
    'slate': (0xFFAEB8C4, 0xFF4F5B69),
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
    if (theme != 'dark' && theme != 'light') theme = 'system';
  }

  void _save() {
    try {
      _file?.writeAsStringSync(
        jsonEncode({
          'language': language,
          'theme': theme,
          'accent': accent,
          'read': read.toList(),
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

  /// The language to show: the chosen one, or the system's when it is one
  /// of ours, else English.
  String get languageCode {
    if (language != 'system') return language;
    final sys = Platform.localeName.toLowerCase().split(RegExp('[-_.]')).first;
    const ours = {'en', 'tr', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ja', 'zh'};
    return ours.contains(sys) ? sys : 'en';
  }
}

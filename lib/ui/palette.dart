// Colours and theme: a quiet graphite base with one brass accent, the
// colours of a wooden board's fittings rather than a stock Material blue.

import 'package:flutter/material.dart';

import '../prefs.dart';

ThemeMode themeModeOf(String v) => switch (v) {
  'dark' || 'black' => ThemeMode.dark,
  'light' => ThemeMode.light,
  _ => ThemeMode.system,
};

class Palette extends ThemeExtension<Palette> {
  final Color bg;
  final Color surface;
  final Color raised;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color good;
  final Color bad;

  const Palette({
    required this.bg,
    required this.surface,
    required this.raised,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.good,
    required this.bad,
  });

  static const dark = Palette(
    bg: Color(0xFF0E1013),
    surface: Color(0xFF161A1F),
    raised: Color(0xFF1D2229),
    border: Color(0xFF2A3038),
    text: Color(0xFFE9ECEF),
    muted: Color(0xFF8C95A1),
    accent: Color(0xFFE0A84A),
    onAccent: Color(0xFF1A1206),
    good: Color(0xFF5BC48D),
    bad: Color(0xFFE5675C),
  );

  static const light = Palette(
    bg: Color(0xFFF4F2EE),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF8F6F2),
    border: Color(0xFFE2DDD4),
    text: Color(0xFF1B1D21),
    muted: Color(0xFF6B7280),
    accent: Color(0xFFB37A1C),
    onAccent: Color(0xFFFFFFFF),
    good: Color(0xFF23925A),
    bad: Color(0xFFC6443A),
  );

  /// Dark with true black behind everything (OLED screens).
  static const black = Palette(
    bg: Color(0xFF000000),
    surface: Color(0xFF0B0C0E),
    raised: Color(0xFF131518),
    border: Color(0xFF22262C),
    text: Color(0xFFECEFF2),
    muted: Color(0xFF8C95A1),
    accent: Color(0xFFE0A84A),
    onAccent: Color(0xFF1A1206),
    good: Color(0xFF5BC48D),
    bad: Color(0xFFE5675C),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

  /// The same colours with another accent.
  Palette withAccent(Color a, Color on) => Palette(
    bg: bg,
    surface: surface,
    raised: raised,
    border: border,
    text: text,
    muted: muted,
    accent: a,
    onAccent: on,
    good: good,
    bad: bad,
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// The accent colour [name] (Prefs.accents) for [b].
Color accentColour(String name, Brightness b) {
  final (d, l) = Prefs.accents[name] ?? Prefs.accents['brass']!;
  return Color(b == Brightness.dark ? d : l);
}

ThemeData buildTheme(
  Brightness b, [
  String accent = 'brass',
  bool black = false,
  bool compact = false,
]) {
  final base = b == Brightness.dark
      ? (black ? Palette.black : Palette.dark)
      : Palette.light;
  final a = accentColour(accent, b);
  final p = base.withAccent(
    a,
    b == Brightness.dark ? const Color(0xFF12100C) : const Color(0xFFFFFFFF),
  );
  final scheme = ColorScheme.fromSeed(
    seedColor: p.accent,
    brightness: b,
  ).copyWith(primary: p.accent, onPrimary: p.onAccent, surface: p.surface);
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
    dividerColor: p.border,
    textTheme: Typography.material2021().englishLike.apply(
      bodyColor: p.text,
      displayColor: p.text,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.accent.withAlpha(48),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.text),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (st) => IconThemeData(
          color: st.contains(WidgetState.selected) ? p.accent : p.muted,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.accent.withAlpha(48),
      selectedIconTheme: IconThemeData(color: p.accent),
      unselectedIconTheme: IconThemeData(color: p.muted),
      selectedLabelTextStyle: TextStyle(
        fontWeight: FontWeight.w800,
        color: p.text,
        fontSize: 12.5,
      ),
      unselectedLabelTextStyle: TextStyle(color: p.muted, fontSize: 12.5),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.surface),
  );
}

// Colours and theme, those of BoardCraft: a table with boards on it. The
// ground is the cloth of that table (petrol with brass, or the cloth that
// goes with another chosen colour), the text is ivory, and the boards bring
// their own materials. Unbounded for titles, Onest for text.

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

  /// The cloth: hue and strength for each accent colour.
  static const Map<String, (double, double)> _cloth = {
    'brass': (190, 1),
    'emerald': (172, 0.95),
    'ocean': (212, 1.05),
    'violet': (258, 0.8),
    'coral': (350, 0.85),
    'slate': (215, 0.32),
    'rose': (325, 0.75),
    'teal': (190, 1.05),
    'amber': (27, 0.85),
  };

  /// BoardCraft's own two.
  static const _dark = Palette(
    bg: Color(0xFF0C1E22),
    surface: Color(0xFF13292E),
    raised: Color(0xFF1B363C),
    border: Color(0xFF2B4A51),
    text: Color(0xFFF5EFE0),
    muted: Color(0xFF9DB3B5),
    accent: Color(0xFFF2B950),
    onAccent: Color(0xFF1C1405),
    good: Color(0xFF6CC28A),
    bad: Color(0xFFFF8A78),
  );
  static const _light = Palette(
    bg: Color(0xFFE3ECEB),
    surface: Color(0xFFF9FCFB),
    raised: Color(0xFFEAF1F0),
    border: Color(0xFFC3D3D2),
    text: Color(0xFF10262A),
    muted: Color(0xFF4C6467),
    accent: Color(0xFF9A5608),
    onAccent: Color(0xFFFFFFFF),
    good: Color(0xFF237A45),
    bad: Color(0xFFB93A2E),
  );

  /// The colours for a brightness, an accent and (dark only) true black.
  static Palette make(Brightness b, String accent, {bool black = false}) {
    final (h, k) = _cloth[accent] ?? _cloth['brass']!;
    Color c(double sat, double light) =>
        HSLColor.fromAHSL(1, h, (sat * k).clamp(0, 1), light).toColor();
    final a = accentColour(accent, b);
    if (accent == 'brass' && !black) {
      return b == Brightness.light ? _light : _dark;
    }
    if (b == Brightness.light) {
      return Palette(
        bg: c(.20, .905),
        surface: c(.30, .975),
        raised: c(.20, .935),
        border: c(.16, .80),
        text: c(.45, .11),
        muted: c(.14, .36),
        accent: a,
        onAccent: const Color(0xFFFFFFFF),
        good: const Color(0xFF1B7F4B),
        bad: const Color(0xFFB93A2E),
      );
    }
    return Palette(
      bg: black ? const Color(0xFF000000) : c(.40, .085),
      surface: black ? c(.30, .062) : c(.33, .128),
      raised: black ? c(.26, .10) : c(.28, .175),
      border: black ? c(.20, .16) : c(.22, .24),
      text: const Color(0xFFF4EEDF),
      muted: c(.12, .67),
      accent: a,
      onAccent: const Color(0xFF17130A),
      good: const Color(0xFF7BD88F),
      bad: const Color(0xFFFF8A78),
    );
  }

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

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
  final p = Palette.make(b, accent, black: black);
  final scheme = ColorScheme.fromSeed(seedColor: p.accent, brightness: b)
      .copyWith(
        primary: p.accent,
        onPrimary: p.onAccent,
        surface: p.surface,
        onSurface: p.text,
        onSurfaceVariant: p.muted,
        surfaceContainerHighest: p.raised,
        surfaceContainerHigh: p.surface,
        surfaceContainer: p.surface,
        surfaceContainerLow: p.surface,
        secondaryContainer: p.accent.withAlpha(52),
        onSecondaryContainer: p.text,
        outline: p.border,
        outlineVariant: p.border,
        error: p.bad,
      );
  const round = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  const label = TextStyle(
    fontFamily: textFamily,
    fontFamilyFallback: scriptFamilies,
    fontWeight: FontWeight.w600,
    fontSize: 14.5,
  );
  const pad = EdgeInsets.symmetric(horizontal: 18, vertical: 12);
  OutlineInputBorder field(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    fontFamily: textFamily,
    fontFamilyFallback: scriptFamilies,
    visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
    dividerColor: p.border,
    splashFactory: InkRipple.splashFactory,
    textTheme: Typography.material2021().englishLike.apply(
      fontFamily: textFamily,
      fontFamilyFallback: scriptFamilies,
      bodyColor: p.text,
      displayColor: p.text,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      foregroundColor: p.text,
      titleTextStyle: titleStyle(16, p.text),
      titleSpacing: 4,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: round,
        padding: pad,
        textStyle: label,
        minimumSize: const Size(0, 44),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: round,
        padding: pad,
        textStyle: label,
        foregroundColor: p.text,
        side: BorderSide(color: p.border),
        minimumSize: const Size(0, 44),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(shape: round, textStyle: label),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(round),
        side: WidgetStatePropertyAll(BorderSide(color: p.border)),
        textStyle: const WidgetStatePropertyAll(label),
        foregroundColor: WidgetStateProperty.resolveWith(
          (st) => st.contains(WidgetState.selected) ? p.onAccent : p.text,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (st) =>
              st.contains(WidgetState.selected) ? p.accent : Colors.transparent,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      hintStyle: TextStyle(color: p.muted),
      labelStyle: TextStyle(color: p.muted),
      border: field(p.border),
      enabledBorder: field(p.border),
      focusedBorder: field(p.accent, 1.6),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.accent.withAlpha(60),
      side: BorderSide(color: p.border),
      shape: round,
      labelStyle: TextStyle(
        fontFamily: textFamily,
        fontFamilyFallback: scriptFamilies,
        fontWeight: FontWeight.w600,
        fontSize: 13.5,
        color: p.text,
      ),
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: TextStyle(
        fontFamily: textFamily,
        fontFamilyFallback: scriptFamilies,
        fontWeight: FontWeight.w600,
        fontSize: 15,
        color: p.text,
      ),
      subtitleTextStyle: TextStyle(
        fontFamily: textFamily,
        fontFamilyFallback: scriptFamilies,
        fontSize: 13,
        height: 1.4,
        color: p.muted,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (st) => st.contains(WidgetState.selected) ? p.onAccent : p.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (st) => st.contains(WidgetState.selected) ? p.accent : p.raised,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (st) => st.contains(WidgetState.selected) ? p.accent : p.border,
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: p.accent,
      inactiveTrackColor: p.raised,
      thumbColor: p.accent,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: p.text,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: TextStyle(
        fontFamily: textFamily,
        fontFamilyFallback: scriptFamilies,
        color: p.bg,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.text,
      contentTextStyle: TextStyle(
        fontFamily: textFamily,
        fontFamilyFallback: scriptFamilies,
        color: p.bg,
        fontWeight: FontWeight.w600,
      ),
      shape: round,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 720),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: titleStyle(17, p.text),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: p.raised,
      surfaceTintColor: Colors.transparent,
      shape: round,
    ),
  );
}

/// The two typefaces of the app (assets/fonts).
const String titleFamily = 'Unbounded', textFamily = 'Onest';

/// The faces of the scripts those two do not have: Arabic (also Persian and
/// Urdu) and Devanagari.
const List<String> scriptFamilies = ['Vazirmatn', 'NotoSansDevanagari'];

/// Scripts whose letters join must not be spaced.
bool get _joined =>
    const {'ar', 'fa', 'ur', 'hi'}.contains(Prefs.instance.languageCode);

/// A title in the display face.
TextStyle titleStyle(double size, Color colour) => TextStyle(
  fontFamily: titleFamily,
  fontFamilyFallback: scriptFamilies,
  fontWeight: FontWeight.w600,
  fontSize: size,
  height: 1.25,
  letterSpacing: _joined ? 0 : -0.02 * size,
  color: colour,
);

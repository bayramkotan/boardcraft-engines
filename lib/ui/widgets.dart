// Small pieces every screen uses: tags, page headers, section titles,
// copyable code, the pulsing server light and the engine monogram.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../catalog.dart';
import 'palette.dart';
import 'strings.dart';

const double pageMaxWidth = 880;

/// Centres [child] at a readable width on wide screens.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: pageMaxWidth),
      child: child,
    ),
  );
}

/// The big title of a page with a line under it.
class PageTitle extends StatelessWidget {
  const PageTitle(
    this.title, {
    super.key,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 12, 14),
  });

  final EdgeInsetsGeometry padding;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: p.text,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(color: p.muted, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, required this.colour, this.icon});

  final String text;
  final Color colour;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colour.withAlpha(28),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colour.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: colour),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: colour,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small upper-case title over a group.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.icon, this.top = 22});

  final String title;
  final IconData? icon;
  final double top;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: p.accent),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11.5,
                letterSpacing: 0.9,
                fontWeight: FontWeight.w800,
                color: p.muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded block on the surface colour.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.highlight,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? highlight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: highlight?.withAlpha(90) ?? p.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

void copyText(BuildContext context, String text) {
  Clipboard.setData(ClipboardData(text: text));
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Text(
        '${S.instance.copied}: $text',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}

const TextStyle monoStyle = TextStyle(
  fontFamily: 'monospace',
  fontFamilyFallback: ['Consolas', 'Menlo', 'Courier'],
  fontSize: 12.5,
  height: 1.5,
);

/// A copyable block of monospaced text.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SelectableText(
              text,
              style: monoStyle.copyWith(color: p.text),
            ),
          ),
          IconButton(
            tooltip: S.instance.copy,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.copy_rounded, size: 17, color: p.muted),
            onPressed: () => copyText(context, text),
          ),
        ],
      ),
    );
  }
}

/// Numbered steps.
class StepList extends StatelessWidget {
  const StepList(this.steps, {super.key});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: p.onAccent,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    steps[i],
                    style: TextStyle(color: p.text, height: 1.45),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A coloured square with the engine's initials (its game's colour).
class EngineMonogram extends StatelessWidget {
  const EngineMonogram(this.entry, {super.key, this.size = 46});

  final EngineEntry entry;
  final double size;

  static Color gameColour(String game) => switch (game) {
    'chess' => const Color(0xFFD9A441),
    'chessvariants' => const Color(0xFF5E7FA3),
    'shogi' => const Color(0xFFD0654F),
    'xiangqi' => const Color(0xFFC4473D),
    'janggi' => const Color(0xFF2F6DB5),
    'go' => const Color(0xFF7C8A99),
    'shatranj' => const Color(0xFF3FA37C),
    'mangala' => const Color(0xFF9A6B3F),
    'morris' => const Color(0xFF8C6A3F),
    'hnefatafl' => const Color(0xFF6E7F45),
    'alquerque' || 'fanorona' => const Color(0xFFB2703A),
    'foxgeese' => const Color(0xFFD9692B),
    'konane' => const Color(0xFF4A6FA5),
    'gomoku' => const Color(0xFF7A5A26),
    _ => const Color(0xFF6E86D6),
  };

  @override
  Widget build(BuildContext context) {
    final words = entry.name
        .replaceAll(RegExp(r'[0-9.]+'), '')
        .split(RegExp(r'[\s\-]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final letters = words.isEmpty
        ? '?'
        : words.length == 1
        ? words.first.substring(0, words.first.length.clamp(1, 2))
        : '${words[0][0]}${words[1][0]}';
    final c = gameColour(entry.games.keys.firstOrNull ?? '');
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c, Color.lerp(c, const Color(0xFF000000), 0.35)!],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(
        letters.toUpperCase(),
        style: TextStyle(
          color: const Color(0xFFFFFFFF),
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.colour, required this.active});

  final Color colour;
  final bool active;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.repeat();
  }

  @override
  void didUpdateWidget(Pulse old) {
    super.didUpdateWidget(old);
    if (widget.active && !_c.isAnimating) _c.repeat();
    if (!widget.active) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (widget.active)
              Container(
                width: 10 + 12 * _c.value,
                height: 10 + 12 * _c.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.colour.withAlpha(
                    (110 * (1 - _c.value)).round(),
                  ),
                ),
              ),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.colour,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

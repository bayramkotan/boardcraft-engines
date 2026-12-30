// Small pieces every screen uses: tags, page headers, section titles,
// copyable code, the pulsing server light and the engine monogram.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../catalog.dart';
import 'boards.dart';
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
    this.padding = const EdgeInsetsDirectional.fromSTEB(20, 22, 12, 14),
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
                Text(title, style: titleStyle(22, p.text)),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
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

/// A short fact in a quiet box.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, required this.colour, this.icon});

  final String text;
  final Color colour;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: colour),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: colour,
            ),
          ),
        ],
      ),
    );
  }
}

/// The title over a group.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.top = 28, this.gold = false});

  final String title;
  final double top;

  /// A quiet line in the accent colour (the settings).
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Text(
        title,
        style: gold
            ? TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: p.accent,
              )
            : titleStyle(14, p.text),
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
        side: highlight == null
            ? BorderSide.none
            : BorderSide(color: highlight!.withAlpha(150), width: 1.5),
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
  fontFamilyFallback: ['Consolas', 'Menlo', 'Courier', ...scriptFamilies],
  fontSize: 12.5,
  height: 1.5,
);

/// Boards, moves, commands and English texts read from left to right in
/// every language.
class Ltr extends StatelessWidget {
  const Ltr({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Directionality(textDirection: TextDirection.ltr, child: child);
}

/// A text that may be English on a page written from right to left: its own
/// direction, the side of the page.
class MixedText extends StatelessWidget {
  const MixedText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  static final _arabic = RegExp('[\u0600-\u06FF]');

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    maxLines: maxLines,
    overflow: overflow,
    textDirection: _arabic.hasMatch(text)
        ? TextDirection.rtl
        : TextDirection.ltr,
    textAlign: S.instance.rtl ? TextAlign.right : null,
  );
}

/// A copyable block of monospaced text.
class CodeBlock extends StatelessWidget {
  const CodeBlock(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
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
              textDirection: TextDirection.ltr,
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
                    color: p.raised,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: p.accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: MixedText(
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

/// The engine's initials on a piece of the game it plays.
class EngineMonogram extends StatelessWidget {
  const EngineMonogram(this.entry, {super.key, this.size = 46});

  final EngineEntry entry;
  final double size;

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
    return PieceMark(
      game: entry.games.keys.firstOrNull ?? 'chess',
      letters: letters.toUpperCase(),
      size: size,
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

/// Opens a page of the app over the current one.
Future<void> openPage(BuildContext context, WidgetBuilder page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: page));

/// A row that opens something: an icon, a title and one line under it.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String? sub;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 12, 13),
          child: Row(
            children: [
              Icon(icon, color: p.accent, size: 23),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: p.text,
                      ),
                    ),
                    if (sub != null)
                      Text(
                        sub!,
                        style: TextStyle(
                          fontSize: 13,
                          color: p.muted,
                          height: 1.35,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

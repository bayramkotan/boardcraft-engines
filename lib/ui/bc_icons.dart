// The pictures of the main menu, drawn in two tones as in BoardCraft.

import 'dart:math' as math;

import 'package:flutter/material.dart';

enum BcGlyph { engines, databases, console, learn, settings }

class BcIcon extends StatelessWidget {
  final BcGlyph glyph;
  final double size;
  final Color? color;

  /// The second shape's colour; by default the first one's, faint.
  final Color? second;

  const BcIcon(
    this.glyph, {
    super.key,
    this.size = 24,
    this.color,
    this.second,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Colors.white;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: BcIconPainter(glyph, c, second ?? c.withAlpha(105)),
        ),
      ),
    );
  }
}

class BcIconPainter extends CustomPainter {
  final BcGlyph glyph;
  final Color color, second;

  const BcIconPainter(this.glyph, this.color, this.second);

  @override
  bool shouldRepaint(BcIconPainter old) =>
      old.glyph != glyph || old.color != color || old.second != second;

  /// A pawn standing at ([x], [y]) (the middle of its foot), [h] tall.
  static Path pawn(double x, double y, double h) {
    final u = h / 15;
    final head = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(x, y - 11.6 * u), radius: 3.4 * u),
      );
    final body = Path()
      ..moveTo(x - 3.1 * u, y - 8.4 * u)
      ..lineTo(x + 3.1 * u, y - 8.4 * u)
      ..quadraticBezierTo(x + 1.5 * u, y - 4.6 * u, x + 4.4 * u, y - 2.6 * u)
      ..lineTo(x - 4.4 * u, y - 2.6 * u)
      ..quadraticBezierTo(x - 1.5 * u, y - 4.6 * u, x - 3.1 * u, y - 8.4 * u)
      ..close();
    final foot = Path()
      ..addRRect(
        RRect.fromLTRBR(
          x - 5.4 * u,
          y - 2.9 * u,
          x + 5.4 * u,
          y,
          Radius.circular(1.1 * u),
        ),
      );
    return Path.combine(
      PathOperation.union,
      Path.combine(PathOperation.union, head, body),
      foot,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 24);
    final a = Paint()..color = color;
    final b = Paint()..color = second;
    Paint line(double w, [Color? c]) => Paint()
      ..color = c ?? color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    RRect box(double l, double t, double r, double bt, double rad) =>
        RRect.fromLTRBR(l, t, r, bt, Radius.circular(rad));

    switch (glyph) {
      case BcGlyph.engines:
        // A cog that is also a rook seen from above.
        for (var i = 0; i < 8; i++) {
          canvas.save();
          canvas.translate(12, 12);
          canvas.rotate(i * math.pi / 4);
          canvas.drawRRect(box(-2, -10.6, 2, -6, 1), i.isEven ? a : b);
          canvas.restore();
        }
        canvas.drawPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 7))
            ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3)),
          a,
        );
      case BcGlyph.databases:
        // A drawer of index cards, the front one with a pawn on it.
        canvas.drawRRect(box(5.4, 2, 18.6, 9, 1.8), b);
        canvas.drawRRect(box(3.6, 5.2, 20.4, 12, 1.8), b);
        canvas.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addRRect(box(1.6, 8.8, 22.4, 22, 2.4)),
            pawn(12, 20.4, 10.4),
          ),
          a,
        );
      case BcGlyph.console:
        // A talk with the engine: the sign that waits, and the line typed.
        canvas.drawRRect(box(2, 3.4, 22, 20.6, 3), b);
        canvas.drawPath(
          Path()
            ..moveTo(6.2, 8.4)
            ..lineTo(9.8, 12)
            ..lineTo(6.2, 15.6),
          line(2.6),
        );
        canvas.drawLine(
          const Offset(12.6, 15.8),
          const Offset(17.4, 15.8),
          line(2.6),
        );
      case BcGlyph.learn:
        // An open book with a pawn rising from it.
        canvas.drawPath(
          Path()
            ..moveTo(12, 22)
            ..quadraticBezierTo(7, 18.6, 1.6, 19.6)
            ..lineTo(1.6, 10)
            ..quadraticBezierTo(7, 9, 12, 12.4)
            ..quadraticBezierTo(17, 9, 22.4, 10)
            ..lineTo(22.4, 19.6)
            ..quadraticBezierTo(17, 18.6, 12, 22)
            ..close(),
          b,
        );
        canvas.drawPath(pawn(12, 17, 15.4), a);
      case BcGlyph.settings:
        // Three rails with a man on each.
        for (final (y, x) in const [(5.0, 15.6), (12.0, 7.6), (19.0, 13.4)]) {
          canvas.drawLine(Offset(3, y), Offset(21, y), line(2.2, second));
          canvas.drawCircle(Offset(x, y), 3.3, a);
        }
    }
    canvas.restore();
  }
}

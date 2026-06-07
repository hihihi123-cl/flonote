import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/mood_style.dart';

class MoodIconSizes {
  MoodIconSizes._();

  static const card = 32.0;
  static const search = 28.0;
  static const detail = 38.0;
  static const editorButton = 30.0;
  static const editorMenu = 28.0;
  static const picker = 34.0;
  static const pickerSelected = 42.0;
  static const bar = 26.0;
}

class MoodIcon extends StatelessWidget {
  final int mood;
  final double size;
  final bool showBackdrop;
  final bool backdropEmphasis;

  const MoodIcon({
    super.key,
    required this.mood,
    this.size = MoodIconSizes.card,
    this.showBackdrop = false,
    this.backdropEmphasis = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = MoodSpiritTheme.forMood(mood);
    final child = CustomPaint(
      size: Size.square(size),
      painter: _CuteSpiritPainter(mood: mood, theme: theme),
    );

    if (!showBackdrop) {
      return SizedBox(width: size, height: size, child: child);
    }

    final backdropSize = size * (backdropEmphasis ? 1.52 : 1.48);
    return SizedBox(
      width: backdropSize,
      height: backdropSize,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          CustomPaint(
            size: Size.square(backdropSize),
            painter: _FeatheredBackdropPainter(theme: theme, emphasis: backdropEmphasis),
          ),
          child,
        ],
      ),
    );
  }
}

class _FeatheredBackdropPainter extends CustomPainter {
  final MoodSpiritTheme theme;
  final bool emphasis;

  _FeatheredBackdropPainter({required this.theme, this.emphasis = false});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final peak = emphasis ? 0.36 : 0.26;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            theme.bodyMid.withValues(alpha: peak),
            theme.bodyLight.withValues(alpha: peak * 0.48),
            theme.bodyLight.withValues(alpha: peak * 0.16),
            theme.bodyLight.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.32, 0.58, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _FeatheredBackdropPainter oldDelegate) {
    return oldDelegate.theme != theme || oldDelegate.emphasis != emphasis;
  }
}

class _CuteSpiritPainter extends CustomPainter {
  final int mood;
  final MoodSpiritTheme theme;

  _CuteSpiritPainter({required this.mood, required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + size.height * 0.06);
    final r = math.min(size.width, size.height) * 0.36;
    final compact = r < 9;

    _drawShadow(canvas, center, r);
    _drawAccessories(canvas, center, r, behind: true);
    _drawBody(canvas, center, r);
    _drawAccessories(canvas, center, r, behind: false);
    _drawBlush(canvas, center, r);
    _drawFace(canvas, center, r, compact: compact);
    if (mood >= 4) _drawTailOrExtras(canvas, center, r);
    if (mood == 5 && !compact) _drawSparkles(canvas, center, r);
  }

  void _drawShadow(Canvas canvas, Offset center, double r) {
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, r * 0.88), width: r * 1.65, height: r * 0.38),
      Paint()
        ..color = theme.bodyDeep.withValues(alpha: 0.2)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.14),
    );
  }

  void _drawBody(Canvas canvas, Offset center, double r) {
    final rect = Rect.fromCenter(center: center, width: r * 2.05, height: r * 1.82);
    canvas.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.5),
          radius: 1.05,
          colors: [theme.bodyLight, theme.bodyMid, theme.bodyDeep],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(rect),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-r * 0.38, -r * 0.48),
        width: r * 0.62,
        height: r * 0.36,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.68),
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(r * 0.18, r * 0.42),
        width: r * 0.55,
        height: r * 0.28,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  void _drawAccessories(Canvas canvas, Offset center, double r, {required bool behind}) {
    switch (theme.kind) {
      case MoodSpiritKind.tearCat:
        if (behind) _drawCatEars(canvas, center, r, droopy: true);
      case MoodSpiritKind.poutCat:
        if (behind) _drawCatEars(canvas, center, r, droopy: false);
      case MoodSpiritKind.calmBunny:
        if (behind) _drawBunnyEars(canvas, center, r);
      case MoodSpiritKind.happyFox:
        if (behind) _drawFoxEars(canvas, center, r);
      case MoodSpiritKind.starFairy:
        if (behind) {
          _drawFairyWings(canvas, center, r);
        } else {
          _drawFairyHalo(canvas, center, r);
        }
    }
  }

  void _drawTailOrExtras(Canvas canvas, Offset center, double r) {
    switch (theme.kind) {
      case MoodSpiritKind.calmBunny:
        canvas.drawCircle(
          center.translate(r * 0.82, r * 0.55),
          r * 0.18,
          Paint()..color = theme.bodyLight,
        );
      case MoodSpiritKind.happyFox:
        final tail = Path()
          ..moveTo(center.dx + r * 0.85, center.dy + r * 0.35)
          ..quadraticBezierTo(center.dx + r * 1.35, center.dy + r * 0.05, center.dx + r * 1.15, center.dy - r * 0.35)
          ..quadraticBezierTo(center.dx + r * 0.95, center.dy - r * 0.05, center.dx + r * 0.85, center.dy + r * 0.35);
        canvas.drawPath(tail, Paint()..color = theme.earColor);
        canvas.drawCircle(center.translate(r * 1.12, center.dy - r * 0.28), r * 0.11, Paint()..color = Colors.white.withValues(alpha: 0.8));
      default:
        break;
    }
  }

  void _drawCatEars(Canvas canvas, Offset center, double r, {required bool droopy}) {
    final earPaint = Paint()..color = theme.earColor;
    final inner = Paint()..color = theme.blush.withValues(alpha: 0.62);
    for (final side in [-1.0, 1.0]) {
      final base = center + Offset(side * r * 0.68, -r * 0.68);
      final tip = base + Offset(side * r * (droopy ? 0.05 : 0.2), -r * (droopy ? 0.62 : 0.82));
      final path = Path()
        ..moveTo(base.dx - side * r * 0.2, base.dy + r * 0.02)
        ..quadraticBezierTo(base.dx + side * r * 0.05, base.dy - r * 0.35, tip.dx, tip.dy)
        ..lineTo(base.dx + side * r * 0.26, base.dy + r * 0.1)
        ..close();
      canvas.drawPath(path, earPaint);
      canvas.drawCircle(base + Offset(side * r * 0.04, -r * 0.22), r * 0.13, inner);
    }
  }

  void _drawBunnyEars(Canvas canvas, Offset center, double r) {
    final earPaint = Paint()..color = theme.earColor;
    final inner = Paint()..color = theme.blush.withValues(alpha: 0.55);
    for (final side in [-1.0, 1.0]) {
      final rect = Rect.fromCenter(
        center: center + Offset(side * r * 0.46, -r * 1.05),
        width: r * 0.42,
        height: r * 1.08,
      );
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r * 0.22)), earPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: rect.center.translate(0, r * 0.08), width: r * 0.2, height: r * 0.68),
          Radius.circular(r * 0.12),
        ),
        inner,
      );
    }
  }

  void _drawFoxEars(Canvas canvas, Offset center, double r) {
    final earPaint = Paint()..color = theme.earColor;
    final tipPaint = Paint()..color = Colors.white.withValues(alpha: 0.82);
    for (final side in [-1.0, 1.0]) {
      final base = center + Offset(side * r * 0.6, -r * 0.62);
      final tip = base + Offset(side * r * 0.15, -r * 0.88);
      final path = Path()
        ..moveTo(base.dx - side * r * 0.08, base.dy + r * 0.04)
        ..quadraticBezierTo(base.dx + side * r * 0.42, base.dy - r * 0.42, tip.dx, tip.dy)
        ..lineTo(base.dx + side * r * 0.32, base.dy + r * 0.08)
        ..close();
      canvas.drawPath(path, earPaint);
      canvas.drawCircle(tip + Offset(side * r * 0.05, r * 0.1), r * 0.09, tipPaint);
    }
  }

  void _drawFairyWings(Canvas canvas, Offset center, double r) {
    for (final side in [-1.0, 1.0]) {
      final c = center + Offset(side * r * 1.05, r * 0.02);
      final wingRect = Rect.fromCenter(center: c, width: r * 0.82, height: r * 1.15);
      canvas.drawOval(
        wingRect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.95),
              theme.bodyLight.withValues(alpha: 0.75),
            ],
          ).createShader(wingRect),
      );
      canvas.drawOval(
        Rect.fromCenter(center: c.translate(-side * r * 0.1, 0), width: r * 0.5, height: r * 0.75),
        Paint()..color = theme.blush.withValues(alpha: 0.25),
      );
    }
  }

  void _drawFairyHalo(Canvas canvas, Offset center, double r) {
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(0, -r * 0.88), width: r * 0.72, height: r * 0.2),
      Paint()..color = const Color(0xFFFFE566).withValues(alpha: 0.32),
    );
  }

  void _drawBlush(Canvas canvas, Offset center, double r) {
    final blush = Paint()..color = theme.blush.withValues(alpha: 0.52);
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(-r * 0.68, r * 0.12), width: r * 0.38, height: r * 0.22),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center.translate(r * 0.68, r * 0.12), width: r * 0.38, height: r * 0.22),
      blush,
    );
  }

  void _drawFace(Canvas canvas, Offset center, double r, {required bool compact}) {
    final eyeY = center.dy - r * 0.05;
    final eyeDx = r * 0.42;
    final mouthY = center.dy + r * 0.42;

    switch (mood) {
      case 1:
        _drawAnimeEye(canvas, Offset(center.dx - eyeDx, eyeY), r * 0.26, _EyeStyle.tear, compact);
        _drawAnimeEye(canvas, Offset(center.dx + eyeDx, eyeY), r * 0.26, _EyeStyle.tear, compact);
        _drawWobbleMouth(canvas, center.dx, mouthY, r * 0.22);
        if (!compact) {
          _drawTear(canvas, center.translate(-eyeDx - r * 0.12, eyeY + r * 0.35), r * 0.14);
          _drawTear(canvas, center.translate(eyeDx + r * 0.05, eyeY + r * 0.42), r * 0.1);
        }
      case 2:
        _drawAnimeEye(canvas, Offset(center.dx - eyeDx, eyeY), r * 0.24, _EyeStyle.worry, compact);
        _drawAnimeEye(canvas, Offset(center.dx + eyeDx, eyeY), r * 0.24, _EyeStyle.worry, compact);
        _drawPoutMouth(canvas, center.dx, mouthY, r * 0.16);
        if (!compact) _drawSweat(canvas, center.translate(r * 0.92, -r * 0.62), r * 0.12);
      case 3:
        _drawAnimeEye(canvas, Offset(center.dx - eyeDx, eyeY), r * 0.2, _EyeStyle.shine, compact);
        _drawAnimeEye(canvas, Offset(center.dx + eyeDx, eyeY), r * 0.2, _EyeStyle.shine, compact);
        _drawTinyMouth(canvas, center.dx, mouthY, r * 0.1);
      case 4:
        _drawAnimeEye(canvas, Offset(center.dx - eyeDx, eyeY), r * 0.24, _EyeStyle.happy, compact);
        _drawAnimeEye(canvas, Offset(center.dx + eyeDx, eyeY), r * 0.24, _EyeStyle.happy, compact);
        _drawSmileMouth(canvas, center.dx, mouthY, r * 0.26);
      case 5:
        _drawAnimeEye(canvas, Offset(center.dx - eyeDx, eyeY), r * 0.27, _EyeStyle.star, compact);
        _drawAnimeEye(canvas, Offset(center.dx + eyeDx, eyeY), r * 0.27, _EyeStyle.star, compact);
        _drawBigSmile(canvas, center.dx, mouthY, r * 0.3);
      default:
        _drawAnimeEye(canvas, Offset(center.dx - eyeDx, eyeY), r * 0.2, _EyeStyle.shine, compact);
        _drawAnimeEye(canvas, Offset(center.dx + eyeDx, eyeY), r * 0.2, _EyeStyle.shine, compact);
    }
  }

  void _drawAnimeEye(Canvas canvas, Offset c, double radius, _EyeStyle style, bool compact) {
    if (compact) {
      canvas.drawCircle(c, radius * 0.62, Paint()..color = Colors.white);
      canvas.drawCircle(c.translate(0, radius * 0.05), radius * 0.42, Paint()..color = theme.eyeColor);
      return;
    }

    switch (style) {
      case _EyeStyle.tear:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: radius * 1.55, height: radius * 1.95),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(c.translate(0, radius * 0.14), radius * 0.78, Paint()..color = theme.eyeColor);
        canvas.drawCircle(c.translate(-radius * 0.24, -radius * 0.2), radius * 0.24, Paint()..color = Colors.white);
        canvas.drawCircle(c.translate(radius * 0.18, radius * 0.22), radius * 0.1, Paint()..color = Colors.white.withValues(alpha: 0.7));
      case _EyeStyle.worry:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: radius * 1.42, height: radius * 1.62),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(c.translate(0, radius * 0.1), radius * 0.58, Paint()..color = theme.eyeColor);
        canvas.drawCircle(c.translate(-radius * 0.2, -radius * 0.14), radius * 0.2, Paint()..color = Colors.white);
        final brow = Paint()
          ..color = theme.eyeColor.withValues(alpha: 0.75)
          ..strokeWidth = radius * 0.14
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(c.translate(-radius * 0.55, -radius * 0.72), c.translate(radius * 0.18, -radius * 0.48), brow);
      case _EyeStyle.shine:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: radius * 1.35, height: radius * 1.55),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(c.translate(0, radius * 0.08), radius * 0.52, Paint()..color = theme.eyeColor);
        canvas.drawCircle(c.translate(-radius * 0.18, -radius * 0.14), radius * 0.2, Paint()..color = Colors.white);
        canvas.drawCircle(c.translate(radius * 0.15, radius * 0.18), radius * 0.08, Paint()..color = Colors.white.withValues(alpha: 0.65));
      case _EyeStyle.happy:
        final stroke = Paint()
          ..color = theme.eyeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = radius * 0.2
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          Rect.fromCircle(center: c.translate(0, radius * 0.18), radius: radius * 0.82),
          math.pi * 1.02,
          math.pi * 0.78,
          false,
          stroke,
        );
      case _EyeStyle.star:
        canvas.drawOval(
          Rect.fromCenter(center: c, width: radius * 1.52, height: radius * 1.72),
          Paint()..color = Colors.white,
        );
        _drawStar(canvas, c.translate(0, radius * 0.05), radius * 0.58, theme.eyeColor);
        canvas.drawCircle(c.translate(-radius * 0.22, -radius * 0.16), radius * 0.18, Paint()..color = Colors.white);
    }
  }

  void _drawStar(Canvas canvas, Offset c, double size, Color color) {
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * 4 * math.pi / 5;
      final outer = c + Offset(math.cos(angle) * size, math.sin(angle) * size);
      final innerAngle = angle + 2 * math.pi / 10;
      final inner = c + Offset(math.cos(innerAngle) * size * 0.42, math.sin(innerAngle) * size * 0.42);
      if (i == 0) {
        path.moveTo(outer.dx, outer.dy);
      } else {
        path.lineTo(outer.dx, outer.dy);
      }
      path.lineTo(inner.dx, inner.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawWobbleMouth(Canvas canvas, double cx, double cy, double w) {
    final paint = Paint()
      ..color = theme.eyeColor.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.0, w * 0.2)
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(cx - w, cy)
      ..quadraticBezierTo(cx - w * 0.35, cy + w * 0.65, cx, cy)
      ..quadraticBezierTo(cx + w * 0.35, cy + w * 0.65, cx + w, cy);
    canvas.drawPath(path, paint);
  }

  void _drawPoutMouth(Canvas canvas, double cx, double cy, double r) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.05), width: r * 1.55, height: r),
      Paint()..color = theme.eyeColor.withValues(alpha: 0.68),
    );
    canvas.drawLine(
      Offset(cx - r * 0.6, cy - r * 0.02),
      Offset(cx + r * 0.6, cy - r * 0.02),
      Paint()
        ..color = theme.bodyLight
        ..strokeWidth = r * 0.14,
    );
  }

  void _drawTinyMouth(Canvas canvas, double cx, double cy, double r) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: r * 1.1, height: r * 1.25),
      Paint()..color = theme.eyeColor.withValues(alpha: 0.58),
    );
  }

  void _drawSmileMouth(Canvas canvas, double cx, double cy, double r) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy - r * 0.12), radius: r),
      math.pi * 0.12,
      math.pi * 0.76,
      false,
      Paint()
        ..color = theme.eyeColor.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.0, r * 0.15)
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawBigSmile(Canvas canvas, double cx, double cy, double r) {
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy - r * 0.22), radius: r),
      math.pi * 0.06,
      math.pi * 0.88,
      false,
      Paint()
        ..color = theme.eyeColor.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.1, r * 0.13)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.06), width: r * 0.4, height: r * 0.24),
      Paint()..color = theme.blush.withValues(alpha: 0.4),
    );
  }

  void _drawTear(Canvas canvas, Offset c, double r) {
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 0.75, height: r * 1.2),
      Paint()..color = const Color(0xFF7EC8E8).withValues(alpha: 0.88),
    );
    canvas.drawCircle(c.translate(-r * 0.12, -r * 0.35), r * 0.14, Paint()..color = Colors.white.withValues(alpha: 0.6));
  }

  void _drawSweat(Canvas canvas, Offset c, double r) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + r * 0.85, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - r * 0.55, c.dy, c.dx, c.dy - r);
    canvas.drawPath(path, Paint()..color = const Color(0xFF7EC8E8).withValues(alpha: 0.8));
  }

  void _drawSparkles(Canvas canvas, Offset center, double r) {
    _drawStar(canvas, center.translate(-r * 1.15, -r * 0.42), r * 0.14, const Color(0xFFFFE566));
    _drawStar(canvas, center.translate(r * 1.08, -r * 0.62), r * 0.11, const Color(0xFFFFB8E8));
    canvas.drawCircle(center.translate(r * 1.02, r * 0.18), r * 0.06, Paint()..color = const Color(0xFFFFE566));
  }

  @override
  bool shouldRepaint(covariant _CuteSpiritPainter oldDelegate) {
    return oldDelegate.mood != mood || oldDelegate.theme != theme;
  }
}

enum _EyeStyle { tear, worry, shine, happy, star }

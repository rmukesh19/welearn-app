import 'package:flutter/material.dart';
import '../theme/welearn_theme.dart';

/// The WeLearn geometric emblem (sun circle + coral/lilac semicircle base).
class WeLearnLogoMark extends StatelessWidget {
  final double size;
  final bool monochromeDark;
  final bool monochromeLight;

  const WeLearnLogoMark({
    super.key,
    this.size = 44,
    this.monochromeDark = false,
    this.monochromeLight = false,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(size, size),
        painter: _LogoMarkPainter(
          monochromeDark: monochromeDark,
          monochromeLight: monochromeLight,
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  final bool monochromeDark;
  final bool monochromeLight;
  _LogoMarkPainter({required this.monochromeDark, required this.monochromeLight});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topColor = monochromeDark
        ? WeLearnColors.night
        : monochromeLight
            ? Colors.white
            : WeLearnColors.sun;
    final leftColor = monochromeDark
        ? WeLearnColors.night
        : monochromeLight
            ? Colors.white
            : WeLearnColors.coral;
    final rightColor = monochromeDark
        ? WeLearnColors.night
        : monochromeLight
            ? Colors.white
            : WeLearnColors.lilac;

    // Top circle
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.25),
      w * 0.16,
      Paint()..color = topColor,
    );

    // Bottom semicircle split into two quarter arcs
    final rect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.48),
      width: w * 0.78,
      height: h * 0.78,
    );
    canvas.drawArc(rect, 3.14159 / 2, 3.14159 / 2, true, Paint()..color = leftColor);
    canvas.drawArc(rect, 0, 3.14159 / 2, true, Paint()..color = rightColor);
  }

  @override
  bool shouldRepaint(covariant _LogoMarkPainter old) =>
      old.monochromeDark != monochromeDark || old.monochromeLight != monochromeLight;
}

/// Custom Bauhaus geometric artwork used on course cards, lesson previews & certificates.
class WeLearnCourseArt extends StatelessWidget {
  final String style;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const WeLearnCourseArt({
    super.key,
    required this.style,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget art = RepaintBoundary(
      child: CustomPaint(
        size: Size(width ?? double.infinity, height ?? 140),
        painter: _CourseArtPainter(style),
      ),
    );
    if (borderRadius != null) {
      art = ClipRRect(borderRadius: borderRadius!, child: art);
    }
    return art;
  }
}

class _CourseArtPainter extends CustomPainter {
  final String style;
  _CourseArtPainter(this.style);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..style = PaintingStyle.fill;

    switch (style) {
      case 'python':
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h), p..color = WeLearnColors.sun);
        final cols = 4;
        final rows = 2;
        final cw = w / cols;
        final ch = h / rows;
        // Top row
        canvas.drawRect(Rect.fromLTWH(0, 0, cw, ch), p..color = WeLearnColors.cobalt);
        canvas.drawArc(Rect.fromLTWH(0, 0, cw * 2, ch * 2), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.night);
        canvas.drawCircle(Offset(cw * 1.5, ch * 0.5), ch * 0.5, p..color = WeLearnColors.lilac);
        canvas.drawRect(Rect.fromLTWH(cw * 2, 0, cw, ch), p..color = WeLearnColors.night);
        canvas.drawArc(Rect.fromLTWH(cw * 2, 0, cw, ch * 2), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.sun);
        canvas.drawRect(Rect.fromLTWH(cw * 3, 0, cw, ch), p..color = WeLearnColors.cobalt);
        // Bottom row
        canvas.drawRect(Rect.fromLTWH(0, ch, cw, ch), p..color = WeLearnColors.lilac);
        canvas.drawCircle(Offset(cw * 0.5, ch * 1.5), ch * 0.5, p..color = WeLearnColors.sun);
        canvas.drawRect(Rect.fromLTWH(cw, ch, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawArc(Rect.fromLTWH(cw, ch, cw, ch * 2), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.night);
        canvas.drawRect(Rect.fromLTWH(cw * 2, ch, cw, ch), p..color = WeLearnColors.night);
        canvas.drawRect(Rect.fromLTWH(cw * 3, ch, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawCircle(Offset(cw * 3.5, ch * 1.5), ch * 0.45, p..color = WeLearnColors.cobalt);
        break;
      case 'ml':
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h), p..color = WeLearnColors.night);
        canvas.drawCircle(Offset(w * 0.16, h * 0.25), h * 0.28, p..color = WeLearnColors.mint);
        canvas.drawCircle(Offset(w * 0.48, h * 0.52), h * 0.45, p..color = WeLearnColors.lilac);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(w * 0.48, h * 0.52), width: h * 0.9, height: h * 0.9),
          0,
          3.14159,
          true,
          p..color = WeLearnColors.mint,
        );
        canvas.drawCircle(Offset(w * 0.85, h * 0.24), h * 0.25, p..color = WeLearnColors.coral);
        canvas.drawCircle(Offset(w * 0.85, h * 0.78), h * 0.24, p..color = WeLearnColors.cobalt);
        break;
      case 'sql':
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h), p..color = WeLearnColors.cobalt);
        canvas.drawRect(Rect.fromLTWH(0, 0, w * 0.5, h * 0.5), p..color = WeLearnColors.night);
        canvas.drawArc(Rect.fromLTWH(0, 0, w * 0.5, h), 0, 3.14159, true, p..color = WeLearnColors.mint);
        canvas.drawCircle(Offset(w * 0.75, h * 0.25), h * 0.25, p..color = WeLearnColors.lilac);
        canvas.drawRect(Rect.fromLTWH(w * 0.5, h * 0.5, w * 0.5, h * 0.5), p..color = WeLearnColors.night);
        break;
      case 'speak':
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h), p..color = WeLearnColors.night);
        final cw = w / 4;
        final ch = h / 2;
        canvas.drawRect(Rect.fromLTWH(0, 0, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawCircle(Offset(cw * 0.5, ch * 0.5), ch * 0.48, p..color = WeLearnColors.coral);
        canvas.drawRect(Rect.fromLTWH(cw, 0, cw, ch), p..color = WeLearnColors.coral);
        canvas.drawArc(Rect.fromLTWH(cw, 0, cw * 2, ch * 2), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.night);
        canvas.drawRect(Rect.fromLTWH(cw * 2, 0, cw, ch), p..color = WeLearnColors.cobalt);
        canvas.drawRect(Rect.fromLTWH(cw * 3, 0, cw, ch), p..color = WeLearnColors.coral);
        canvas.drawRect(Rect.fromLTWH(0, ch, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawRect(Rect.fromLTWH(cw, ch, cw, ch), p..color = WeLearnColors.lilac);
        canvas.drawArc(Rect.fromLTWH(cw, ch, cw * 2, ch * 2), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.night);
        canvas.drawRect(Rect.fromLTWH(cw * 2, ch, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawRect(Rect.fromLTWH(cw * 3, ch, cw, ch), p..color = WeLearnColors.coral);
        canvas.drawArc(Rect.fromLTWH(cw * 2, ch, cw * 2, ch * 2), 3.14159 / 2, 3.14159 / 2, true, p..color = WeLearnColors.mint);
        break;
      case 'research':
      default:
        canvas.drawRect(Rect.fromLTWH(0, 0, w, h), p..color = WeLearnColors.lilac);
        final cw = w / 4;
        final ch = h / 2;
        canvas.drawArc(Rect.fromLTWH(0, 0, cw * 2, ch * 2), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.cobalt);
        canvas.drawRect(Rect.fromLTWH(cw, 0, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawArc(Rect.fromLTWH(cw * 2, 0, cw, ch), 0, 3.14159, true, p..color = WeLearnColors.coral);
        canvas.drawRect(Rect.fromLTWH(cw * 3, 0, cw, ch), p..color = WeLearnColors.cobalt);
        canvas.drawCircle(Offset(cw * 3.5, ch * 0.5), ch * 0.42, p..color = WeLearnColors.sun);
        canvas.drawRect(Rect.fromLTWH(0, ch, cw, ch), p..color = WeLearnColors.sun);
        canvas.drawCircle(Offset(cw * 0.5, ch * 1.5), ch * 0.42, p..color = WeLearnColors.lilac);
        canvas.drawRect(Rect.fromLTWH(cw, ch, cw, ch), p..color = WeLearnColors.cobalt);
        canvas.drawRect(Rect.fromLTWH(cw * 2, ch, cw, ch), p..color = WeLearnColors.lilac);
        canvas.drawArc(Rect.fromLTWH(cw * 2, ch, cw, ch), 3.14159, 3.14159 / 2, true, p..color = WeLearnColors.sun);
        canvas.drawRect(Rect.fromLTWH(cw * 3, ch, cw, ch), p..color = WeLearnColors.coral);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CourseArtPainter old) => old.style != style;
}

/// Custom geometric artwork for the 3 Onboarding screens.
class OnboardingArt extends StatelessWidget {
  final int index;
  const OnboardingArt({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: const Size(240, 260),
        painter: _OnboardingArtPainter(index),
      ),
    );
  }
}

class _OnboardingArtPainter extends CustomPainter {
  final int index;
  _OnboardingArtPainter(this.index);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final p = Paint()..style = PaintingStyle.fill;

    if (index == 0) {
      // Diagonal ribbon path on Cobalt background
      canvas.drawCircle(Offset(w * 0.16, h * 0.16), w * 0.13, p..color = WeLearnColors.sun);
      canvas.drawArc(Rect.fromLTWH(0, h * 0.25, w * 0.44, w * 0.44), 3.14159, -3.14159 / 2, true, p..color = WeLearnColors.sun);
      canvas.drawCircle(Offset(w * 0.46, h * 0.46), w * 0.17, p..color = WeLearnColors.coral);
      canvas.drawArc(Rect.fromLTWH(w * 0.4, h * 0.48, w * 0.42, w * 0.42), 3.14159 * 1.5, 3.14159, true, p..color = WeLearnColors.lilac);
      canvas.drawCircle(Offset(w * 0.84, h * 0.78), w * 0.13, p..color = WeLearnColors.mint);
    } else if (index == 1) {
      // Wi-Fi / offline geometric figure on Sun background
      final cx = w * 0.5;
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * 0.36), width: w * 0.88, height: w * 0.88),
        3.14159,
        3.14159,
        true,
        p..color = WeLearnColors.cobalt,
      );
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, h * 0.46), width: w * 0.38, height: h * 0.22), p..color = WeLearnColors.night);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * 0.62), width: w * 0.46, height: w * 0.46),
        3.14159,
        3.14159,
        true,
        p..color = WeLearnColors.night,
      );
      canvas.drawCircle(Offset(cx + w * 0.12, h * 0.78), w * 0.13, p..color = WeLearnColors.coral);
    } else {
      // Certificate character / badge on Lilac background
      final cx = w * 0.5;
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.34), width: w * 0.88, height: h * 0.48),
        const Radius.circular(42),
      );
      canvas.drawRRect(r, p..color = WeLearnColors.night);
      canvas.drawCircle(Offset(cx - w * 0.13, h * 0.34), w * 0.13, p..color = WeLearnColors.sun);
      canvas.drawCircle(Offset(cx + w * 0.13, h * 0.34), w * 0.13, p..color = WeLearnColors.sun);
      canvas.drawRect(Rect.fromCenter(center: Offset(cx, h * 0.54), width: w * 0.44, height: h * 0.18), p..color = WeLearnColors.coral);
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, h * 0.88), width: w * 0.46, height: w * 0.46),
        3.14159,
        3.14159,
        true,
        p..color = WeLearnColors.coral,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingArtPainter old) => old.index != index;
}

/// Soft geometric badge icon background used on biometric & check-email screens.
class TeardropBadge extends StatelessWidget {
  final Color color;
  final Widget child;
  final double size;

  const TeardropBadge({
    super.key,
    required this.color,
    required this.child,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * 0.5),
          topRight: Radius.circular(size * 0.5),
          bottomRight: Radius.circular(size * 0.5),
          bottomLeft: Radius.circular(size * 0.14),
        ),
      ),
      child: Center(child: child),
    );
  }
}

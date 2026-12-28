import 'package:flutter/material.dart';

/// Official 4-color Google "G" logo drawn with exact vector geometry.
class GoogleGLogo extends StatelessWidget {
  final double size;
  const GoogleGLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(size, size),
        painter: _GoogleGPainter(),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.21;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, s - stroke, s - stroke);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    const deg = 3.1415926535 / 180.0;

    // Red top-left arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -145 * deg, 102 * deg, false, paint);

    // Yellow left arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 145 * deg, 70 * deg, false, paint);

    // Green bottom arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 40 * deg, 105 * deg, false, paint);

    // Blue right arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -2 * deg, 44 * deg, false, paint);

    // Blue horizontal crossbar of the "G"
    final barPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(s * 0.50, s * 0.405, s * 0.495, stroke * 0.92),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Crisp Apple silhouette icon matching current text color (dark in light mode, white in dark mode).
class AppleLogo extends StatelessWidget {
  final double size;
  final Color? color;
  const AppleLogo({super.key, this.size = 20, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.onSurface;
    return Icon(Icons.apple, size: size + 2, color: c);
  }
}

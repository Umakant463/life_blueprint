import 'package:flutter/material.dart';

class SteadyLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()..color = const Color(0xFF2D5A3D);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        Radius.circular(w * 0.22),
      ),
      bgPaint,
    );

    final dots = <List<double>>[
      [0.22, 0.78, 0.06, 0.35],
      [0.40, 0.58, 0.08, 0.55],
      [0.60, 0.38, 0.10, 0.75],
      [0.80, 0.18, 0.13, 1.0],
    ];

    for (final d in dots) {
      final paint = Paint()
        ..color = const Color(0xFF4CAF82).withValues(alpha: d[3]);
      canvas.drawCircle(
        Offset(w * d[0], h * d[1]),
        w * d[2],
        paint,
      );
    }

    final pathPaint = Paint()
      ..color = const Color(0xFF4CAF82).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(w * 0.22, h * 0.78);
    path.cubicTo(
      w * 0.30,
      h * 0.58,
      w * 0.32,
      h * 0.58,
      w * 0.40,
      h * 0.58,
    );
    path.cubicTo(
      w * 0.50,
      h * 0.58,
      w * 0.50,
      h * 0.38,
      w * 0.60,
      h * 0.38,
    );
    path.cubicTo(
      w * 0.70,
      h * 0.38,
      w * 0.72,
      h * 0.18,
      w * 0.80,
      h * 0.18,
    );

    canvas.drawPath(path, pathPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

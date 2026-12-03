import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Flat rolling hills (with optional sun and clouds) — the picture-book backdrop.
class LandscapePainter extends CustomPainter {
  LandscapePainter({
    this.sky = AppColors.sky,
    this.far = const Color(0xFF8FD9A4),
    this.near = AppColors.grass,
    this.showSun = true,
    this.showClouds = true,
    this.hillHeight = 0.32,
    this.mirrored = false,
  });

  final Color sky;
  final Color far;
  final Color near;
  final bool showSun;
  final bool showClouds;
  final double hillHeight;

  /// Flips the scene left-to-right, so in right-to-left layouts the sun sits behind the stat pills
  /// (at the end of the row) and not behind the title.
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    if (mirrored) {
      canvas.save();
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = sky);
    if (showSun) {
      // A soft white glow behind the sun (a translucent yellow ring over blue would read as teal).
      final c = Offset(w * 0.84, h * 0.2);
      canvas.drawCircle(c, h * 0.16, Paint()..color = Colors.white.withValues(alpha: 0.28));
      canvas.drawCircle(c, h * 0.11, Paint()..color = AppColors.sun);
    }
    if (showClouds) {
      _cloud(canvas, Offset(w * 0.16, h * 0.18), h * 0.07);
      _cloud(canvas, Offset(w * 0.6, h * 0.1), h * 0.05);
    }
    final top = h * (1 - hillHeight);
    final farPath = Path()
      ..moveTo(0, top + h * 0.06)
      ..quadraticBezierTo(w * 0.22, top - h * 0.1, w * 0.45, top + h * 0.05)
      ..quadraticBezierTo(w * 0.7, top + h * 0.17, w, top - h * 0.04)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farPath, Paint()..color = far);
    final nearPath = Path()
      ..moveTo(0, top + h * 0.2)
      ..quadraticBezierTo(w * 0.3, top + h * 0.06, w * 0.62, top + h * 0.2)
      ..quadraticBezierTo(w * 0.85, top + h * 0.3, w, top + h * 0.16)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(nearPath, Paint()..color = near);
    if (mirrored) canvas.restore();
  }

  void _cloud(Canvas canvas, Offset c, double r) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(c, r, p);
    canvas.drawCircle(c + Offset(r * 1.1, r * 0.2), r * 0.8, p);
    canvas.drawCircle(c + Offset(-r * 1.0, r * 0.25), r * 0.7, p);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(c.dx - r * 1.6, c.dy, c.dx + r * 1.8, c.dy + r * 0.9), Radius.circular(r)), p);
  }

  @override
  bool shouldRepaint(LandscapePainter old) =>
      old.sky != sky ||
      old.far != far ||
      old.near != near ||
      old.showSun != showSun ||
      old.showClouds != showClouds ||
      old.hillHeight != hillHeight ||
      old.mirrored != mirrored;
}

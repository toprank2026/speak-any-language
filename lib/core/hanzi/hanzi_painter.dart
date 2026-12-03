import 'package:flutter/material.dart';

import 'stroke_data.dart';

/// Maps the 1024-unit glyph box into a square canvas with [padding] (fraction of the side).
/// padding 0.1 matches the pictogram illustrations exactly (glyph square 20..180 of 200).
class GlyphFrame {
  GlyphFrame(Size size, {double padding = 0.1})
    : scale = (size.shortestSide * (1 - 2 * padding)) / StrokeData.em,
      offset = Offset((size.width - size.shortestSide * (1 - 2 * padding)) / 2, (size.height - size.shortestSide * (1 - 2 * padding)) / 2);

  final double scale;
  final Offset offset;

  Offset toGlyph(Offset local) => (local - offset) / scale;
  Offset toLocal(Offset glyph) => glyph * scale + offset;
  void apply(Canvas canvas) {
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
  }
}

/// Paints a character stroke by stroke. [progress] runs from 0 to strokeCount
/// (fractional values draw the current stroke partially, following its median).
class HanziPainter extends CustomPainter {
  HanziPainter({
    required this.data,
    required this.progress,
    required this.color,
    this.outlineColor,
    this.padding = 0.1,
    this.highlightStroke,
    this.highlightProgress = 0,
    this.highlightColor = const Color(0xFFFF5A5F),
    this.completed,
  });

  final StrokeData data;
  final double progress;
  final Color color;
  final Color? outlineColor;
  final double padding;

  /// Hint animation: draws stroke [highlightStroke] up to [highlightProgress] in [highlightColor].
  final int? highlightStroke;
  final double highlightProgress;
  final Color highlightColor;

  /// When set (writing practice), only these strokes are drawn in [color] regardless of [progress].
  final Set<int>? completed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    GlyphFrame(size, padding: padding).apply(canvas);
    final fill = Paint()
      ..color = color
      ..isAntiAlias = true;
    if (outlineColor != null) {
      final o = Paint()..color = outlineColor!;
      for (final s in data.strokes) {
        canvas.drawPath(s, o);
      }
    }
    for (var i = 0; i < data.count; i++) {
      if (completed != null) {
        if (completed!.contains(i)) canvas.drawPath(data.strokes[i], fill);
        continue;
      }
      if (progress >= i + 1) {
        canvas.drawPath(data.strokes[i], fill);
      } else if (progress > i) {
        _partial(canvas, i, progress - i, color);
      }
    }
    if (highlightStroke != null && highlightStroke! < data.count && highlightProgress > 0) {
      _partial(canvas, highlightStroke!, highlightProgress.clamp(0, 1).toDouble(), highlightColor);
    }
    canvas.restore();
  }

  void _partial(Canvas canvas, int i, double t, Color c) {
    final len = data.medianLengths[i];
    final metrics = data.medianPaths[i].computeMetrics().toList();
    canvas.save();
    canvas.clipPath(data.strokes[i]);
    final paint = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 150
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    var remaining = len * t;
    for (final m in metrics) {
      if (remaining <= 0) break;
      final take = remaining.clamp(0, m.length).toDouble();
      canvas.drawPath(m.extractPath(0, take), paint);
      remaining -= take;
    }
    if (len == 0 && t > 0) canvas.drawPath(data.strokes[i], Paint()..color = c);
    canvas.restore();
  }

  @override
  bool shouldRepaint(HanziPainter old) =>
      old.progress != progress ||
      old.data != data ||
      old.color != color ||
      old.outlineColor != outlineColor ||
      old.highlightStroke != highlightStroke ||
      old.highlightProgress != highlightProgress ||
      old.completed?.length != completed?.length;
}

/// The 米字格 practice grid.
class MiGridPainter extends CustomPainter {
  MiGridPainter({this.color = const Color(0xFFE9C9C3), this.border = const Color(0xFFE5484D)});
  final Color color;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    final dash = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    void dashed(Offset a, Offset b) {
      final d = b - a;
      final n = (d.distance / 9).floor();
      for (var i = 0; i < n; i += 2) {
        canvas.drawLine(a + d * (i / n), a + d * ((i + 1) / n), dash);
      }
    }

    final frame = RRect.fromRectAndRadius(r.deflate(1), const Radius.circular(18));
    // Keep the guide lines inside the rounded frame (the diagonals would poke out at the corners).
    canvas.save();
    canvas.clipRRect(frame);
    dashed(r.topLeft, r.bottomRight);
    dashed(r.topRight, r.bottomLeft);
    dashed(Offset(r.center.dx, 0), Offset(r.center.dx, size.height));
    dashed(Offset(0, r.center.dy), Offset(size.width, r.center.dy));
    canvas.restore();
    canvas.drawRRect(
      frame,
      Paint()
        ..color = border.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(MiGridPainter old) => false;
}

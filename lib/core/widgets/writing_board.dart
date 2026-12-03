import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import '../hanzi/hanzi_painter.dart';
import '../hanzi/stroke_data.dart';
import '../hanzi/stroke_matcher.dart';

/// Trace-to-write practice on a 米字格 grid. Each stroke is checked against the expected
/// median; after two misses the stroke is demonstrated. Reports total mistakes when done.
class WritingBoard extends StatefulWidget {
  const WritingBoard({super.key, required this.data, required this.onComplete, this.showOutline = true, this.inkColor = AppColors.ink, this.onStroke});

  final StrokeData data;
  final ValueChanged<int> onComplete;
  final bool showOutline;
  final Color inkColor;

  /// Called after each attempt with (strokeIndex, correct).
  final void Function(int index, bool correct)? onStroke;

  @override
  State<WritingBoard> createState() => WritingBoardState();
}

class WritingBoardState extends State<WritingBoard> with TickerProviderStateMixin {
  late final AnimationController _hint = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  final Set<int> _done = {};
  final List<Offset> _drawn = [];
  int _current = 0;
  int _missesHere = 0;
  int _mistakes = 0;
  bool _wrong = false;
  Size _size = Size.zero;

  int get current => _current;
  int get mistakes => _mistakes;
  bool get finished => _current >= widget.data.count;

  void restart() {
    setState(() {
      _done.clear();
      _drawn.clear();
      _current = 0;
      _missesHere = 0;
      _mistakes = 0;
      _hint.reset();
    });
  }

  void hint() {
    if (!finished) _hint.forward(from: 0);
  }

  void _evaluate() {
    if (finished || _drawn.isEmpty) return;
    final frame = GlyphFrame(_size, padding: 0.1);
    final pts = _drawn.map(frame.toGlyph).toList();
    final ok = StrokeMatcher.matches(pts, widget.data.medians[_current], leniency: 1.0 + _missesHere * 0.2);
    widget.onStroke?.call(_current, ok);
    if (ok) {
      HapticFeedback.lightImpact();
      _done.add(_current);
      _current++;
      _missesHere = 0;
      _hint.reset();
      if (finished) {
        Future.delayed(const Duration(milliseconds: 250), () => widget.onComplete(_mistakes));
      }
    } else {
      HapticFeedback.mediumImpact();
      _missesHere++;
      _mistakes++;
      _wrong = true;
      Future.delayed(const Duration(milliseconds: 380), () {
        if (mounted) setState(() => _wrong = false);
      });
      if (_missesHere >= 2) hint();
    }
    _drawn.clear();
    setState(() {});
  }

  @override
  void dispose() {
    _hint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, c) {
          _size = Size(c.maxWidth, c.maxHeight);
          return GestureDetector(
            onPanStart: (d) => setState(() {
              _hint.reset();
              _drawn
                ..clear()
                ..add(d.localPosition);
            }),
            onPanUpdate: (d) => setState(() => _drawn.add(d.localPosition)),
            onPanEnd: (_) => _evaluate(),
            onTapUp: (d) {
              _drawn
                ..clear()
                ..add(d.localPosition);
              _evaluate();
            },
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: MiGridPainter()),
                  AnimatedBuilder(
                    animation: _hint,
                    builder: (_, _) => CustomPaint(
                      painter: HanziPainter(
                        data: widget.data,
                        progress: 0,
                        color: widget.inkColor,
                        outlineColor: widget.showOutline ? const Color(0xFFE7EAF0) : null,
                        completed: _done,
                        highlightStroke: finished ? null : _current,
                        highlightProgress: _hint.value,
                        highlightColor: AppColors.coral.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                  CustomPaint(painter: _InkPainter(List.of(_drawn), _wrong ? AppColors.coral : AppColors.sky, c.maxWidth * 0.045)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.points, this.color, this.width);
  final List<Offset> points;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (points.length == 1) {
      canvas.drawCircle(points.first, width / 2, paint..style = PaintingStyle.fill);
      return;
    }
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_InkPainter old) => true;
}

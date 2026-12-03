import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../hanzi/hanzi_painter.dart';
import '../hanzi/stroke_data.dart';
import '../services/stroke_service.dart';
import '../utils/pinyin.dart';

double _eased(double raw) {
  final i = raw.floorToDouble();
  return i + Curves.easeInOut.transform((raw - i).clamp(0, 1));
}

/// One character drawn from its stroke data — static, or animated in stroke order.
/// Falls back to the system font when no stroke data exists.
class HanziView extends StatefulWidget {
  const HanziView({
    super.key,
    required this.char,
    this.size = 120,
    this.color = AppColors.ink,
    this.animate = false,
    this.outlineColor,
    this.padding = 0.1,
    this.strokeMs = 650,
    this.onDone,
  });

  final String char;
  final double size;
  final Color color;
  final bool animate;
  final Color? outlineColor;
  final double padding;
  final int strokeMs;
  final VoidCallback? onDone;

  @override
  State<HanziView> createState() => _HanziViewState();
}

class _HanziViewState extends State<HanziView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this);
  StrokeData? _data;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final cached = StrokeService.to.cached(widget.char);
    if (cached != null) {
      _ready(cached);
    } else {
      StrokeService.to.load(widget.char).then((d) {
        if (mounted) setState(() => _ready(d));
      });
    }
  }

  void _ready(StrokeData? d) {
    _data = d;
    _loaded = true;
    if (d != null && widget.animate) {
      _ctrl.duration = Duration(milliseconds: widget.strokeMs * d.count);
      _ctrl.forward(from: 0).whenComplete(() => widget.onDone?.call());
    } else {
      _ctrl.value = 1;
      if (widget.animate) WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone?.call());
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    if (!_loaded) return SizedBox.square(dimension: s);
    final d = _data;
    if (d == null) {
      return SizedBox.square(
        dimension: s,
        child: Center(
          child: Text(widget.char, style: AppText.hanzi(s * (1 - 2 * widget.padding) * 0.86, color: widget.color)),
        ),
      );
    }
    return SizedBox.square(
      dimension: s,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) => CustomPaint(
          painter: HanziPainter(
            data: d,
            progress: _eased(_ctrl.value * d.count),
            color: widget.color,
            outlineColor: widget.outlineColor,
            padding: widget.padding,
          ),
        ),
      ),
    );
  }
}

/// A whole word, character after character (strokes flow from one character to the next).
class HanziWordView extends StatefulWidget {
  const HanziWordView({
    super.key,
    required this.text,
    this.charSize = 96,
    this.color = AppColors.ink,
    this.animate = false,
    this.outlineColor,
    this.strokeMs = 520,
    this.spacing = 0,
    this.onDone,
  });

  final String text;
  final double charSize;
  final Color color;
  final bool animate;
  final Color? outlineColor;
  final int strokeMs;
  final double spacing;
  final VoidCallback? onDone;

  @override
  State<HanziWordView> createState() => _HanziWordViewState();
}

class _HanziWordViewState extends State<HanziWordView> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(vsync: this);
  late final List<String> _chars = widget.text.runes.map(String.fromCharCode).toList();
  List<StrokeData?> _data = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    StrokeService.to.loadAll(_chars.map((c) => TextNorm.hasHan(c) ? c : '')).then((list) {
      if (!mounted) return;
      setState(() {
        _data = list;
        _loaded = true;
      });
      final total = list.fold<int>(0, (a, d) => a + (d?.count ?? 0));
      if (widget.animate && total > 0) {
        _ctrl.duration = Duration(milliseconds: widget.strokeMs * total);
        _ctrl.forward(from: 0).whenComplete(() => widget.onDone?.call());
      } else {
        _ctrl.value = 1;
        if (widget.animate) widget.onDone?.call();
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.charSize;
    if (!_loaded) return SizedBox(height: s, width: s * _chars.length);
    final total = _data.fold<int>(0, (a, d) => a + (d?.count ?? 0));
    return Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, _) {
          final global = _eased(_ctrl.value * total);
          var offset = 0;
          final children = <Widget>[];
          for (var i = 0; i < _chars.length; i++) {
            final d = i < _data.length ? _data[i] : null;
            if (i > 0 && widget.spacing > 0) children.add(SizedBox(width: widget.spacing));
            if (d == null) {
              children.add(
                SizedBox(
                  height: s,
                  width: TextNorm.hasHan(_chars[i]) ? s : s * 0.45,
                  child: Center(
                    child: Text(_chars[i], style: AppText.hanzi(s * 0.7, color: widget.color)),
                  ),
                ),
              );
              continue;
            }
            final local = (global - offset).clamp(0.0, d.count.toDouble());
            offset += d.count;
            children.add(
              SizedBox.square(
                dimension: s,
                child: CustomPaint(
                  painter: HanziPainter(data: d, progress: local, color: widget.color, outlineColor: widget.outlineColor, padding: 0.06),
                ),
              ),
            );
          }
          return Row(mainAxisSize: MainAxisSize.min, children: children);
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';

enum ChunkyStyle { primary, success, danger, sun, plum, neutral, ghost }

/// A tactile, flat 3-D button: a colored face sitting on a darker edge that sinks when pressed.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = ChunkyStyle.primary,
    this.icon,
    this.expand = true,
    this.height = 54,
    this.color,
    this.edgeColor,
    this.textColor,
    this.padding = 18,
  });

  final String label;
  final VoidCallback? onPressed;
  final ChunkyStyle style;
  final IconData? icon;
  final bool expand;
  final double height;
  final Color? color;
  final Color? edgeColor;
  final Color? textColor;

  /// Space between the label and the left and right edges; narrow buttons in a row use less.
  final double padding;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;
  static const _depth = 5.0;

  (Color, Color, Color) get _colors {
    if (widget.onPressed == null) return (AppColors.locked, AppColors.lockedDark, Colors.white);
    if (widget.color != null) return (widget.color!, widget.edgeColor ?? Color.lerp(widget.color, Colors.black, 0.22)!, widget.textColor ?? Colors.white);
    return switch (widget.style) {
      ChunkyStyle.primary => (AppColors.sky, AppColors.skyDark, Colors.white),
      ChunkyStyle.success => (AppColors.grass, AppColors.grassDark, Colors.white),
      ChunkyStyle.danger => (AppColors.coral, AppColors.coralDark, Colors.white),
      ChunkyStyle.sun => (AppColors.sun, AppColors.sunDark, AppColors.ink),
      ChunkyStyle.plum => (AppColors.plum, AppColors.plumDark, Colors.white),
      ChunkyStyle.neutral => (Colors.white, AppColors.line, AppColors.ink),
      ChunkyStyle.ghost => (AppColors.paper, AppColors.line, AppColors.inkSoft),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (face, edge, text) = _colors;
    final enabled = widget.onPressed != null;
    final radius = BorderRadius.circular(18);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[Icon(widget.icon, color: text, size: 22), if (widget.label.isNotEmpty) const SizedBox(width: 8)],
        if (widget.label.isNotEmpty)
          // A label that does not fit shrinks a little instead of being cut off.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                widget.label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(color: text, fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
      ],
    );
    final button = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTap: enabled
          ? () {
              HapticFeedback.selectionClick();
              widget.onPressed!();
            }
          : null,
      // The face is a real (non-positioned) box so the button has an intrinsic width when it does
      // not expand; the 3-D edge is a solid shadow below it that the face covers when pressed.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        height: widget.height,
        margin: EdgeInsets.only(top: _down ? _depth : 0, bottom: _down ? 0 : _depth),
        padding: EdgeInsets.symmetric(horizontal: widget.padding),
        decoration: BoxDecoration(
          color: face,
          borderRadius: radius,
          border: widget.style == ChunkyStyle.neutral && enabled ? Border.all(color: AppColors.line, width: 2) : null,
          boxShadow: [if (!_down) BoxShadow(color: edge, offset: const Offset(0, _depth))],
        ),
        child: Center(child: content),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: widget.expand ? SizedBox(width: double.infinity, child: button) : IntrinsicWidth(child: button),
    );
  }
}

/// A square/round tappable tile with the same 3-D edge, used for answer options.
class PressableTile extends StatefulWidget {
  const PressableTile({
    super.key,
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    this.borderColor = AppColors.line,
    this.edgeColor,
    this.radius = 20,
    this.depth = 4,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color borderColor;
  final Color? edgeColor;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry padding;

  @override
  State<PressableTile> createState() => _PressableTileState();
}

class _PressableTileState extends State<PressableTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    final edge = widget.edgeColor ?? widget.borderColor;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapCancel: widget.onTap == null ? null : () => setState(() => _down = false),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _down = false),
      onTap: widget.onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        margin: EdgeInsets.only(top: _down ? widget.depth : 0, bottom: _down ? 0 : widget.depth),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: r,
          border: Border.all(color: widget.borderColor, width: 2),
          boxShadow: [if (!_down) BoxShadow(color: edge, offset: Offset(0, widget.depth), blurRadius: 0)],
        ),
        padding: widget.padding,
        child: widget.child,
      ),
    );
  }
}

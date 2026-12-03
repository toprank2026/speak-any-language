import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_colors.dart';
import '../art/illustration_factory.dart';
import '../models/content_models.dart';
import '../services/content_service.dart';
import 'hanzi_view.dart';

/// Draws a word: its SVG illustration, generated art (color/number/clock/calendar),
/// or — when nothing fits — a decorative tile with the word itself drawn in strokes.
class ArtView extends StatelessWidget {
  const ArtView({super.key, required this.art, required this.text, this.size = 120, this.colorToken, this.background = true, this.radius});

  final ArtSpec art;
  final String text;
  final double size;
  final String? colorToken;
  final bool background;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final swatch = colorToken != null ? AppColors.token(colorToken) : AppColors.forKey(text);
    final inner = _inner(swatch);
    if (!background) return SizedBox.square(dimension: size, child: inner);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: swatch.light, borderRadius: BorderRadius.circular(radius ?? size * 0.24)),
      padding: EdgeInsets.all(size * 0.07),
      child: inner,
    );
  }

  Widget _inner(Swatch3 swatch) {
    switch (art.type) {
      case ArtType.illustration:
        if (ContentService.to.hasIllustration(art.key)) {
          return SvgPicture.asset('assets/illustrations/${art.key}.svg', fit: BoxFit.contain, excludeFromSemantics: true);
        }
        return GlyphArt(text: text, swatch: swatch);
      case ArtType.number when art.value > 10:
        return Stack(
          alignment: Alignment.center,
          children: [
            SvgPicture.string(IllustrationFactory.number(art.value)),
            FittedBox(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Text(
                  '${art.value}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink, fontSize: 40),
                ),
              ),
            ),
          ],
        );
      case ArtType.glyph:
        return GlyphArt(text: text, swatch: swatch);
      default:
        final svg = IllustrationFactory.build(art);
        return svg == null ? GlyphArt(text: text, swatch: swatch) : SvgPicture.string(svg, fit: BoxFit.contain);
    }
  }
}

/// A patterned tile with the word drawn stroke by stroke (used when a word has no picture).
class GlyphArt extends StatelessWidget {
  const GlyphArt({super.key, required this.text, required this.swatch});
  final String text;
  final Swatch3 swatch;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final side = min(c.maxWidth, c.maxHeight);
      final n = max(1, text.runes.length);
      // One character fills the circle; a row of n must keep its corners inside it.
      final charSize = n == 1 ? side * 0.62 : side * 0.84 / sqrt(n * n + 1);
      return Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: CustomPaint(painter: _DotsPainter(swatch.base))),
          Container(
            width: side * 0.86,
            height: side * 0.86,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.9),
              shape: BoxShape.circle,
              border: Border.all(color: swatch.base, width: side * 0.03),
            ),
          ),
          HanziWordView(text: text, charSize: charSize, color: AppColors.ink),
        ],
      );
    },
  );
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color.withValues(alpha: 0.35);
    final step = size.width / 6;
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawCircle(Offset(x, y), size.width * 0.018, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// Picture + character: the pictogram illustration with the real character drawn on top
/// in exactly the matching position (both use the 10 % glyph frame).
class PictogramStage extends StatelessWidget {
  const PictogramStage({
    super.key,
    required this.char,
    required this.illustration,
    this.size = 220,
    this.colorToken = 'sun',
    this.pictureOpacity = 1,
    this.charOpacity = 1,
    this.animate = false,
    this.background = true,
    this.radius,
    this.onDone,
  });

  final String char;
  final String illustration;
  final double size;
  final String colorToken;
  final double pictureOpacity;
  final double charOpacity;
  final bool animate;
  final bool background;
  final double? radius;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.token(colorToken);
    final hasPicture = ContentService.to.hasIllustration(illustration);
    return Container(
      width: size,
      height: size,
      decoration: background ? BoxDecoration(color: swatch.light, borderRadius: BorderRadius.circular(radius ?? size * 0.16)) : null,
      child: Stack(
        children: [
          if (hasPicture)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 450),
              opacity: pictureOpacity,
              child: SvgPicture.asset('assets/illustrations/$illustration.svg', width: size, height: size, fit: BoxFit.contain, excludeFromSemantics: true),
            ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 450),
            opacity: charOpacity,
            child: HanziView(
              char: char,
              size: size,
              animate: animate,
              color: AppColors.ink.withValues(alpha: hasPicture ? 0.88 : 1),
              onDone: onDone,
            ),
          ),
        ],
      ),
    );
  }
}

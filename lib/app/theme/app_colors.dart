import 'package:flutter/material.dart';

/// A palette swatch: the base color plus a darker edge (3-D shadows) and a light tint (backgrounds).
class Swatch3 {
  const Swatch3(this.base, this.dark, this.light);
  final Color base;
  final Color dark;
  final Color light;

  /// Readable text/icon color on [base]: ink on bright swatches (sun), white on the rest.
  Color get onBase => base.computeLuminance() > 0.55 ? AppColors.ink : Colors.white;
}

/// Flat, bright picture-book palette.
abstract final class AppColors {
  static const sky = Color(0xFF33B5E5);
  static const skyDark = Color(0xFF1E8FC0);
  static const skyLight = Color(0xFFDDF3FC);
  static const sun = Color(0xFFFFC93C);
  static const sunDark = Color(0xFFE5A800);
  static const sunLight = Color(0xFFFFF3CC);
  static const grass = Color(0xFF4CC06E);
  static const grassDark = Color(0xFF2E9B50);
  static const grassLight = Color(0xFFE2F7E8);
  static const flame = Color(0xFFFF8A3D);
  static const flameDark = Color(0xFFE5671B);
  static const flameLight = Color(0xFFFFE7D6);
  static const coral = Color(0xFFFF5A5F);
  static const coralDark = Color(0xFFD93A40);
  static const coralLight = Color(0xFFFFE3E4);
  static const plum = Color(0xFF8E7CF0);
  static const plumDark = Color(0xFF6A57D1);
  static const plumLight = Color(0xFFECE8FF);
  static const teal = Color(0xFF20C5B5);
  static const tealDark = Color(0xFF0F9A8C);
  static const tealLight = Color(0xFFD9F6F3);
  static const earth = Color(0xFFA9744F);
  static const earthDark = Color(0xFF7A4E31);
  static const earthLight = Color(0xFFF3E6DA);
  static const rose = Color(0xFFFF8FB1);
  static const roseDark = Color(0xFFE0668F);
  static const roseLight = Color(0xFFFFE6EE);

  static const ink = Color(0xFF1F2A44);
  static const inkSoft = Color(0xFF5B6478);
  static const inkFaint = Color(0xFF9AA1B0);
  static const paper = Color(0xFFFFFAF2);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFEDE6DA);
  static const locked = Color(0xFFD5D9E0);
  static const lockedDark = Color(0xFFB4BAC5);

  static const success = grass;
  static const error = coral;

  /// Pinyin tone colors (1–4, neutral).
  static const tones = <Color>[Color(0xFFE5484D), Color(0xFF2FA84F), Color(0xFF2F80ED), Color(0xFF8E44AD), Color(0xFF8A8F98)];

  static const _tokens = <String, Swatch3>{
    'sky': Swatch3(sky, skyDark, skyLight),
    'sun': Swatch3(sun, sunDark, sunLight),
    'grass': Swatch3(grass, grassDark, grassLight),
    'flame': Swatch3(flame, flameDark, flameLight),
    'coral': Swatch3(coral, coralDark, coralLight),
    'plum': Swatch3(plum, plumDark, plumLight),
    'teal': Swatch3(teal, tealDark, tealLight),
    'earth': Swatch3(earth, earthDark, earthLight),
    'rose': Swatch3(rose, roseDark, roseLight),
  };

  static const tokenNames = ['sky', 'sun', 'grass', 'flame', 'coral', 'plum', 'teal', 'earth', 'rose'];

  /// Resolves a content color token (`"sky"`, `"sun"` …) to a swatch.
  static Swatch3 token(String? name) => _tokens[name] ?? _tokens['sky']!;

  /// Deterministic swatch for any string (used when content has no color).
  static Swatch3 forKey(String key) => token(tokenNames[key.codeUnits.fold<int>(0, (a, b) => a + b) % tokenNames.length]);

  static Color tone(int tone) => tones[(tone.clamp(1, 5)) - 1];
}

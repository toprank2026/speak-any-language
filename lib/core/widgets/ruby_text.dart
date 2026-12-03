import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../models/content_models.dart';
import '../services/settings_service.dart';
import '../utils/pinyin.dart';

/// Chinese text with pinyin above every character (always laid out left-to-right).
class RubyText extends StatelessWidget {
  const RubyText({
    super.key,
    required this.tokens,
    this.hanziSize = 26,
    this.showPinyin,
    this.toneColors,
    this.color = AppColors.ink,
    this.alignment = WrapAlignment.center,
  });

  final List<Token> tokens;
  final double hanziSize;
  final bool? showPinyin;
  final bool? toneColors;
  final Color color;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    final pinyinOn = showPinyin ?? SettingsService.to.showPinyin.value;
    final colors = toneColors ?? SettingsService.to.toneColors.value;
    final pinyinSize = hanziSize * 0.46;
    final hanziStyle = AppText.hanzi(hanziSize, color: color);

    Widget cell(String char, String syllable) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (pinyinOn)
          Text(syllable, style: AppText.pinyin(pinyinSize, color: colors && syllable.isNotEmpty ? AppColors.tone(Pinyin.toneOf(syllable)) : AppColors.inkSoft)),
        Text(char, style: hanziStyle),
      ],
    );

    List<Widget> cellsOf(Token t) {
      final syl = t.syllables;
      var si = 0;
      return [for (final c in t.text.runes.map(String.fromCharCode)) cell(c, TextNorm.hasHan(c) && si < syl.length ? syl[si++] : '')];
    }

    // Punctuation sticks to the word before it: no gap in between, and it never starts a line.
    final groups = <List<Token>>[];
    for (final t in tokens) {
      if (t.isPunctuation && groups.isNotEmpty) {
        groups.last.add(t);
      } else {
        groups.add([t]);
      }
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Wrap(
        alignment: alignment,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: hanziSize * 0.12,
        runSpacing: hanziSize * 0.35,
        children: [
          for (final g in groups) Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [for (final t in g) ...cellsOf(t)]),
        ],
      ),
    );
  }
}

/// Pinyin with each syllable tinted by its tone.
class PinyinText extends StatelessWidget {
  const PinyinText(this.syllables, {super.key, this.size = 16, this.joined = true, this.toneColors, this.weight = FontWeight.w600, this.textAlign});

  /// Builds from a display string like "Nǐ jiào shénme?" (colors per space-separated word).
  PinyinText.sentence(String text, {Key? key, double size = 15, bool? toneColors, FontWeight weight = FontWeight.w500, TextAlign? textAlign})
    : this(text.split(' '), key: key, size: size, joined: false, toneColors: toneColors, weight: weight, textAlign: textAlign);

  final List<String> syllables;
  final double size;
  final bool joined;
  final bool? toneColors;
  final FontWeight weight;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final colors = toneColors ?? SettingsService.to.toneColors.value;
    final spans = <TextSpan>[];
    for (var i = 0; i < syllables.length; i++) {
      final s = syllables[i];
      if (i > 0) {
        if (!joined) {
          spans.add(const TextSpan(text: ' '));
        } else if (s.isNotEmpty && 'aoe'.contains(Pinyin.strip(s[0]).toLowerCase())) {
          spans.add(const TextSpan(text: "'"));
        }
      }
      spans.add(
        TextSpan(
          text: s,
          style: TextStyle(color: colors ? AppColors.tone(Pinyin.toneOf(s)) : AppColors.inkSoft),
        ),
      );
    }
    return Text.rich(
      TextSpan(
        style: AppText.pinyin(size, weight: weight),
        children: spans,
      ),
      textAlign: textAlign,
      textDirection: TextDirection.ltr,
    );
  }
}

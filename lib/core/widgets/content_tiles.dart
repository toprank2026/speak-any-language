import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../models/content_models.dart';
import '../services/repositories.dart';
import 'art_view.dart';
import 'audio_buttons.dart';
import 'common.dart';
import 'detail_sheets.dart';
import 'ruby_text.dart';

/// Start alignment for Chinese text (always laid out LTR) inside the current UI direction.
WrapAlignment chineseStart(BuildContext context) => Directionality.of(context) == TextDirection.rtl ? WrapAlignment.end : WrapAlignment.start;

/// A vocabulary row: picture, characters, pinyin, meaning, audio and ★.
class WordTile extends StatelessWidget {
  const WordTile({super.key, required this.word, this.onTap, this.showArt = true, this.learned = false});

  final Word word;
  final VoidCallback? onTap;
  final bool showArt;
  final bool learned;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 4, 10),
      onTap: onTap ?? () => DetailSheets.word(word, context: context),
      child: Row(
        children: [
          if (showArt) ...[ArtView(art: word.art, text: word.text, size: 58, radius: 16), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        word.text,
                        style: AppText.hanzi(24, weight: FontWeight.w600),
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (learned) ...[const SizedBox(width: 6), const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.grass)],
                  ],
                ),
                PinyinText(word.syllables, size: 14),
                const SizedBox(height: 2),
                Text(
                  word.meaning.meaning,
                  style: t.bodyMedium?.copyWith(color: AppColors.ink),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SpeakButton(text: word.text, size: 38),
          FavoriteButton(id: word.id, size: 24),
        ],
      ),
    );
  }
}

/// A phrasebook row: meaning on top, Chinese with pinyin below.
class PhraseTile extends StatelessWidget {
  const PhraseTile({super.key, required this.sentence, this.onTap});

  final Sentence sentence;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
      onTap: onTap ?? () => DetailSheets.phrase(sentence, context: context),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(sentence.meaning.meaning, style: t.titleSmall?.copyWith(color: AppColors.inkSoft)),
                const SizedBox(height: 6),
                RubyText(tokens: sentence.tokens, hanziSize: 22, alignment: chineseStart(context)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SpeakButton(text: sentence.text, size: 38),
              FavoriteButton(id: sentence.id, size: 24),
            ],
          ),
        ],
      ),
    );
  }
}

/// A building-block character row (search results).
class PictogramTile extends StatelessWidget {
  const PictogramTile({super.key, required this.pictogram});
  final Pictogram pictogram;

  @override
  Widget build(BuildContext context) {
    final p = pictogram;
    final t = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
      onTap: () => Get.toNamed(Routes.character, arguments: p.char),
      child: Row(
        children: [
          PictogramStage(char: p.char, illustration: p.illustration, size: 58, colorToken: p.color, radius: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.char, style: AppText.hanzi(24, weight: FontWeight.w600)),
                PinyinText([p.pinyin], size: 14),
                Text(
                  p.meaning.meaning,
                  style: t.bodyMedium?.copyWith(color: AppColors.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TagChip('building_block'.tr, color: AppColors.token(p.color).light, textColor: AppColors.token(p.color).dark, icon: Icons.brush_rounded),
        ],
      ),
    );
  }
}

/// Renders any search/favorites hit.
class HitTile extends StatelessWidget {
  const HitTile({super.key, required this.hit});
  final ContentHit hit;

  @override
  Widget build(BuildContext context) => switch (hit.kind) {
    HitKind.word => WordTile(word: hit.word!),
    HitKind.phrase => PhraseTile(sentence: hit.sentence!),
    HitKind.pictogram => PictogramTile(pictogram: hit.pictogram!),
  };
}

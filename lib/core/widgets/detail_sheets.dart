import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../models/content_models.dart';
import '../services/content_service.dart';
import '../services/progress_service.dart';
import '../services/stroke_service.dart';
import '../utils/pinyin.dart';
import 'art_view.dart';
import 'audio_buttons.dart';
import 'chunky_button.dart';
import 'common.dart';
import 'hanzi_view.dart';
import 'ruby_text.dart';

/// Bottom sheets with the full details of a word or a phrase.
abstract final class DetailSheets {
  static Future<void> word(Word word, {BuildContext? context}) => _show(context, (_) => _WordSheet(word: word));

  static Future<void> phrase(Sentence sentence, {BuildContext? context}) => _show(context, (_) => _PhraseSheet(sentence: sentence));

  static Future<void> _show(BuildContext? context, WidgetBuilder builder) => showModalBottomSheet<void>(
    context: context ?? Get.context!,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.88),
      child: builder(ctx),
    ),
  );
}

class _WordSheet extends StatefulWidget {
  const _WordSheet({required this.word});
  final Word word;

  @override
  State<_WordSheet> createState() => _WordSheetState();
}

class _WordSheetState extends State<_WordSheet> {
  int _replay = 0;

  Word get w => widget.word;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final pictogram = w.isSingleChar ? ContentService.to.pictogram(w.text) : null;
    final writable = w.chars.where((c) => TextNorm.hasHan(c) && StrokeService.to.has(c)).toList();
    final charSize = w.chars.length <= 2 ? 72.0 : (w.chars.length == 3 ? 60.0 : 48.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          if (pictogram != null)
            PictogramStage(char: pictogram.char, illustration: pictogram.illustration, size: 170, colorToken: pictogram.color)
          else
            ArtView(art: w.art, text: w.text, size: 150),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => setState(() => _replay++),
            child: HanziWordView(key: ValueKey(_replay), text: w.text, charSize: charSize, animate: true),
          ),
          const SizedBox(height: 6),
          PinyinText(w.syllables, size: 22),
          const SizedBox(height: 4),
          Text(w.meaning.meaning, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpeakButton(text: w.text, size: 52),
              const SizedBox(width: 14),
              SpeakButton(text: w.text, size: 44, slow: true, color: AppColors.teal, edge: AppColors.tealDark),
              const SizedBox(width: 6),
              FavoriteButton(id: w.id, size: 30),
            ],
          ),
          if (w.example != null) ...[const SizedBox(height: 18), _ExampleCard(sentence: w.example!)],
          Obx(() {
            final learned = ProgressService.to.learned.contains(w.text);
            return learned
                ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: TagChip('learned'.tr, color: AppColors.grassLight, textColor: AppColors.grassDark, icon: Icons.check_rounded),
                  )
                : const SizedBox.shrink();
          }),
          const SizedBox(height: 18),
          if (writable.isNotEmpty)
            ChunkyButton(
              label: 'write_it'.tr,
              icon: Icons.draw_rounded,
              style: ChunkyStyle.success,
              onPressed: () {
                Navigator.of(context).pop();
                Get.toNamed(Routes.writing, arguments: WritingArgs(writable, title: w.text));
              },
            ),
          if (pictogram != null) ...[
            const SizedBox(height: 10),
            ChunkyButton(
              label: 'see_story'.tr,
              icon: Icons.auto_stories_rounded,
              style: ChunkyStyle.neutral,
              onPressed: () {
                Navigator.of(context).pop();
                Get.toNamed(Routes.character, arguments: pictogram.char);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.sentence});
  final Sentence sentence;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SoftCard(
      color: AppColors.sunLight,
      borderColor: AppColors.sun.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.format_quote_rounded, color: AppColors.sunDark),
              const SizedBox(width: 6),
              Expanded(child: Text('example'.tr, style: t.titleSmall)),
              SpeakButton(text: sentence.text, size: 36, color: AppColors.sunDark, edge: AppColors.earth),
            ],
          ),
          const SizedBox(height: 8),
          RubyText(tokens: sentence.tokens, hanziSize: 22),
          const SizedBox(height: 6),
          Text(
            sentence.meaning.meaning,
            style: t.bodyMedium?.copyWith(color: AppColors.ink),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _PhraseSheet extends StatelessWidget {
  const _PhraseSheet({required this.sentence});
  final Sentence sentence;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final s = sentence;
    final seen = <String>{};
    final words = [
      for (final tok in s.words)
        if (seen.add(tok.text)) ContentService.to.wordByText(tok.text),
    ].nonNulls.toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.meaning.meaning, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          SoftCard(
            padding: const EdgeInsets.fromLTRB(14, 18, 14, 18),
            child: RubyText(tokens: s.tokens, hanziSize: 32),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SpeakButton(text: s.text, size: 52),
              const SizedBox(width: 14),
              SpeakButton(text: s.text, size: 44, slow: true, color: AppColors.teal, edge: AppColors.tealDark),
              const SizedBox(width: 6),
              FavoriteButton(id: s.id, size: 30),
            ],
          ),
          if (s.note != null && !s.note!.isEmpty) ...[
            const SizedBox(height: 16),
            SoftCard(
              color: AppColors.skyLight,
              borderColor: AppColors.sky.withValues(alpha: 0.4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Mascot(mood: 'think', size: 44),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.note!.ui, style: t.bodyMedium?.copyWith(color: AppColors.ink)),
                  ),
                ],
              ),
            ),
          ],
          if (words.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('words_in_phrase'.tr, style: t.titleMedium),
            const SizedBox(height: 8),
            for (final w in words)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _MiniWordRow(word: w),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniWordRow extends StatelessWidget {
  const _MiniWordRow({required this.word});
  final Word word;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: () => DetailSheets.word(word, context: context),
      child: Row(
        children: [
          ArtView(art: word.art, text: word.text, size: 40, radius: 12),
          const SizedBox(width: 10),
          Text(word.text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          PinyinText(word.syllables, size: 13),
          const SizedBox(width: 8),
          Expanded(
            child: Text(word.meaning.meaning, style: t.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end),
          ),
          SpeakButton(text: word.text, size: 32),
        ],
      ),
    );
  }
}

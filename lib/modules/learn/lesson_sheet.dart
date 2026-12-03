import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/content_models.dart';
import '../../core/services/progress_service.dart';
import '../../core/widgets/art_view.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/ruby_text.dart';
import 'learn_controller.dart';

/// Bottom sheet with a lesson's words and the start button.
abstract final class LessonSheet {
  static Future<void> show(Lesson lesson, NodeState state, {required VoidCallback onStart}) => showModalBottomSheet<void>(
    context: Get.context!,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _LessonSheetBody(lesson: lesson, state: state, onStart: onStart),
  );
}

class _LessonSheetBody extends StatelessWidget {
  const _LessonSheetBody({required this.lesson, required this.state, required this.onStart});
  final Lesson lesson;
  final NodeState state;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final swatch = AppColors.token(lesson.unit.color);
    final stars = ProgressService.to.starsOf(lesson.id);
    final locked = state == NodeState.locked;
    final completed = state == NodeState.completed;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TagChip('unit_n'.trParams({'n': '${lesson.unit.order + 1}'}), color: swatch.light, textColor: swatch.dark),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(lesson.unit.title.ui, style: t.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (completed) StarRow(stars: stars, size: 22),
              ],
            ),
            const SizedBox(height: 10),
            Text(lesson.title.ui, style: t.headlineSmall),
            const SizedBox(height: 4),
            Text('lesson_n_of'.trParams({'n': '${lesson.indexInUnit + 1}', 'total': '${lesson.unit.lessons.length}'}), style: t.bodyMedium),
            const SizedBox(height: 16),
            Text('you_will_learn'.tr, style: t.titleMedium),
            const SizedBox(height: 10),
            Wrap(spacing: 10, runSpacing: 10, children: [for (final w in lesson.words) _WordChip(word: w)]),
            if (lesson.sentences.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('and_sentences'.trParams({'n': '${lesson.sentences.length}'}), style: t.bodyMedium),
            ],
            const SizedBox(height: 22),
            if (locked)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.locked.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: AppColors.inkSoft),
                    const SizedBox(width: 10),
                    Expanded(child: Text('locked_hint'.tr, style: t.bodyMedium)),
                  ],
                ),
              )
            else
              ChunkyButton(
                label: completed ? 'practice_again'.tr : 'start_lesson'.tr,
                icon: completed ? Icons.replay_rounded : Icons.play_arrow_rounded,
                color: swatch.base,
                edgeColor: swatch.dark,
                textColor: swatch.onBase,
                onPressed: () {
                  Navigator.of(context).pop();
                  onStart();
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _WordChip extends StatelessWidget {
  const _WordChip({required this.word});
  final Word word;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 12, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ArtView(art: word.art, text: word.text, size: 40, radius: 12),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                word.text,
                style: AppText.hanzi(18, weight: FontWeight.w600),
                textDirection: TextDirection.ltr,
              ),
              PinyinText(word.syllables, size: 11.5),
            ],
          ),
        ],
      ),
    );
  }
}

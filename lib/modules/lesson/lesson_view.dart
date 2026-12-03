import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_tiles.dart';
import '../../core/widgets/ruby_text.dart';
import 'exercise_views.dart';
import 'exercises.dart';
import 'lesson_controller.dart';

export 'lesson_controller.dart' show LessonBinding;

class LessonView extends GetView<LessonController> {
  const LessonView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) controller.requestExit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Obx(() {
            final ex = controller.current;
            if (ex == null) {
              return EmptyState(
                title: 'lesson_unavailable'.tr,
                mood: 'sad',
                action: ChunkyButton(label: 'back'.tr, onPressed: Get.back, expand: false),
              );
            }
            final i = controller.index.value;
            return Column(
              children: [
                _TopBar(progress: controller.progress, onClose: controller.requestExit),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    layoutBuilder: (current, previous) => Stack(fit: StackFit.expand, children: [...previous, ?current]),
                    transitionBuilder: (child, a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(a),
                        child: child,
                      ),
                    ),
                    child: KeyedSubtree(
                      key: ValueKey('ex_$i'),
                      child: ExerciseBody(exercise: ex),
                    ),
                  ),
                ),
                _BottomBar(exercise: ex),
              ],
            );
          }),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.progress, required this.onClose});
  final double progress;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(6, 8, 20, 4),
    child: Row(
      children: [
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded, color: AppColors.inkFaint, size: 28),
          tooltip: 'quit'.tr,
        ),
        Expanded(
          child: ProgressTrack(value: progress, color: AppColors.grass, height: 16),
        ),
      ],
    ),
  );
}

class _BottomBar extends GetView<LessonController> {
  const _BottomBar({required this.exercise});
  final Exercise exercise;

  @override
  Widget build(BuildContext context) => Obx(() {
    final state = controller.answer.value;
    if (state != AnswerState.idle) {
      return _FeedbackPanel(exercise: exercise, correct: state == AnswerState.correct, onNext: controller.next);
    }
    return _actions();
  });

  Widget _actions() {
    const pad = EdgeInsets.fromLTRB(20, 8, 20, 18);
    return switch (exercise) {
      IntroExercise() => Padding(
        padding: pad,
        child: ChunkyButton(label: 'continue'.tr, onPressed: controller.next),
      ),
      MatchExercise() => const SizedBox(height: 18),
      WritingExercise() => Padding(
        padding: pad,
        child: ChunkyButton(label: 'skip_writing'.tr, style: ChunkyStyle.ghost, onPressed: controller.skip),
      ),
      _ => Padding(
        padding: pad,
        child: Obx(() {
          controller.selected.value;
          controller.built.length;
          return ChunkyButton(label: 'check'.tr, style: ChunkyStyle.success, onPressed: controller.canCheck ? controller.check : null);
        }),
      ),
    };
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({required this.exercise, required this.correct, required this.onNext});
  final Exercise exercise;
  final bool correct;
  final VoidCallback onNext;

  static const _praise = ['praise_1', 'praise_2', 'praise_3', 'praise_4', 'praise_5'];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final swatch = correct ? AppColors.token('grass') : AppColors.token('coral');
    final solution = _solution(context);
    final praise = _praise[(exercise.hashCode).abs() % _praise.length].tr;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Transform.translate(offset: Offset(0, 60 * v), child: child),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
        decoration: BoxDecoration(
          color: swatch.light,
          border: Border(top: BorderSide(color: swatch.base.withValues(alpha: 0.5), width: 2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: swatch.base, shape: BoxShape.circle),
                  child: Icon(correct ? Icons.check_rounded : Icons.close_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(correct ? praise : 'correct_answer'.tr, style: t.titleLarge?.copyWith(color: swatch.dark)),
                ),
              ],
            ),
            if (solution != null) ...[const SizedBox(height: 8), solution],
            const SizedBox(height: 14),
            ChunkyButton(label: 'continue'.tr, style: correct ? ChunkyStyle.success : ChunkyStyle.danger, onPressed: onNext),
          ],
        ),
      ),
    );
  }

  Widget? _solution(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget wordLine(String text, List<String> syllables, String meaning) => Row(
      children: [
        Text(
          text,
          style: AppText.hanzi(24, weight: FontWeight.w600),
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(width: 8),
        PinyinText(syllables, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(meaning, style: t.bodyLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    return switch (exercise) {
      WordChoiceExercise(:final word) => correct && word.isSingleChar ? null : wordLine(word.text, word.syllables, word.meaning.meaning),
      ToneExercise(:final word) => wordLine(word.text, word.syllables, word.meaning.meaning),
      BuildSentenceExercise(:final sentence) || SentenceChoiceExercise(:final sentence) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RubyText(tokens: sentence.tokens, hanziSize: 20, alignment: chineseStart(context)),
          const SizedBox(height: 4),
          Text(sentence.meaning.meaning, style: t.bodyLarge),
        ],
      ),
      MatchExercise() => null,
      WritingExercise(:final char, :final word) => word == null ? null : wordLine(word.isSingleChar ? char : word.text, word.syllables, word.meaning.meaning),
      IntroExercise() => null,
    };
  }
}

/// Converts an elapsed lesson time to `m:ss`.
String formatDuration(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

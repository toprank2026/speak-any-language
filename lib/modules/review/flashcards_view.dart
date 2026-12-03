import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/srs_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/art_view.dart';
import '../../core/widgets/audio_buttons.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/ruby_text.dart';

class FlashcardsBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.put(FlashcardsController(args is FlashcardArgs ? args : const FlashcardArgs()));
  }
}

class FlashcardsController extends GetxController {
  FlashcardsController(this.args);
  final FlashcardArgs args;

  final cards = <Word>[].obs;
  final index = 0.obs;
  final flipped = false.obs;
  final finished = false.obs;
  final remembered = 0.obs;
  final forgotten = 0.obs;
  int _xp = 0;
  final _again = <String>{};

  Word? get current => index.value < cards.length ? cards[index.value] : null;
  String get title => args.title ?? 'flashcards'.tr;

  @override
  void onInit() {
    super.onInit();
    final keys = args.keys ?? SrsService.to.dueKeys(limit: 30);
    final seen = <String>{};
    cards.assignAll([
      for (final k in keys)
        if (seen.add(k)) ?ContentService.to.wordByText(k),
    ]);
  }

  void flip() {
    flipped.toggle();
    if (flipped.value && current != null) TtsService.to.speak(current!.text);
  }

  Future<void> rate(SrsRating rating) async {
    final w = current;
    if (w == null) return;
    await SrsService.to.review(w.text, rating);
    if (rating == SrsRating.again) {
      forgotten.value++;
      if (_again.add(w.text)) cards.add(w);
    } else {
      remembered.value++;
    }
    if (index.value + 1 >= cards.length) {
      await _finish();
    } else {
      flipped.value = false;
      index.value++;
    }
  }

  Future<void> _finish() async {
    _xp = min(20, max(3, remembered.value));
    await ProgressService.to.addXp(_xp);
    finished.value = true;
  }

  int get xp => _xp;
}

class FlashcardsView extends GetView<FlashcardsController> {
  const FlashcardsView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      body: SafeArea(
        child: Obx(() {
          if (c.cards.isEmpty) {
            return EmptyState(
              title: 'all_caught_up'.tr,
              message: 'all_caught_up_sub'.tr,
              mood: 'cheer',
              action: ChunkyButton(label: 'back'.tr, onPressed: Get.back, expand: false),
            );
          }
          if (c.finished.value) return _Summary(controller: c);
          final w = c.current!;
          final flipped = c.flipped.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(6, 8, 20, 4),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(Icons.close_rounded, color: AppColors.inkFaint, size: 28),
                    ),
                    Expanded(
                      child: ProgressTrack(value: c.index.value / c.cards.length, color: AppColors.plum, height: 16),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${c.index.value + 1}/${c.cards.length}',
                      style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: GestureDetector(
                    onTap: c.flip,
                    child: _FlipCard(
                      key: ValueKey('card_${c.index.value}'),
                      flipped: flipped,
                      front: _Front(word: w),
                      back: _Back(word: w),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: flipped
                    ? Row(
                        children: [
                          for (final (r, label, style) in [
                            (SrsRating.again, 'rate_again'.tr, ChunkyStyle.danger),
                            (SrsRating.hard, 'rate_hard'.tr, ChunkyStyle.sun),
                            (SrsRating.good, 'rate_good'.tr, ChunkyStyle.success),
                            (SrsRating.easy, 'rate_easy'.tr, ChunkyStyle.primary),
                          ])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: ChunkyButton(label: label, style: style, onPressed: () => c.rate(r), height: 52, padding: 6),
                              ),
                            ),
                        ],
                      )
                    : ChunkyButton(label: 'show_answer'.tr, style: ChunkyStyle.plum, icon: Icons.flip_rounded, onPressed: c.flip),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _FlipCard extends StatelessWidget {
  const _FlipCard({super.key, required this.flipped, required this.front, required this.back});
  final bool flipped;
  final Widget front;
  final Widget back;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: flipped ? 1 : 0),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeInOutCubic,
      builder: (_, v, _) {
        final showBack = v >= 0.5;
        final angle = v * pi;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppColors.line, width: 2),
              boxShadow: const [BoxShadow(color: AppColors.line, offset: Offset(0, 6))],
            ),
            child: showBack ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(pi), child: back) : front,
          ),
        );
      },
    );
  }
}

class _Front extends StatelessWidget {
  const _Front({required this.word});
  final Word word;

  @override
  Widget build(BuildContext context) {
    final n = word.chars.length;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          word.text,
          style: AppText.hanzi(n <= 2 ? 88 : (n == 3 ? 68 : 52), weight: FontWeight.w600),
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.touch_app_rounded, color: AppColors.inkFaint, size: 18),
            const SizedBox(width: 6),
            Text(
              'tap_to_flip'.tr,
              style: const TextStyle(color: AppColors.inkFaint, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.word});
  final Word word;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ArtView(art: word.art, text: word.text, size: 130),
          const SizedBox(height: 12),
          Text(
            word.text,
            style: AppText.hanzi(48, weight: FontWeight.w600),
            textDirection: TextDirection.ltr,
          ),
          PinyinText(word.syllables, size: 22),
          const SizedBox(height: 4),
          Text(word.meaning.meaning, style: t.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          SpeakButton(text: word.text, size: 50),
          if (word.example != null) ...[
            const SizedBox(height: 14),
            RubyText(tokens: word.example!.tokens, hanziSize: 18),
            Text(word.example!.meaning.meaning, style: t.bodyMedium, textAlign: TextAlign.center),
          ],
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.controller});
  final FlashcardsController controller;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Spacer(),
          const Mascot(mood: 'cheer', size: 140),
          const SizedBox(height: 12),
          Text('review_done'.tr, style: t.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'review_done_body'.trParams({'ok': '${controller.remembered.value}', 'again': '${controller.forgotten.value}'}),
            style: t.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TagChip('+${controller.xp} XP', color: AppColors.sunLight, textColor: AppColors.earthDark, icon: Icons.bolt_rounded),
          const Spacer(),
          ChunkyButton(label: 'continue'.tr, onPressed: Get.back),
        ],
      ),
    );
  }
}

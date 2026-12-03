import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/srs_service.dart';
import '../../core/services/stroke_service.dart';
import '../../core/utils/pinyin.dart';
import '../../core/widgets/common.dart';
import '../home/home_view.dart';

class ReviewController extends GetxController {
  SrsService get srs => SrsService.to;
  ProgressService get progress => ProgressService.to;

  /// Learned words that exist in the content (most recent lessons included).
  List<Word> learnedWords() => [for (final text in progress.learned) ?ContentService.to.wordByText(text)];

  void startFlashcards() {
    if (srs.cards.isEmpty) {
      AppToast.show('review_empty_title'.tr);
      return;
    }
    if (srs.dueCount > 0) {
      Get.toNamed(Routes.flashcards, arguments: const FlashcardArgs());
    } else {
      final keys = srs.cards.keys.toList()..shuffle();
      Get.toNamed(
        Routes.flashcards,
        arguments: FlashcardArgs(keys: keys.take(15).toList(), title: 'extra_review'.tr),
      );
    }
  }

  void drill(DrillKind kind, String title) {
    final words = learnedWords();
    if (words.length < 4) {
      AppToast.show('need_more_words'.tr);
      return;
    }
    // Weakest first: words with the most lapses / shortest intervals.
    words.sort((a, b) {
      final ca = srs.cards[a.text], cb = srs.cards[b.text];
      return (ca?.interval ?? 0).compareTo(cb?.interval ?? 0);
    });
    final pool = words.take(16).toList()..shuffle();
    Get.toNamed(
      Routes.lesson,
      arguments: LessonArgs.practice(pool.take(10).toList(), drill: kind, title: title),
    );
  }

  void writing() {
    final chars = <String>{
      for (final w in learnedWords())
        for (final c in w.chars)
          if (TextNorm.hasHan(c) && StrokeService.to.has(c)) c,
    }.toList()..shuffle();
    if (chars.isEmpty) {
      AppToast.show('need_more_words'.tr);
      return;
    }
    Get.toNamed(Routes.writing, arguments: WritingArgs(chars.take(5).toList()));
  }

  void goLearn() => Get.find<HomeController>().go(0);
}

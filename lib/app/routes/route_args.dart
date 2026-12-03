import '../../core/models/content_models.dart';

/// Typed route arguments (passed with `Get.toNamed(route, arguments: ...)`).

enum LessonMode { lesson, practice }

/// What a practice session drills.
enum DrillKind { mixed, listening, tones, words }

class LessonArgs {
  const LessonArgs.lesson(String this.lessonId) : mode = LessonMode.lesson, words = const [], drill = DrillKind.mixed, title = null;

  const LessonArgs.practice(this.words, {this.drill = DrillKind.mixed, this.title}) : mode = LessonMode.practice, lessonId = null;

  final LessonMode mode;
  final String? lessonId;
  final List<Word> words;
  final DrillKind drill;
  final String? title;
}

/// Passed from the lesson to the result screen.
class LessonOutcome {
  const LessonOutcome({
    required this.title,
    required this.stars,
    required this.xp,
    required this.accuracy,
    required this.duration,
    required this.words,
    required this.isPractice,
    required this.streak,
    required this.streakExtended,
  });

  final String title;
  final int stars;
  final int xp;
  final double accuracy;
  final Duration duration;
  final List<Word> words;
  final bool isPractice;
  final int streak;
  final bool streakExtended;
}

enum CategoryKind { phrases, words }

class CategoryArgs {
  const CategoryArgs(this.kind, this.id);
  final CategoryKind kind;
  final String id;
}

class WritingArgs {
  const WritingArgs(this.chars, {this.title});
  final List<String> chars;
  final String? title;
}

class FlashcardArgs {
  /// [keys] are word texts; `null` reviews the cards that are due.
  const FlashcardArgs({this.keys, this.title});
  final List<String>? keys;
  final String? title;
}

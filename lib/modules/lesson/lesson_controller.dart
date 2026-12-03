import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/srs_service.dart';
import '../../core/services/stroke_service.dart';
import '../../core/services/tts_service.dart';
import 'exercises.dart';
import 'lesson_generator.dart';

class LessonBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.put(LessonController(args is LessonArgs ? args : const LessonArgs.practice([])));
  }
}

enum AnswerState { idle, correct, wrong }

class LessonController extends GetxController {
  LessonController(this.args);

  final LessonArgs args;
  final _random = Random();

  Lesson? lesson;
  final queue = <Exercise>[].obs;
  final index = 0.obs;
  final answer = AnswerState.idle.obs;
  final selected = RxnInt();
  final built = <int>[].obs;
  final finishing = false.obs;

  double _graded = 0;
  double _correct = 0;
  final _requeued = <Exercise>{};
  final _watch = Stopwatch();
  bool _wasActiveToday = false;

  Exercise? get current => index.value < queue.length ? queue[index.value] : null;

  double get progress {
    if (queue.isEmpty) return 0;
    final done = index.value + (answer.value == AnswerState.idle ? 0 : 1);
    return done / queue.length;
  }

  String get title => lesson?.title.ui ?? args.title ?? 'practice'.tr;

  @override
  void onInit() {
    super.onInit();
    final content = ContentService.to;
    final generator = LessonGenerator(
      pool: content.allWords,
      sentencePool: [...content.courseSentences, for (final c in content.phrases) ...c.items],
      hasPicture: (w) => switch (w.art.type) {
        ArtType.glyph => false,
        ArtType.illustration => content.hasIllustration(w.art.key),
        _ => true,
      },
      canWrite: StrokeService.to.has,
      audio: TtsService.to.voiceAvailable.value,
      tones: content.spec.hasTones,
      characters: content.spec.hasCharacters,
      random: _random,
    );
    if (args.mode == LessonMode.lesson && args.lessonId != null) {
      lesson = content.lessonById(args.lessonId!);
      final l = lesson;
      if (l != null) queue.assignAll(generator.forLesson(l, reviewMode: ProgressService.to.isCompleted(l.id)));
    } else {
      queue.assignAll(generator.practice(args.words, args.drill, known: ProgressService.to.learned.toSet()));
    }
    _wasActiveToday = ProgressService.to.activeToday;
    _watch.start();
    _preloadStrokes();
  }

  @override
  void onReady() {
    super.onReady();
    _enter();
  }

  void _preloadStrokes() {
    final chars = <String>{};
    for (final ex in queue) {
      switch (ex) {
        case IntroExercise(:final word):
          chars.addAll(word.chars);
        case WritingExercise(:final char):
          chars.add(char);
        default:
          break;
      }
    }
    StrokeService.to.loadAll(chars.where(StrokeService.to.has));
  }

  /// Auto-plays the prompt audio of the exercise on screen.
  void _enter() {
    final ex = current;
    if (ex == null) return;
    Future.delayed(const Duration(milliseconds: 420), () {
      if (isClosed || !identical(current, ex) || answer.value != AnswerState.idle) return;
      switch (ex) {
        case IntroExercise(:final word):
          TtsService.to.speak(word.text);
        case WordChoiceExercise(:final kind, :final word) when kind != ChoiceKind.hanzi:
          TtsService.to.speak(word.text);
        case ToneExercise(:final word):
          TtsService.to.speak(word.text);
        case SentenceChoiceExercise(:final sentence, :final audioOnly) when audioOnly:
          TtsService.to.speak(sentence.text);
        default:
          break;
      }
    });
  }

  bool get canCheck {
    if (answer.value != AnswerState.idle) return false;
    return switch (current) {
      WordChoiceExercise() || ToneExercise() || SentenceChoiceExercise() => selected.value != null,
      BuildSentenceExercise() => built.isNotEmpty,
      _ => false,
    };
  }

  void select(int i) {
    if (answer.value != AnswerState.idle) return;
    selected.value = i;
  }

  void toggleTile(int tile) {
    if (answer.value != AnswerState.idle) return;
    if (built.contains(tile)) {
      built.remove(tile);
    } else {
      built.add(tile);
      final ex = current;
      if (ex is BuildSentenceExercise) TtsService.to.speak(ex.tiles[tile].text);
    }
  }

  void check() {
    final ex = current;
    if (ex == null || !canCheck) return;
    final ok = switch (ex) {
      WordChoiceExercise() => selected.value == ex.answer,
      ToneExercise() => selected.value != null && selected.value! + 1 == ex.tone,
      SentenceChoiceExercise() => selected.value == ex.answer,
      BuildSentenceExercise() => listEquals(built.map((i) => ex.tiles[i].text).toList(), ex.answer),
      _ => true,
    };
    _grade(ex, ok ? 1 : 0);
    switch (ex) {
      case WordChoiceExercise(:final word):
        TtsService.to.speak(word.text);
      case ToneExercise(:final word):
        TtsService.to.speak(word.text);
      case BuildSentenceExercise(:final sentence):
        TtsService.to.speak(sentence.text);
      case SentenceChoiceExercise(:final sentence):
        TtsService.to.speak(sentence.text);
      default:
        break;
    }
  }

  /// Match exercises grade themselves: full marks without mistakes, partial otherwise.
  void completeMatch(int mistakes) {
    final ex = current;
    if (ex is! MatchExercise || answer.value != AnswerState.idle) return;
    final score = mistakes == 0 ? 1.0 : max(0.4, 1 - mistakes * 0.2);
    _grade(ex, score, requeue: false, forceCorrect: true);
  }

  void completeWriting(String char, int mistakes) {
    final ex = current;
    if (ex is! WritingExercise || answer.value != AnswerState.idle) return;
    ProgressService.to.markWritten(char);
    TtsService.to.speak(char);
    HapticFeedback.lightImpact();
    answer.value = AnswerState.correct;
  }

  void _grade(Exercise ex, double score, {bool requeue = true, bool forceCorrect = false}) {
    final ok = score >= 1 || forceCorrect;
    if (ex.graded) {
      _graded += 1;
      _correct += score;
    }
    if (ok) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
      if (requeue && !_requeued.contains(ex)) {
        final copy = ex.retry(_random);
        _requeued
          ..add(ex)
          ..add(copy);
        queue.add(copy);
      }
    }
    answer.value = ok ? AnswerState.correct : AnswerState.wrong;
  }

  void next() {
    if (finishing.value) return;
    if (index.value + 1 >= queue.length) {
      _finish();
      return;
    }
    TtsService.to.stop();
    selected.value = null;
    built.clear();
    answer.value = AnswerState.idle;
    index.value++;
    _enter();
  }

  /// Skips an ungraded step (e.g. writing when the learner can't draw right now).
  void skip() {
    final ex = current;
    if (ex == null || ex.graded) return;
    next();
  }

  Future<void> _finish() async {
    finishing.value = true;
    _watch.stop();
    TtsService.to.stop();
    final progress = ProgressService.to;
    final accuracy = _graded == 0 ? 1.0 : (_correct / _graded).clamp(0.0, 1.0);
    final stars = accuracy >= 0.9 ? 3 : (accuracy >= 0.7 ? 2 : 1);
    final l = lesson;
    final isPractice = args.mode == LessonMode.practice || l == null;
    final words = l?.words ?? args.words;

    int xp;
    if (l != null && !isPractice) {
      xp = 10 + 5 * stars;
      if (progress.isCompleted(l.id)) xp = (xp / 2).round();
      await progress.completeLesson(l, stars: stars, xp: xp);
    } else {
      xp = (5 + _correct).round().clamp(5, 20);
      await progress.addXp(xp);
      if (args.drill == DrillKind.words) await progress.markLearned(words.map((w) => w.text));
    }
    await SrsService.to.addAll(words.map((w) => w.text));

    Get.offNamed(
      Routes.lessonResult,
      arguments: LessonOutcome(
        title: title,
        stars: stars,
        xp: xp,
        accuracy: accuracy,
        duration: _watch.elapsed,
        words: words,
        isPractice: isPractice,
        streak: progress.streak.value,
        streakExtended: !_wasActiveToday && progress.activeToday,
      ),
    );
  }

  Future<void> requestExit() async {
    if (finishing.value) return;
    final quit = await Get.dialog<bool>(
      AlertDialog(
        title: Text('quit_title'.tr),
        content: Text('quit_body'.tr),
        actions: [
          TextButton(onPressed: () => Get.back(result: true), child: Text('quit'.tr)),
          FilledButton(onPressed: () => Get.back(result: false), child: Text('keep_learning'.tr)),
        ],
      ),
    );
    if (quit == true) {
      TtsService.to.stop();
      Get.back();
    }
  }
}

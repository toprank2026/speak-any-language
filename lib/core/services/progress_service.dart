import 'dart:math';

import 'package:get/get.dart';

import '../models/content_models.dart';
import '../utils/day.dart';
import 'content_service.dart';
import 'settings_service.dart';
import 'storage_service.dart';

/// XP, streaks, lesson stars, learned words and written characters — per target language.
class ProgressService extends GetxService {
  ProgressService(this._storage);
  static ProgressService get to => Get.find();

  final StorageService _storage;
  String _lang = 'zh';
  String? _lastDay;

  final RxMap<String, int> lessonStars = <String, int>{}.obs;
  final RxInt xpTotal = 0.obs;
  final RxMap<String, int> xpByDay = <String, int>{}.obs;
  final RxInt streak = 0.obs;
  final RxInt bestStreak = 0.obs;
  final RxSet<String> learned = <String>{}.obs;
  final RxSet<String> written = <String>{}.obs;

  String get _key => 'progress.$_lang';

  ProgressService init(String lang) {
    load(lang);
    return this;
  }

  void load(String lang) {
    _lang = lang;
    final j = _storage.getJson(_key) ?? const {};
    lessonStars.assignAll(Map<String, int>.from((j['stars'] as Map?) ?? const {}));
    xpTotal.value = (j['xp'] as num?)?.toInt() ?? 0;
    xpByDay.assignAll(Map<String, int>.from((j['days'] as Map?) ?? const {}));
    streak.value = (j['streak'] as num?)?.toInt() ?? 0;
    bestStreak.value = (j['best'] as num?)?.toInt() ?? 0;
    _lastDay = j['last'] as String?;
    learned.assignAll(((j['learned'] as List?) ?? const []).cast<String>());
    written.assignAll(((j['written'] as List?) ?? const []).cast<String>());
    if (_lastDay != null && _lastDay != Day.todayKey && _lastDay != Day.keyDaysAgo(1)) streak.value = 0;
  }

  Future<void> _save() => _storage.setJson(_key, {
    'stars': lessonStars,
    'xp': xpTotal.value,
    'days': xpByDay,
    'streak': streak.value,
    'best': bestStreak.value,
    'last': _lastDay,
    'learned': learned.toList(),
    'written': written.toList(),
  });

  // ---- XP & streak -----------------------------------------------------------
  int get todayXp => xpByDay[Day.todayKey] ?? 0;
  double get dailyProgress => (todayXp / SettingsService.to.dailyGoal.value).clamp(0, 1).toDouble();
  bool get activeToday => _lastDay == Day.todayKey;

  /// XP for each of the last [n] days, oldest first.
  List<int> lastDays(int n) => [for (var i = n - 1; i >= 0; i--) xpByDay[Day.keyDaysAgo(i)] ?? 0];

  Future<void> addXp(int xp) async {
    if (xp <= 0) return;
    final today = Day.todayKey;
    xpByDay[today] = (xpByDay[today] ?? 0) + xp;
    xpTotal.value += xp;
    if (_lastDay != today) {
      streak.value = _lastDay == Day.keyDaysAgo(1) ? streak.value + 1 : 1;
      bestStreak.value = max(bestStreak.value, streak.value);
      _lastDay = today;
    }
    await _save();
  }

  // ---- lessons ---------------------------------------------------------------
  bool isCompleted(String lessonId) => lessonStars.containsKey(lessonId);
  int starsOf(String lessonId) => lessonStars[lessonId] ?? 0;
  int get lessonsCompleted => lessonStars.length;

  bool isUnlocked(Lesson lesson) {
    if (isCompleted(lesson.id) || lesson.order == 0) return true;
    final start = SettingsService.to.startLevel.value;
    if (lesson.level.index < start) return true;
    if (lesson.level.index == start && lesson.unit.order == lesson.level.units.first.order && lesson.indexInUnit == 0) return true;
    final lessons = ContentService.to.lessons;
    return lesson.order > 0 && isCompleted(lessons[lesson.order - 1].id);
  }

  /// The lesson the learner should do next: the first open lesson from the placement level on
  /// (earlier levels stay open for practice), then anything left before it.
  Lesson? get currentLesson {
    final start = SettingsService.to.startLevel.value;
    final lessons = ContentService.to.lessons;
    for (final l in lessons) {
      if (l.level.index >= start && !isCompleted(l.id) && isUnlocked(l)) return l;
    }
    for (final l in lessons) {
      if (!isCompleted(l.id) && isUnlocked(l)) return l;
    }
    return null;
  }

  Future<void> completeLesson(Lesson lesson, {required int stars, required int xp}) async {
    lessonStars[lesson.id] = max(stars, starsOf(lesson.id));
    learned.addAll(lesson.words.map((w) => w.text));
    await addXp(xp);
  }

  Future<void> markLearned(Iterable<String> texts) async {
    learned.addAll(texts);
    await _save();
  }

  Future<void> markWritten(String char) async {
    written.add(char);
    await _save();
  }

  Future<void> reset() async {
    lessonStars.clear();
    xpTotal.value = 0;
    xpByDay.clear();
    streak.value = 0;
    bestStreak.value = 0;
    _lastDay = null;
    learned.clear();
    written.clear();
    await _storage.remove(_key);
  }
}

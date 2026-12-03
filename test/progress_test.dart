import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speak_any_language/core/services/content_service.dart';
import 'package:speak_any_language/core/services/progress_service.dart';
import 'package:speak_any_language/core/services/settings_service.dart';
import 'package:speak_any_language/core/services/storage_service.dart';

/// Unlocking and placement against the real bundled course.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ContentService content;
  late SettingsService settings;
  late ProgressService progress;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Get.reset();
    final storage = Get.put(await StorageService().init());
    settings = Get.put(SettingsService(storage).init());
    content = Get.put(await ContentService(const AssetContentSource()).init('zh'));
    progress = Get.put(ProgressService(storage).init('zh'));
  });

  test('a new learner starts at lesson 1; the next unlocks after completing it', () async {
    final lessons = content.lessons;
    expect(progress.currentLesson, lessons.first);
    expect(progress.isUnlocked(lessons[1]), isFalse);

    await progress.completeLesson(lessons.first, stars: 3, xp: 25);
    expect(progress.isUnlocked(lessons[1]), isTrue);
    expect(progress.currentLesson, lessons[1]);
    expect(progress.todayXp, 25);
    expect(progress.streak.value, 1);
    expect(progress.learned, containsAll(lessons.first.words.map((w) => w.text)));
  });

  test('replaying keeps the best stars', () async {
    final l = content.lessons.first;
    await progress.completeLesson(l, stars: 3, xp: 25);
    await progress.completeLesson(l, stars: 1, xp: 8);
    expect(progress.starsOf(l.id), 3);
  });

  test('placement starts at the chosen level and keeps earlier levels open', () async {
    await settings.setStartLevel(1);
    final level = content.levels[1];
    expect(progress.currentLesson, level.lessons.first);
    expect(progress.isUnlocked(content.lessons.first), isTrue);
    expect(progress.isUnlocked(level.lessons[1]), isFalse);
  });

  test('progress is stored per course', () async {
    await progress.completeLesson(content.lessons.first, stars: 2, xp: 20);
    progress.load('en');
    expect(progress.lessonsCompleted, 0);
    progress.load('zh');
    expect(progress.lessonsCompleted, 1);
  });
}

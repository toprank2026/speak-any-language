import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/languages/language_registry.dart';
import '../../core/services/content_service.dart';
import '../../core/services/favorites_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/srs_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/common.dart';

class ProfileController extends GetxController {
  SettingsService get settings => SettingsService.to;
  ProgressService get progress => ProgressService.to;

  /// The level the learner is working on (by the next lesson).
  String get levelTitle {
    final l = progress.currentLesson ?? (ContentService.to.lessons.isEmpty ? null : ContentService.to.lessons.last);
    return l?.level.title.ui ?? '';
  }

  Future<void> pickUiLanguage() => _sheet('interface_language'.tr, [
    for (final l in UiLanguages.all) _Choice(l.nativeName, l.englishName, settings.uiLang.value == l.code, () => settings.setUiLang(l.code)),
  ]);

  Future<void> pickCourse() => _sheet('course'.tr, [
    for (final l in LanguageRegistry.targets)
      _Choice(
        l.nameKey.tr,
        l.available ? l.nativeName : '${l.nativeName} · ${'soon'.tr}',
        settings.targetLang.value == l.code,
        l.available ? () => _switchCourse(l.code) : null,
      ),
  ]);

  Future<void> pickGoal() => _sheet('daily_goal'.tr, [
    for (final (i, xp) in SettingsService.dailyGoals.indexed)
      _Choice(
        ['goal_casual', 'goal_regular', 'goal_serious', 'goal_intense'][i].tr,
        'xp_per_day'.trParams({'n': '$xp'}),
        settings.dailyGoal.value == xp,
        () => settings.setDailyGoal(xp),
      ),
  ]);

  Future<void> _switchCourse(String code) async {
    if (code == settings.targetLang.value) return;
    await settings.setTargetLang(code);
    await ContentService.to.load(code);
    progress.load(code);
    SrsService.to.load(code);
    FavoritesService.to.init(code);
    await TtsService.to.setLanguage(settings.target.ttsLocale);
  }

  Future<void> resetProgress() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('reset_title'.tr),
        content: Text('reset_body'.tr),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: Text('cancel'.tr)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () => Get.back(result: true),
            child: Text('reset'.tr),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await progress.reset();
    await SrsService.to.reset();
    await FavoritesService.to.reset();
    AppToast.show('reset_done'.tr, kind: ToastKind.success);
  }

  /// A short greeting in the course language (TTS always speaks the target language).
  static const _voiceSamples = {'zh': '你好！我们一起学习中文吧。'};

  void testVoice() => TtsService.to.speak(_voiceSamples[settings.targetLang.value] ?? settings.target.nativeName);

  Future<void> _sheet(String title, List<_Choice> choices) => showModalBottomSheet<void>(
    context: Get.context!,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            for (final c in choices)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  enabled: c.onTap != null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: c.selected ? AppColors.sky : AppColors.line, width: 2),
                  ),
                  tileColor: c.selected ? AppColors.skyLight : Colors.white,
                  title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(c.subtitle),
                  trailing: c.selected ? const Icon(Icons.check_circle_rounded, color: AppColors.sky) : null,
                  onTap: c.onTap == null
                      ? null
                      : () {
                          Navigator.of(ctx).pop();
                          c.onTap!();
                        },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Choice {
  const _Choice(this.title, this.subtitle, this.selected, this.onTap);
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;
}

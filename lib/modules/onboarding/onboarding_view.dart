import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/theme/app_colors.dart';
import '../../core/languages/language_registry.dart';
import '../../core/services/content_service.dart';
import '../../core/services/settings_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/landscape.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(OnboardingController());
  }
}

class OnboardingController extends GetxController {
  static const pageCount = 5;
  final pageController = PageController();
  final page = 0.obs;
  final target = 'zh'.obs;
  final level = 0.obs;
  final goal = 50.obs;

  SettingsService get settings => SettingsService.to;

  void next() {
    if (page.value < pageCount - 1) {
      page.value++;
      pageController.animateToPage(page.value, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    } else {
      finish();
    }
  }

  void back() {
    if (page.value == 0) return;
    page.value--;
    pageController.animateToPage(page.value, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  Future<void> finish() async {
    await settings.setTargetLang(target.value);
    if (ContentService.to.spec.code != target.value) await ContentService.to.load(target.value);
    await TtsService.to.setLanguage(settings.target.ttsLocale);
    await settings.setStartLevel(level.value);
    await settings.setDailyGoal(goal.value);
    await settings.completeOnboarding();
    Get.offAllNamed(Routes.home);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Obx(
              () => Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: controller.page.value == 0 ? null : controller.back,
                      icon: Icon(Icons.arrow_back_rounded, color: controller.page.value == 0 ? Colors.transparent : AppColors.inkSoft),
                    ),
                    Expanded(
                      child: ProgressTrack(value: (controller.page.value + 1) / OnboardingController.pageCount, color: AppColors.sky),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: controller.pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: const [_Welcome(), _UiLanguagePage(), _TargetPage(), _LevelPage(), _GoalPage()],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Obx(
                () => ChunkyButton(
                  label: controller.page.value == 0
                      ? 'get_started'.tr
                      : (controller.page.value == OnboardingController.pageCount - 1 ? 'start_learning'.tr : 'continue'.tr),
                  onPressed: controller.next,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: CustomPaint(
                painter: LandscapePainter(hillHeight: 0.34, mirrored: Directionality.of(context) == TextDirection.rtl),
                child: const Center(child: Mascot(mood: 'cheer', size: 170)),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              Text('welcome_title'.tr, style: t.headlineMedium, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              Text(
                'welcome_body'.tr,
                style: t.bodyLarge?.copyWith(color: AppColors.inkSoft),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.title, required this.mood, required this.children, this.subtitle});
  final String title;
  final String? subtitle;
  final String mood;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      children: [
        Row(
          children: [
            Mascot(mood: mood, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleLarge),
                    if (subtitle != null) Text(subtitle!, style: t.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ...children,
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.selected, required this.onTap, required this.title, this.subtitle, this.leading, this.trailing, this.enabled = true});
  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: PressableTile(
          onTap: enabled ? onTap : null,
          color: selected ? AppColors.skyLight : Colors.white,
          borderColor: selected ? AppColors.sky : AppColors.line,
          edgeColor: selected ? AppColors.skyDark : AppColors.line,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 14)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.titleMedium),
                    if (subtitle != null) Text(subtitle!, style: t.bodySmall),
                  ],
                ),
              ),
              ?trailing,
              if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.sky),
            ],
          ),
        ),
      ),
    );
  }
}

class _UiLanguagePage extends StatelessWidget {
  const _UiLanguagePage();

  @override
  Widget build(BuildContext context) {
    final s = SettingsService.to;
    return Obx(
      () => _Question(
        title: 'q_ui_language'.tr,
        subtitle: 'q_ui_language_sub'.tr,
        mood: 'happy',
        children: [
          for (final l in UiLanguages.all)
            _Option(
              selected: s.uiLang.value == l.code,
              onTap: () => s.setUiLang(l.code),
              title: l.nativeName,
              subtitle: l.englishName,
              leading: LanguageBadge(
                text: l.code == 'zh' ? '中' : (l.code == 'ar' ? 'ع' : 'En'),
                color: AppColors.token(l.code == 'ar' ? 'grass' : (l.code == 'zh' ? 'coral' : 'sky')),
              ),
            ),
        ],
      ),
    );
  }
}

class _TargetPage extends GetView<OnboardingController> {
  const _TargetPage();

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => _Question(
        title: 'q_target'.tr,
        subtitle: 'q_target_sub'.tr,
        mood: 'wow',
        children: [
          for (final l in LanguageRegistry.targets)
            _Option(
              selected: controller.target.value == l.code,
              enabled: l.available,
              onTap: () => controller.target.value = l.code,
              title: l.nameKey.tr,
              subtitle: l.nativeName,
              leading: LanguageBadge(text: l.badge, color: AppColors.token(l.colorToken)),
              trailing: l.available ? null : TagChip('soon'.tr, color: AppColors.sunLight, textColor: AppColors.earthDark),
            ),
        ],
      ),
    );
  }
}

class _LevelPage extends GetView<OnboardingController> {
  const _LevelPage();

  @override
  Widget build(BuildContext context) {
    final options = [
      ('level_new', 'level_new_sub', Icons.eco_rounded, AppColors.grass),
      ('level_some', 'level_some_sub', Icons.local_florist_rounded, AppColors.flame),
      ('level_conv', 'level_conv_sub', Icons.park_rounded, AppColors.plum),
    ];
    return Obx(
      () => _Question(
        title: 'q_level'.tr,
        mood: 'think',
        children: [
          for (final (i, o) in options.indexed)
            _Option(
              selected: controller.level.value == i,
              onTap: () => controller.level.value = i,
              title: o.$1.tr,
              subtitle: o.$2.tr,
              leading: CircleAvatar(
                radius: 20,
                backgroundColor: o.$4.withValues(alpha: 0.15),
                child: Icon(o.$3, color: o.$4),
              ),
            ),
        ],
      ),
    );
  }
}

class _GoalPage extends GetView<OnboardingController> {
  const _GoalPage();

  @override
  Widget build(BuildContext context) {
    const names = ['goal_casual', 'goal_regular', 'goal_serious', 'goal_intense'];
    return Obx(
      () => _Question(
        title: 'q_goal'.tr,
        subtitle: 'q_goal_sub'.tr,
        mood: 'cheer',
        children: [
          for (final (i, xp) in SettingsService.dailyGoals.indexed)
            _Option(
              selected: controller.goal.value == xp,
              onTap: () => controller.goal.value = xp,
              title: names[i].tr,
              trailing: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: Text(
                  'xp_per_day'.trParams({'n': '$xp'}),
                  style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                ),
              ),
              leading: Icon(Icons.local_fire_department_rounded, color: [AppColors.sun, AppColors.flame, AppColors.coral, AppColors.plum][i], size: 30),
            ),
        ],
      ),
    );
  }
}

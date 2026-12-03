import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/languages/language_registry.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/ruby_text.dart';
import 'profile_controller.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Obx(() {
        final s = controller.settings;
        final p = controller.progress;
        // reactive reads
        final streak = p.streak.value;
        final best = p.bestStreak.value;
        final xp = p.xpTotal.value;
        final learned = p.learned.length;
        final written = p.written.length;
        final lessons = p.lessonStars.length;
        p.xpByDay.length;
        final week = p.lastDays(7);
        final goal = s.dailyGoal.value;
        final target = s.target;
        final ui = UiLanguages.all.firstWhere((l) => l.code == s.uiLang.value, orElse: () => UiLanguages.all.first);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Row(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.skyLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.sky, width: 3),
                  ),
                  child: const Mascot(mood: 'happy', size: 70),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('learner'.tr, style: t.headlineSmall),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          LanguageBadge(text: target.badge, color: AppColors.token(target.colorToken), size: 24),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'learning_lang'.trParams({'lang': target.nameKey.tr}),
                              style: t.bodyMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (controller.levelTitle.isNotEmpty) TagChip(controller.levelTitle, icon: Icons.flag_rounded),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.98,
              children: [
                _Stat(icon: Icons.local_fire_department_rounded, color: AppColors.flame, value: '$streak', label: 'day_streak'.tr),
                _Stat(icon: Icons.emoji_events_rounded, color: AppColors.sunDark, value: '$best', label: 'best_streak'.tr),
                _Stat(icon: Icons.bolt_rounded, color: AppColors.sun, value: '$xp', label: 'total_xp'.tr),
                _Stat(icon: Icons.menu_book_rounded, color: AppColors.sky, value: '$learned', label: 'words_learned'.tr),
                _Stat(icon: Icons.brush_rounded, color: AppColors.grass, value: '$written', label: 'chars_written'.tr),
                _Stat(icon: Icons.check_circle_rounded, color: AppColors.plum, value: '$lessons', label: 'lessons_done_short'.tr),
              ],
            ),
            const SizedBox(height: 16),
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('this_week'.tr, style: t.titleMedium)),
                      Text('xp_per_day'.trParams({'n': '$goal'}), style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _WeekChart(values: week, goal: goal),
                ],
              ),
            ),
            SectionHeader('settings'.tr, padding: const EdgeInsets.fromLTRB(4, 22, 4, 8)),
            _Group(
              children: [
                _Tile(
                  icon: Icons.translate_rounded,
                  color: AppColors.sky,
                  title: 'interface_language'.tr,
                  value: ui.nativeName,
                  onTap: controller.pickUiLanguage,
                ),
                _Tile(icon: Icons.school_rounded, color: AppColors.coral, title: 'course'.tr, value: target.nameKey.tr, onTap: controller.pickCourse),
                _Tile(
                  icon: Icons.flag_rounded,
                  color: AppColors.flame,
                  title: 'daily_goal'.tr,
                  value: 'xp_per_day'.trParams({'n': '$goal'}),
                  onTap: controller.pickGoal,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Group(
              children: [
                _SwitchTile(
                  icon: Icons.text_fields_rounded,
                  color: AppColors.teal,
                  title: 'show_pinyin'.tr,
                  subtitle: 'show_pinyin_sub'.tr,
                  value: s.showPinyin.value,
                  onChanged: s.setShowPinyin,
                ),
                _SwitchTile(
                  icon: Icons.palette_rounded,
                  color: AppColors.plum,
                  title: 'tone_colors'.tr,
                  subtitleWidget: PinyinText(const ['mā', 'má', 'mǎ', 'mà', 'ma'], joined: false, size: 13, toneColors: s.toneColors.value),
                  value: s.toneColors.value,
                  onChanged: s.setToneColors,
                ),
                Padding(
                  // Matches the list tiles above (16 before the icon, 16 between icon and title) in both directions.
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const _IconBox(icon: Icons.speed_rounded, color: AppColors.sunDark),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text('speech_speed'.tr, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          ),
                          TextButton.icon(onPressed: controller.testVoice, icon: const Icon(Icons.volume_up_rounded), label: Text('test_voice'.tr)),
                        ],
                      ),
                      Slider(
                        value: s.speechRate.value.clamp(0.2, 0.7),
                        min: 0.2,
                        max: 0.7,
                        divisions: 10,
                        label: '${(s.speechRate.value / 0.5 * 100).round()}%',
                        onChanged: (v) => s.speechRate.value = v,
                        onChangeEnd: s.setSpeechRate,
                      ),
                      if (!TtsService.to.voiceAvailable.value)
                        Container(
                          margin: const EdgeInsetsDirectional.only(end: 6, bottom: 6),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(color: AppColors.coralLight, borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              const Icon(Icons.info_rounded, color: AppColors.coralDark, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text('voice_missing'.tr, style: t.bodySmall?.copyWith(color: AppColors.coralDark)),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Group(
              children: [
                _Tile(
                  icon: Icons.description_rounded,
                  color: AppColors.inkSoft,
                  title: 'licenses'.tr,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Speak Any',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Padding(padding: EdgeInsets.all(8), child: Mascot(size: 64)),
                  ),
                ),
                _Tile(icon: Icons.delete_forever_rounded, color: AppColors.coral, title: 'reset_progress'.tr, onTap: controller.resetProgress, danger: true),
              ],
            ),
            const SizedBox(height: 18),
            Center(child: Text('Speak Any · 1.0.0', style: t.bodySmall)),
          ],
        );
      }),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.value, required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 2),
        FittedBox(
          child: Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink),
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.values, required this.goal});
  final List<int> values;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final top = max(goal, values.fold<int>(0, max)).toDouble();
    final now = DateTime.now();
    const height = 120.0;
    final empty = values.every((v) => v == 0);
    return SizedBox(
      height: height + 40,
      child: Stack(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        values[i] > 0 ? '${values[i]}' : '',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.inkSoft),
                      ),
                      const SizedBox(height: 2),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: values[i] / top),
                        duration: Duration(milliseconds: 500 + i * 60),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => Container(
                          width: 24,
                          height: max(6, height * v),
                          decoration: BoxDecoration(
                            color: values[i] >= goal ? AppColors.grass : (i == values.length - 1 ? AppColors.sky : AppColors.skyLight),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'wd_${now.subtract(Duration(days: values.length - 1 - i)).weekday}'.tr,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: i == values.length - 1 ? FontWeight.w800 : FontWeight.w600,
                            color: i == values.length - 1 ? AppColors.ink : AppColors.inkFaint,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (empty)
            Positioned.fill(
              bottom: 40,
              child: Center(
                child: Text(
                  'week_empty'.tr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.inkSoft),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) const Divider(indent: 60), children[i]],
      ],
    ),
  );
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
    child: Icon(icon, color: color, size: 20),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.color, required this.title, this.value, required this.onTap, this.danger = false});
  final IconData icon;
  final Color color;
  final String title;
  final String? value;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: _IconBox(icon: icon, color: color),
    title: Text(
      title,
      style: TextStyle(fontWeight: FontWeight.w700, color: danger ? AppColors.coralDark : AppColors.ink),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null)
          Text(
            value!,
            style: const TextStyle(color: AppColors.inkSoft, fontWeight: FontWeight.w600),
          ),
        const Icon(Icons.chevron_right_rounded, color: AppColors.inkFaint),
      ],
    ),
  );
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    this.subtitleWidget,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    value: value,
    onChanged: onChanged,
    secondary: _IconBox(icon: icon, color: color),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: subtitleWidget ?? (subtitle == null ? null : Text(subtitle!)),
  );
}

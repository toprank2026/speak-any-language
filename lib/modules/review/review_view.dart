import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../core/services/content_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import 'review_controller.dart';

class ReviewView extends GetView<ReviewController> {
  const ReviewView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: Obx(() {
        final srs = controller.srs;
        final total = srs.cards.length;
        final due = total == 0 ? 0 : srs.dueCount;
        final mastered = total == 0 ? 0 : srs.masteredCount;
        final learned = controller.progress.learned.length;
        final spec = ContentService.to.spec;
        final voice = TtsService.to.voiceAvailable.value;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('review_title'.tr, style: t.headlineMedium),
                  Text('review_sub'.tr, style: t.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (learned == 0 && total == 0)
              EmptyState(
                title: 'review_empty_title'.tr,
                message: 'review_empty_body'.tr,
                mood: 'sleepy',
                action: ChunkyButton(label: 'go_learn'.tr, onPressed: controller.goLearn, expand: false),
              )
            else ...[
              _DueCard(due: due, total: total, onStart: controller.startFlashcards),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(value: '$learned', label: 'words_learned'.tr, icon: Icons.menu_book_rounded, color: AppColors.sky),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(value: '$total', label: 'cards'.tr, icon: Icons.style_rounded, color: AppColors.plum),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(value: '$mastered', label: 'mastered'.tr, icon: Icons.workspace_premium_rounded, color: AppColors.sunDark),
                  ),
                ],
              ),
              SectionHeader('practice_drills'.tr, padding: const EdgeInsets.fromLTRB(4, 22, 4, 10)),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
                children: [
                  _DrillTile(
                    title: 'drill_mixed'.tr,
                    subtitle: 'drill_mixed_sub'.tr,
                    icon: Icons.bolt_rounded,
                    swatch: AppColors.token('sky'),
                    onTap: () => controller.drill(DrillKind.mixed, 'drill_mixed'.tr),
                  ),
                  if (voice)
                    _DrillTile(
                      title: 'drill_listening'.tr,
                      subtitle: 'drill_listening_sub'.tr,
                      icon: Icons.headphones_rounded,
                      swatch: AppColors.token('teal'),
                      onTap: () => controller.drill(DrillKind.listening, 'drill_listening'.tr),
                    ),
                  if (spec.hasTones)
                    _DrillTile(
                      title: 'drill_tones'.tr,
                      subtitle: 'drill_tones_sub'.tr,
                      icon: Icons.graphic_eq_rounded,
                      swatch: AppColors.token('coral'),
                      onTap: () => controller.drill(DrillKind.tones, 'drill_tones'.tr),
                    ),
                  if (spec.hasCharacters)
                    _DrillTile(
                      title: 'drill_writing'.tr,
                      subtitle: 'drill_writing_sub'.tr,
                      icon: Icons.draw_rounded,
                      swatch: AppColors.token('grass'),
                      onTap: controller.writing,
                    ),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }
}

class _DueCard extends StatelessWidget {
  const _DueCard({required this.due, required this.total, required this.onStart});
  final int due;
  final int total;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.plum,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: AppColors.plumDark, offset: Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Mascot(mood: due > 0 ? 'wow' : 'cheer', size: 76),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      due > 0 ? 'cards_due'.trParams({'n': '$due'}) : 'all_caught_up'.tr,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      due > 0 ? 'cards_due_sub'.tr : 'all_caught_up_sub'.tr,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13.5, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ChunkyButton(
            label: due > 0 ? 'start_review'.tr : 'review_anyway'.tr,
            icon: Icons.style_rounded,
            color: Colors.white,
            edgeColor: const Color(0xFFD9D2FF),
            textColor: AppColors.plumDark,
            onPressed: total == 0 ? null : onStart,
            height: 50,
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label, required this.icon, required this.color});
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    child: Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}

class _DrillTile extends StatelessWidget {
  const _DrillTile({required this.title, required this.subtitle, required this.icon, required this.swatch, required this.onTap});
  final String title;
  final String subtitle;
  final IconData icon;
  final Swatch3 swatch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return PressableTile(
      onTap: onTap,
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: swatch.light, borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: swatch.dark),
          ),
          const Spacer(),
          Text(
            title,
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(subtitle, style: t.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

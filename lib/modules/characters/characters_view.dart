import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/widgets/art_view.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/paged_views.dart';
import '../../core/widgets/ruby_text.dart';
import 'characters_controller.dart';

class CharactersView extends GetView<CharactersController> {
  const CharactersView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final content = ContentService.to;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        controller: controller.paginator.scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('draw_title'.tr, style: t.headlineMedium),
                  Text('draw_sub'.tr, style: t.bodyMedium),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Obx(() {
                final written = ProgressService.to.written.where((c) => content.pictogram(c) != null).length;
                final total = content.pictograms.length;
                return SoftCard(
                  color: AppColors.grassLight,
                  borderColor: AppColors.grass.withValues(alpha: 0.35),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const Mascot(mood: 'happy', size: 54),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('written_n'.trParams({'n': '$written', 'total': '$total'}), style: t.titleSmall),
                            const SizedBox(height: 6),
                            ProgressTrack(value: total == 0 ? 0 : written / total, color: AppColors.grass, height: 10),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      ChunkyButton(
                        label: 'write'.tr,
                        icon: Icons.draw_rounded,
                        style: ChunkyStyle.success,
                        expand: false,
                        height: 42,
                        onPressed: controller.writeSome,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: Obx(() {
                final selected = controller.group.value;
                return ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                  children: [
                    _FilterChip(label: 'all'.tr, selected: selected == null, color: AppColors.token('sky'), onTap: () => controller.setGroup(null)),
                    for (final g in content.pictogramGroups)
                      _FilterChip(label: g.title.ui, selected: selected == g.id, color: AppColors.token(g.color), onTap: () => controller.setGroup(g.id)),
                  ],
                );
              }),
            ),
          ),
          PagedSliverGrid<Pictogram>(
            paginator: controller.paginator,
            crossAxisCount: 2,
            childAspectRatio: 0.8,
            itemBuilder: (_, p, _) => _PictogramCard(pictogram: p, onTap: () => controller.open(p)),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.color, required this.onTap});
  final String label;
  final bool selected;
  final Swatch3 color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 8),
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.base : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color.base : AppColors.line, width: 2),
        ),
        child: Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w800, color: selected ? Colors.white : AppColors.inkSoft, fontSize: 13),
        ),
      ),
    ),
  );
}

class _PictogramCard extends StatelessWidget {
  const _PictogramCard({required this.pictogram, required this.onTap});
  final Pictogram pictogram;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = pictogram;
    final swatch = AppColors.token(p.color);
    final t = Theme.of(context).textTheme;
    return PressableTile(
      onTap: onTap,
      color: Colors.white,
      borderColor: AppColors.line,
      radius: 24,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: swatch.light, borderRadius: BorderRadius.circular(19)),
              child: LayoutBuilder(
                builder: (_, box) {
                  final s = min(box.maxWidth, box.maxHeight);
                  return Stack(
                    children: [
                      Center(
                        child: PictogramStage(char: p.char, illustration: p.illustration, size: s, colorToken: p.color, background: false),
                      ),
                      PositionedDirectional(
                        top: 6,
                        end: 6,
                        child: Obx(
                          () => ProgressService.to.written.contains(p.char)
                              ? const CircleAvatar(
                                  radius: 11,
                                  backgroundColor: AppColors.grass,
                                  child: Icon(Icons.check_rounded, size: 15, color: Colors.white),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(
              children: [
                Text(p.char, style: AppText.hanzi(22, weight: FontWeight.w700)),
                const SizedBox(width: 6),
                PinyinText([p.pinyin], size: 14),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    p.meaning.meaning,
                    style: t.bodySmall?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

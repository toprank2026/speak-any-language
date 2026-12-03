import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../core/services/content_service.dart';
import '../../core/services/favorites_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/icon_art.dart';
import 'phrasebook_controller.dart';

class PhrasebookView extends GetView<PhrasebookController> {
  const PhrasebookView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('phrasebook_title'.tr, style: t.headlineMedium),
                        Text('phrasebook_sub'.tr, style: t.bodyMedium),
                      ],
                    ),
                  ),
                  Obx(
                    () => Badge(
                      isLabelVisible: FavoritesService.to.ids.isNotEmpty,
                      label: Text('${FavoritesService.to.ids.length}'),
                      backgroundColor: AppColors.sunDark,
                      offset: const Offset(-4, 4),
                      child: IconButton.filledTonal(
                        onPressed: controller.openFavorites,
                        icon: const Icon(Icons.star_rounded, color: AppColors.sunDark),
                        tooltip: 'favorites'.tr,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: _SearchField(onTap: controller.openSearch),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Obx(
                () => _Segmented(
                  index: controller.segment.value,
                  labels: ['phrases'.tr, 'words'.tr],
                  icons: const [Icons.chat_rounded, Icons.category_rounded],
                  onChanged: (i) => controller.segment.value = i,
                ),
              ),
            ),
          ),
          Obx(() {
            final content = ContentService.to;
            content.version.value;
            final learned = ProgressService.to.learned.toSet();
            final words = controller.segment.value == 1;
            final cats = words
                ? [
                    for (final c in content.vocabulary)
                      _CatData(
                        c.id,
                        c.title.ui,
                        c.icon,
                        c.color,
                        'n_words'.trParams({'n': '${c.items.length}'}),
                        c.items.isEmpty ? 0 : c.items.where((w) => learned.contains(w.text)).length / c.items.length,
                      ),
                  ]
                : [
                    for (final c in content.phrases) _CatData(c.id, c.title.ui, c.icon, c.color, 'n_phrases'.trParams({'n': '${c.items.length}'}), null),
                  ];
            if (cats.isEmpty) {
              return SliverFillRemaining(hasScrollBody: false, child: EmptyState(title: 'empty_list'.tr));
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.98,
                ),
                itemCount: cats.length,
                itemBuilder: (_, i) =>
                    _CategoryCard(data: cats[i], onTap: () => controller.openCategory(words ? CategoryKind.words : CategoryKind.phrases, cats[i].id)),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CatData {
  const _CatData(this.id, this.title, this.icon, this.color, this.count, this.progress);
  final String id;
  final String title;
  final String icon;
  final String color;
  final String count;
  final double? progress;
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => PressableTile(
    onTap: onTap,
    radius: 18,
    depth: 3,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        const Icon(Icons.search_rounded, color: AppColors.inkFaint),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'search_hint'.tr,
            style: const TextStyle(color: AppColors.inkFaint, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.index, required this.labels, required this.icons, required this.onChanged});
  final int index;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: AppColors.line.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(18)),
    child: Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: i == index ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: i == index ? const [BoxShadow(color: AppColors.line, offset: Offset(0, 2))] : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[i], size: 18, color: i == index ? AppColors.flame : AppColors.inkFaint),
                    const SizedBox(width: 6),
                    Text(
                      labels[i],
                      style: TextStyle(fontWeight: FontWeight.w800, color: i == index ? AppColors.ink : AppColors.inkFaint),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.data, required this.onTap});
  final _CatData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final swatch = AppColors.token(data.color);
    final t = Theme.of(context).textTheme;
    return PressableTile(
      onTap: onTap,
      color: Colors.white,
      borderColor: AppColors.line,
      radius: 22,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: swatch.light, borderRadius: BorderRadius.circular(17)),
              padding: const EdgeInsets.all(10),
              child: LayoutBuilder(
                builder: (_, box) => Center(
                  child: IconArt(data.icon, size: box.maxHeight.clamp(24, 96), color: swatch.dark),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                if (data.progress != null)
                  Row(
                    children: [
                      Expanded(
                        child: ProgressTrack(value: data.progress!, color: swatch.base, height: 6),
                      ),
                      const SizedBox(width: 6),
                      Text(data.count, style: t.bodySmall),
                    ],
                  )
                else
                  Text(data.count, style: t.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

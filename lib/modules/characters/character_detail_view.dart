import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/models/content_models.dart';
import '../../core/services/content_service.dart';
import '../../core/services/stroke_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/art_view.dart';
import '../../core/widgets/audio_buttons.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_tiles.dart';
import '../../core/widgets/ruby_text.dart';

class CharacterDetailBinding extends Bindings {
  @override
  void dependencies() {
    final arg = Get.arguments;
    Get.put(CharacterDetailController(arg is String ? arg : ''));
  }
}

enum StageMode { picture, both, character }

class CharacterDetailController extends GetxController {
  CharacterDetailController(String char) : current = Rxn<Pictogram>(ContentService.to.pictogram(char));

  final Rxn<Pictogram> current;
  final mode = StageMode.both.obs;

  /// Bumped to replay the stroke animation.
  final replay = 0.obs;

  List<Pictogram> get all => ContentService.to.pictograms;
  int get index => current.value == null ? -1 : all.indexOf(current.value!);

  @override
  void onReady() {
    super.onReady();
    final p = current.value;
    if (p != null) TtsService.to.speak(p.char);
  }

  void show(Pictogram p) {
    current.value = p;
    mode.value = StageMode.both;
    replay.value = 0;
    TtsService.to.speak(p.char);
  }

  void showChar(String char) {
    final p = ContentService.to.pictogram(char);
    if (p != null) show(p);
  }

  void step(int delta) {
    if (all.isEmpty || index < 0) return;
    show(all[(index + delta) % all.length]);
  }

  void play() {
    if (mode.value == StageMode.picture) mode.value = StageMode.both;
    replay.value++;
  }

  void write() {
    final p = current.value;
    if (p == null || !StrokeService.to.has(p.char)) return;
    Get.toNamed(Routes.writing, arguments: WritingArgs([p.char], title: p.char));
  }
}

class CharacterDetailView extends GetView<CharacterDetailController> {
  const CharacterDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Obx(() {
      final p = controller.current.value;
      if (p == null) {
        return Scaffold(
          appBar: AppBar(),
          body: EmptyState(title: 'not_found'.tr, mood: 'sad'),
        );
      }
      final swatch = AppColors.token(p.color);
      final mode = controller.mode.value;
      final replay = controller.replay.value;
      final group = ContentService.to.pictogramGroup(p.group);
      return Scaffold(
        backgroundColor: AppColors.paper,
        appBar: AppBar(
          backgroundColor: swatch.light,
          title: Text(p.meaning.meaning),
          actions: [
            FavoriteButton(id: 'pic_${p.char}'),
            const SizedBox(width: 6),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              color: swatch.light,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
              child: Column(
                children: [
                  LayoutBuilder(
                    builder: (_, box) {
                      final size = min(box.maxWidth, 300.0);
                      return GestureDetector(
                        onTap: controller.play,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),
                            boxShadow: [BoxShadow(color: swatch.base.withValues(alpha: 0.45), offset: const Offset(0, 6))],
                          ),
                          child: PictogramStage(
                            key: ValueKey('${p.char}_$replay'),
                            char: p.char,
                            illustration: p.illustration,
                            size: size,
                            colorToken: p.color,
                            background: false,
                            pictureOpacity: mode == StageMode.character ? 0 : 1,
                            charOpacity: mode == StageMode.picture ? 0 : 1,
                            animate: replay > 0,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  _ModeToggle(mode: mode, swatch: swatch, onChanged: (m) => controller.mode.value = m),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Row(
                children: [
                  Text(p.char, style: AppText.hanzi(54, weight: FontWeight.w700)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PinyinText([p.pinyin], size: 26),
                        Text(p.meaning.meaning, style: t.titleLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
                        if (group != null) ...[
                          const SizedBox(height: 4),
                          TagChip(group.title.ui, color: AppColors.token(group.color).light, textColor: AppColors.token(group.color).dark),
                        ],
                      ],
                    ),
                  ),
                  SpeakButton(text: p.char, size: 50),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(onPressed: controller.play, icon: const Icon(Icons.replay_rounded), tooltip: 'play_strokes'.tr),
                ],
              ),
            ),
            if (!p.story.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                child: SoftCard(
                  color: AppColors.sunLight,
                  borderColor: AppColors.sun.withValues(alpha: 0.5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Mascot(mood: 'wow', size: 52),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('story'.tr, style: t.titleSmall?.copyWith(color: AppColors.earthDark)),
                            const SizedBox(height: 4),
                            Text(p.story.ui, style: t.bodyLarge),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (p.components.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text('made_of'.tr, style: t.titleMedium),
              ),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final c in p.components)
                      if (ContentService.to.pictogram(c) case final cp?)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: PressableTile(
                            onTap: () => controller.show(cp),
                            radius: 18,
                            padding: const EdgeInsets.all(6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PictogramStage(char: cp.char, illustration: cp.illustration, size: 64, colorToken: cp.color, radius: 14),
                                const SizedBox(width: 8),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(cp.char, style: AppText.hanzi(22, weight: FontWeight.w700)),
                                    Text(cp.meaning.meaning, style: t.bodySmall),
                                  ],
                                ),
                                const SizedBox(width: 6),
                              ],
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: Chip(label: Text(c, style: AppText.hanzi(22))),
                        ),
                  ],
                ),
              ),
            ],
            if (p.compounds.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Text('compounds'.tr, style: t.titleMedium),
              ),
              for (final w in p.compounds)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: WordTile(word: w, showArt: w.art.type != ArtType.glyph),
                ),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: ChunkyButton(
                label: 'write_it'.tr,
                icon: Icons.draw_rounded,
                style: ChunkyStyle.success,
                onPressed: StrokeService.to.has(p.char) ? controller.write : null,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              child: Row(
                children: [
                  Expanded(
                    child: ChunkyButton(
                      label: 'previous'.tr,
                      icon: Icons.chevron_left_rounded,
                      style: ChunkyStyle.neutral,
                      onPressed: () => controller.step(-1),
                      height: 46,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChunkyButton(
                      label: 'next'.tr,
                      icon: Icons.chevron_right_rounded,
                      style: ChunkyStyle.neutral,
                      onPressed: () => controller.step(1),
                      height: 46,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.mode, required this.swatch, required this.onChanged});
  final StageMode mode;
  final Swatch3 swatch;
  final ValueChanged<StageMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      (StageMode.picture, 'mode_picture'.tr, Icons.image_rounded),
      (StageMode.both, 'mode_both'.tr, Icons.layers_rounded),
      (StageMode.character, 'mode_character'.tr, Icons.text_fields_rounded),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          for (final (m, label, icon) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(m),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(color: mode == m ? swatch.base : Colors.transparent, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 17, color: mode == m ? Colors.white : AppColors.inkSoft),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: mode == m ? Colors.white : AppColors.inkSoft),
                        ),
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
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../core/hanzi/stroke_data.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/stroke_service.dart';
import '../../core/services/tts_service.dart';
import '../../core/widgets/audio_buttons.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/hanzi_view.dart';
import '../../core/widgets/ruby_text.dart';
import '../../core/widgets/writing_board.dart';

class WritingBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.put(WritingController(args is WritingArgs ? args : const WritingArgs([])));
  }
}

class WritingController extends GetxController {
  WritingController(WritingArgs args) : chars = args.chars.where(StrokeService.to.has).toList();

  final List<String> chars;
  final index = 0.obs;
  final data = Rxn<StrokeData>();
  final loading = true.obs;
  final done = false.obs;
  final showOutline = true.obs;
  final strokeIndex = 0.obs;
  final mistakes = 0.obs;
  GlobalKey<WritingBoardState> boardKey = GlobalKey<WritingBoardState>();

  String get char => chars[index.value];

  /// Pinyin and meaning for the current character, from the building blocks or the dictionary.
  (String, String) get info {
    final p = ContentService.to.pictogram(char);
    if (p != null) return (p.pinyin, p.meaning.meaning);
    final w = ContentService.to.wordByText(char);
    if (w != null) return (w.pinyinRaw, w.meaning.meaning);
    return ('', '');
  }

  @override
  void onInit() {
    super.onInit();
    if (chars.isNotEmpty) _load();
  }

  Future<void> _load() async {
    loading.value = true;
    done.value = false;
    strokeIndex.value = 0;
    mistakes.value = 0;
    boardKey = GlobalKey<WritingBoardState>();
    data.value = await StrokeService.to.load(char);
    loading.value = false;
    TtsService.to.speak(char);
  }

  void onStroke(int i, bool ok) {
    if (ok) {
      strokeIndex.value = i + 1;
    } else {
      mistakes.value++;
    }
  }

  Future<void> onComplete(int m) async {
    done.value = true;
    TtsService.to.speak(char);
    final first = !ProgressService.to.written.contains(char);
    await ProgressService.to.markWritten(char);
    if (first) await ProgressService.to.addXp(2);
  }

  void restart() {
    boardKey.currentState?.restart();
    done.value = false;
    strokeIndex.value = 0;
    mistakes.value = 0;
  }

  void hint() => boardKey.currentState?.hint();

  void next() {
    if (index.value + 1 >= chars.length) {
      Get.back();
      AppToast.show('writing_done'.tr, kind: ToastKind.success, icon: Icons.brush_rounded);
      return;
    }
    index.value++;
    _load();
  }
}

class WritingView extends GetView<WritingController> {
  const WritingView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = controller;
    if (c.chars.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(title: 'not_found'.tr, mood: 'sad'),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('write_title'.tr),
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(
                child: TagChip('${c.index.value + 1}/${c.chars.length}', color: AppColors.grassLight, textColor: AppColors.grassDark),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() {
          final data = c.data.value;
          final (pinyin, meaning) = c.info;
          final done = c.done.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    HanziView(key: ValueKey('mini_${c.char}'), char: c.char, size: 56),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (pinyin.isNotEmpty) PinyinText(pinyin.split(' '), size: 22),
                          Text(meaning, style: t.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    SpeakButton(text: c.char, size: 46),
                  ],
                ),
              ),
              Expanded(
                child: c.loading.value
                    ? const Loader()
                    : data == null
                    ? Center(child: Text(c.char, style: AppText.hanzi(160)))
                    : Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: const [BoxShadow(color: AppColors.line, offset: Offset(0, 5))],
                              ),
                              child: WritingBoard(
                                key: c.boardKey,
                                data: data,
                                showOutline: c.showOutline.value,
                                onStroke: c.onStroke,
                                onComplete: c.onComplete,
                              ),
                            ),
                          ),
                        ),
                      ),
              ),
              if (data != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    'stroke_n_of'.trParams({'n': '${c.strokeIndex.value.clamp(0, data.count)}', 'total': '${data.count}'}),
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: done
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.celebration_rounded, color: AppColors.grass),
                              const SizedBox(width: 8),
                              Text(
                                c.mistakes.value == 0 ? 'writing_perfect'.tr : 'writing_good'.tr,
                                style: t.titleMedium?.copyWith(color: AppColors.grassDark),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ChunkyButton(label: 'again'.tr, icon: Icons.replay_rounded, style: ChunkyStyle.neutral, onPressed: c.restart),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ChunkyButton(
                                  label: c.index.value + 1 >= c.chars.length ? 'finish'.tr : 'next'.tr,
                                  style: ChunkyStyle.success,
                                  onPressed: c.next,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: ChunkyButton(label: 'hint'.tr, icon: Icons.lightbulb_rounded, style: ChunkyStyle.sun, onPressed: c.hint, height: 48),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChunkyButton(
                              label: c.showOutline.value ? 'outline_off'.tr : 'outline_on'.tr,
                              icon: c.showOutline.value ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              style: ChunkyStyle.neutral,
                              onPressed: () => c.showOutline.toggle(),
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ChunkyButton(label: '', icon: Icons.restart_alt_rounded, style: ChunkyStyle.neutral, expand: false, onPressed: c.restart, height: 48),
                        ],
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

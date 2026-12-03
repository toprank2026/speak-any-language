import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/content_models.dart';
import '../../core/pagination/paginator.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/repositories.dart';
import '../../core/widgets/chunky_button.dart';
import '../../core/widgets/content_tiles.dart';
import '../../core/widgets/icon_art.dart';
import '../../core/widgets/paged_views.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    Get.put(CategoryController(args is CategoryArgs ? args : const CategoryArgs(CategoryKind.phrases, '')));
  }
}

class CategoryController extends GetxController {
  CategoryController(this.args);
  final CategoryArgs args;

  Paginator<Word>? words;
  Paginator<Sentence>? phrases;

  bool get isWords => args.kind == CategoryKind.words;

  String get title {
    final c = ContentService.to;
    return (isWords ? c.vocabCategory(args.id)?.title : c.phraseCategory(args.id)?.title)?.ui ?? '';
  }

  String get icon {
    final c = ContentService.to;
    return (isWords ? c.vocabCategory(args.id)?.icon : c.phraseCategory(args.id)?.icon) ?? '';
  }

  String get color {
    final c = ContentService.to;
    return (isWords ? c.vocabCategory(args.id)?.color : c.phraseCategory(args.id)?.color) ?? 'sky';
  }

  int get count {
    final c = ContentService.to;
    return (isWords ? c.vocabCategory(args.id)?.items.length : c.phraseCategory(args.id)?.items.length) ?? 0;
  }

  ScrollController get scroll => (isWords ? words?.scrollController : phrases?.scrollController)!;

  @override
  void onInit() {
    super.onInit();
    final repo = PhrasebookRepository.to;
    if (isWords) {
      words = Paginator<Word>(loader: (p, s) => repo.vocabularyPage(args.id, p, s), pageSize: 15)..start();
    } else {
      phrases = Paginator<Sentence>(loader: (p, s) => repo.phrasePage(args.id, p, s), pageSize: 12)..start();
    }
  }

  void practice() {
    final list = ContentService.to.vocabCategory(args.id)?.items ?? const <Word>[];
    if (list.isEmpty) return;
    Get.toNamed(
      Routes.lesson,
      arguments: LessonArgs.practice([...list], drill: DrillKind.words, title: title),
    );
  }

  @override
  void onClose() {
    words?.dispose();
    phrases?.dispose();
    super.onClose();
  }
}

class CategoryView extends GetView<CategoryController> {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final swatch = AppColors.token(c.color);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: CustomScrollView(
        controller: c.scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 190,
            backgroundColor: swatch.light,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(start: 56, bottom: 14, end: 16),
              title: Text(c.title, style: t.titleLarge?.copyWith(fontSize: 18), maxLines: 1, overflow: TextOverflow.ellipsis),
              background: Stack(
                children: [
                  PositionedDirectional(
                    end: 18,
                    bottom: 30,
                    child: Opacity(opacity: 0.95, child: IconArt(c.icon, size: 112, color: swatch.dark)),
                  ),
                  PositionedDirectional(
                    start: 20,
                    bottom: 52,
                    child: Text(
                      c.isWords ? 'n_words'.trParams({'n': '${c.count}'}) : 'n_phrases'.trParams({'n': '${c.count}'}),
                      style: t.bodyMedium?.copyWith(color: swatch.dark, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (c.isWords)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: ChunkyButton(
                  label: 'practice_words'.tr,
                  icon: Icons.bolt_rounded,
                  color: swatch.base,
                  edgeColor: swatch.dark,
                  textColor: swatch.onBase,
                  onPressed: c.practice,
                  height: 48,
                ),
              ),
            ),
          if (c.words != null)
            PagedSliverList<Word>(
              paginator: c.words!,
              itemBuilder: (_, w, _) => Obx(() => WordTile(word: w, learned: ProgressService.to.learned.contains(w.text))),
            ),
          if (c.phrases != null)
            PagedSliverList<Sentence>(
              paginator: c.phrases!,
              itemBuilder: (_, s, _) => PhraseTile(sentence: s),
            ),
        ],
      ),
    );
  }
}

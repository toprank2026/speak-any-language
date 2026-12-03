import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../app/theme/app_colors.dart';
import '../../core/pagination/paginator.dart';
import '../../core/services/content_service.dart';
import '../../core/services/favorites_service.dart';
import '../../core/services/repositories.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_tiles.dart';
import '../../core/widgets/paged_views.dart';

class FavoritesBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(FavoritesController());
  }
}

class FavoritesController extends GetxController {
  late final paginator = Paginator<ContentHit>(loader: _loader, pageSize: 15);
  Worker? _worker;

  Future<PageResult<ContentHit>> _loader(int page, int size) => PhrasebookRepository.to.favoritesPage(FavoritesService.to.ids.toList(), page, size);

  @override
  void onInit() {
    super.onInit();
    paginator.start();
    _worker = debounce<List<String>>(FavoritesService.to.ids, (_) => paginator.refresh(), time: const Duration(milliseconds: 600));
  }

  /// Texts of the starred words (phrases are not drilled as flashcards).
  List<String> get wordKeys => [
    for (final id in FavoritesService.to.ids)
      if (ContentService.to.wordById(id) case final w?) w.text,
  ];

  void practice() {
    final keys = wordKeys;
    if (keys.isEmpty) {
      AppToast.show('fav_no_words'.tr);
      return;
    }
    Get.toNamed(
      Routes.flashcards,
      arguments: FlashcardArgs(keys: keys, title: 'favorites'.tr),
    );
  }

  @override
  void onClose() {
    _worker?.dispose();
    paginator.dispose();
    super.onClose();
  }
}

class FavoritesView extends GetView<FavoritesController> {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('favorites'.tr),
        actions: [
          Obx(
            () => FavoritesService.to.ids.isEmpty
                ? const SizedBox.shrink()
                : TextButton.icon(
                    onPressed: controller.practice,
                    icon: const Icon(Icons.style_rounded, color: AppColors.plum),
                    label: Text(
                      'practice'.tr,
                      style: const TextStyle(color: AppColors.plum, fontWeight: FontWeight.w800),
                    ),
                  ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        controller: controller.paginator.scrollController,
        slivers: [
          PagedSliverList<ContentHit>(
            paginator: controller.paginator,
            itemBuilder: (_, hit, _) => HitTile(hit: hit),
            empty: EmptyState(title: 'fav_empty_title'.tr, message: 'fav_empty_body'.tr, mood: 'happy'),
          ),
        ],
      ),
    );
  }
}

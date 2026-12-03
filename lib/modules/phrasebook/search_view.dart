import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../core/pagination/paginator.dart';
import '../../core/services/repositories.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/content_tiles.dart';
import '../../core/widgets/paged_views.dart';

class SearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(PhraseSearchController());
  }
}

class PhraseSearchController extends GetxController {
  final text = TextEditingController();
  final query = ''.obs;
  late final paginator = Paginator<ContentHit>(loader: _loader(''), pageSize: 20);

  PageLoader<ContentHit> _loader(String q) =>
      (page, size) => PhrasebookRepository.to.search(q, page, size);

  @override
  void onInit() {
    super.onInit();
    paginator.start();
    debounce<String>(query, (q) => paginator.reload(_loader(q)), time: const Duration(milliseconds: 280));
  }

  void onChanged(String v) => query.value = v.trim();

  void suggest(String s) {
    text.text = s;
    text.selection = TextSelection.collapsed(offset: s.length);
    query.value = s;
  }

  void clear() {
    text.clear();
    query.value = '';
  }

  @override
  void onClose() {
    text.dispose();
    paginator.dispose();
    super.onClose();
  }
}

class SearchView extends GetView<PhraseSearchController> {
  const SearchView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: TextField(
            controller: controller.text,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: controller.onChanged,
            decoration: InputDecoration(
              hintText: 'search_hint'.tr,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: Obx(
                () => controller.query.value.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(onPressed: controller.clear, icon: const Icon(Icons.close_rounded), tooltip: 'clear'.tr),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        controller: controller.paginator.scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          Obx(() {
            final q = controller.query.value;
            if (q.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());
            final total = controller.paginator.total.value;
            final loading = controller.paginator.isLoading.value;
            return SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Text(loading ? '' : 'n_results'.trParams({'n': '$total'}), style: Theme.of(context).textTheme.bodySmall),
              ),
            );
          }),
          PagedSliverList<ContentHit>(
            paginator: controller.paginator,
            itemBuilder: (_, hit, _) => HitTile(hit: hit),
            empty: Obx(
              () => controller.query.value.isEmpty
                  ? _Suggestions(onPick: controller.suggest)
                  : EmptyState(title: 'no_results'.tr, message: 'no_results_hint'.tr, mood: 'think'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final examples = ['你好', 'xiexie', 'shui', 'search_example_1'.tr, 'search_example_2'.tr, '吃'];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Mascot(mood: 'think', size: 96),
          const SizedBox(height: 12),
          Text('search_title'.tr, style: t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('search_body'.tr, style: t.bodyMedium, textAlign: TextAlign.center),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final e in examples)
                ActionChip(
                  label: Text(e, style: const TextStyle(fontWeight: FontWeight.w700)),
                  onPressed: () => onPick(e),
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.line, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

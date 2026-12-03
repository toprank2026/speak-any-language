import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';
import '../../core/models/content_models.dart';
import '../../core/pagination/paginator.dart';
import '../../core/services/content_service.dart';
import '../../core/services/progress_service.dart';
import '../../core/services/repositories.dart';
import '../../core/services/stroke_service.dart';

class CharactersController extends GetxController {
  /// Selected group filter (`null` = all).
  final group = RxnString();
  late final paginator = Paginator<Pictogram>(loader: _loader(null), pageSize: 12);

  PageLoader<Pictogram> _loader(String? g) =>
      (page, size) => CharacterRepository.to.page(g, page, size);

  @override
  void onInit() {
    super.onInit();
    paginator.start();
  }

  void setGroup(String? g) {
    if (group.value == g) return;
    group.value = g;
    paginator.reload(_loader(g));
  }

  void open(Pictogram p) => Get.toNamed(Routes.character, arguments: p.char);

  /// Practise writing the characters not yet written (or a random handful).
  void writeSome() {
    final written = ProgressService.to.written;
    final all = ContentService.to.pictograms.map((p) => p.char).where(StrokeService.to.has).toList();
    final todo = all.where((c) => !written.contains(c)).toList();
    final pick = (todo.isNotEmpty ? todo : (all..shuffle())).take(5).toList();
    if (pick.isEmpty) return;
    Get.toNamed(Routes.writing, arguments: WritingArgs(pick));
  }

  @override
  void onClose() {
    paginator.dispose();
    super.onClose();
  }
}

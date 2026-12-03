import 'package:get/get.dart';

import '../../app/routes/app_routes.dart';
import '../../app/routes/route_args.dart';

class PhrasebookController extends GetxController {
  /// 0 = phrases, 1 = words.
  final segment = 0.obs;

  void openCategory(CategoryKind kind, String id) => Get.toNamed(Routes.category, arguments: CategoryArgs(kind, id));
  void openSearch() => Get.toNamed(Routes.search);
  void openFavorites() => Get.toNamed(Routes.favorites);
}

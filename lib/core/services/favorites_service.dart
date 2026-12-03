import 'package:get/get.dart';

import 'storage_service.dart';

/// Starred phrases and words (ids), most recent first.
class FavoritesService extends GetxService {
  FavoritesService(this._storage);
  static FavoritesService get to => Get.find();

  final StorageService _storage;
  String _lang = 'zh';
  final RxList<String> ids = <String>[].obs;

  String get _key => 'favorites.$_lang';

  FavoritesService init(String lang) {
    _lang = lang;
    ids.assignAll(_storage.getStringList(_key) ?? const []);
    return this;
  }

  bool isFavorite(String id) => ids.contains(id);

  Future<bool> toggle(String id) async {
    final added = !ids.contains(id);
    if (added) {
      ids.insert(0, id);
    } else {
      ids.remove(id);
    }
    await _storage.setStringList(_key, ids.toList());
    return added;
  }

  Future<void> reset() async {
    ids.clear();
    await _storage.remove(_key);
  }
}

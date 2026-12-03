import 'package:get/get.dart';

import 'ar.dart';
import 'en.dart';
import 'zh.dart';

/// Interface strings for every supported UI language (see `UiLanguages`).
/// To add one: create `<code>.dart` with the same keys and register it here.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => const {'en': en, 'ar': ar, 'zh': zh};
}

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/services/content_service.dart';
import '../core/services/favorites_service.dart';
import '../core/services/progress_service.dart';
import '../core/services/repositories.dart';
import '../core/services/settings_service.dart';
import '../core/services/srs_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/stroke_service.dart';
import '../core/services/tts_service.dart';
import 'theme/app_ui_style.dart';

/// Registers app-wide services (dependency injection) before the first frame.
abstract final class Bootstrap {
  static Future<void> init() async {
    _registerLicenses();
    // In release a failing widget should disappear quietly instead of painting a grey block.
    if (kReleaseMode) ErrorWidget.builder = (_) => const SizedBox.shrink();
    if (!kIsWeb) {
      await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      SystemChrome.setSystemUIOverlayStyle(AppUiStyle.dark);
    }

    final storage = await Get.putAsync(() => StorageService().init(), permanent: true);
    final settings = Get.put(SettingsService(storage).init(), permanent: true);
    final lang = settings.targetLang.value;

    final content = await Get.putAsync(() => ContentService(const AssetContentSource()).init(lang), permanent: true);
    Get.put(PhrasebookRepository(content), permanent: true);
    Get.put(CharacterRepository(content), permanent: true);
    Get.put(ProgressService(storage).init(lang), permanent: true);
    Get.put(SrsService(storage).init(lang), permanent: true);
    Get.put(FavoritesService(storage).init(lang), permanent: true);
    Get.put(StrokeService(), permanent: true);
    // TTS initialisation can be slow on first launch: don't block the first frame on it.
    final tts = Get.put(TtsService(), permanent: true);
    tts.init(settings.target.ttsLocale);
  }

  static void _registerLicenses() {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(['Make Me a Hanzi / hanzi-writer-data (stroke data)'], await rootBundle.loadString('assets/licenses/ARPHICPL.txt'));
      yield LicenseEntryWithLineBreaks(['Poppins font'], await rootBundle.loadString('assets/licenses/Poppins-OFL.txt'));
      yield LicenseEntryWithLineBreaks(['Tajawal font'], await rootBundle.loadString('assets/licenses/Tajawal-OFL.txt'));
    });
  }
}

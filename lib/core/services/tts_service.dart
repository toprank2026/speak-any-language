import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

import 'settings_service.dart';

/// Pronunciation through the platform text-to-speech engine (Android TTS / Web Speech API).
class TtsService extends GetxService {
  static TtsService get to => Get.find();

  final FlutterTts _tts = FlutterTts();
  final RxnString speaking = RxnString();
  final RxBool voiceAvailable = true.obs;
  String _locale = 'zh-CN';

  Future<TtsService> init(String locale) async {
    _tts.setStartHandler(() {});
    _tts.setCompletionHandler(() => speaking.value = null);
    _tts.setCancelHandler(() => speaking.value = null);
    _tts.setErrorHandler((_) => speaking.value = null);
    await setLanguage(locale);
    return this;
  }

  Future<void> setLanguage(String locale) async {
    _locale = locale;
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final engines = await _tts.getEngines;
        if (engines is List && engines.contains('com.google.android.tts')) {
          await _tts.setEngine('com.google.android.tts');
        }
      }
      await _tts.setLanguage(locale);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      final available = await _tts.isLanguageAvailable(locale);
      voiceAvailable.value = available == true || available == 1;
    } catch (_) {
      voiceAvailable.value = false;
    }
  }

  /// Speaks [text]. [slow] uses ~60 % of the user's speed — handy for tones.
  Future<void> speak(String text, {bool slow = false}) async {
    final t = text.trim();
    if (t.isEmpty) return;
    try {
      await _tts.stop();
      final base = SettingsService.to.speechRate.value;
      final rate = slow ? base * 0.6 : base;
      await _tts.setLanguage(_locale);
      await _tts.setSpeechRate(kIsWeb ? (rate * 2).clamp(0.3, 1.5) : rate);
      speaking.value = t;
      await _tts.speak(t);
    } catch (_) {
      speaking.value = null;
    }
  }

  Future<void> stop() async {
    speaking.value = null;
    try {
      await _tts.stop();
    } catch (_) {}
  }

  @override
  void onClose() {
    _tts.stop();
    super.onClose();
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_theme.dart';
import '../languages/language_registry.dart';
import 'storage_service.dart';

/// User preferences: interface language, course, goals, display options.
class SettingsService extends GetxService {
  SettingsService(this._storage);
  static SettingsService get to => Get.find();

  final StorageService _storage;

  static const dailyGoals = [20, 50, 75, 100];

  final RxString uiLang = 'en'.obs;
  final RxString targetLang = 'zh'.obs;
  final RxInt dailyGoal = 50.obs;
  final RxBool showPinyin = true.obs;
  final RxBool toneColors = true.obs;
  final RxDouble speechRate = 0.42.obs; // Android scale: 0.5 = normal speed
  final RxBool onboarded = false.obs;
  final RxInt startLevel = 0.obs;

  Locale get locale => Locale(uiLang.value);
  LanguageSpec get target => LanguageRegistry.target(targetLang.value);
  bool get isRtl => uiLang.value == 'ar';

  SettingsService init() {
    final storedUi = _storage.getString('settings.ui');
    final device = Get.deviceLocale?.languageCode;
    uiLang.value = UiLanguages.supports(storedUi) ? storedUi! : (UiLanguages.supports(device) ? device! : 'en');
    targetLang.value = _storage.getString('settings.target') ?? 'zh';
    if (!LanguageRegistry.target(targetLang.value).available) targetLang.value = 'zh';
    dailyGoal.value = _storage.getInt('settings.goal') ?? 50;
    showPinyin.value = _storage.getBool('settings.pinyin') ?? true;
    toneColors.value = _storage.getBool('settings.toneColors') ?? true;
    speechRate.value = _storage.getDouble('settings.rate') ?? 0.42;
    onboarded.value = _storage.getBool('settings.onboarded') ?? false;
    startLevel.value = _storage.getInt('settings.startLevel') ?? 0;
    LangContext.ui = uiLang.value;
    LangContext.target = targetLang.value;
    return this;
  }

  Future<void> setUiLang(String code) async {
    if (!UiLanguages.supports(code)) return;
    uiLang.value = code;
    LangContext.ui = code;
    await _storage.setString('settings.ui', code);
    Get.changeTheme(AppTheme.light(code));
    await Get.updateLocale(Locale(code));
  }

  Future<void> setTargetLang(String code) async {
    targetLang.value = code;
    LangContext.target = code;
    await _storage.setString('settings.target', code);
  }

  Future<void> setDailyGoal(int xp) async {
    dailyGoal.value = xp;
    await _storage.setInt('settings.goal', xp);
  }

  Future<void> setShowPinyin(bool v) async {
    showPinyin.value = v;
    await _storage.setBool('settings.pinyin', v);
  }

  Future<void> setToneColors(bool v) async {
    toneColors.value = v;
    await _storage.setBool('settings.toneColors', v);
  }

  Future<void> setSpeechRate(double v) async {
    speechRate.value = v;
    await _storage.setDouble('settings.rate', v);
  }

  Future<void> setStartLevel(int v) async {
    startLevel.value = v;
    await _storage.setInt('settings.startLevel', v);
  }

  Future<void> completeOnboarding() async {
    onboarded.value = true;
    await _storage.setBool('settings.onboarded', true);
  }
}

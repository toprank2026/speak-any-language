import 'package:flutter/widgets.dart';

/// Describes a *target* language (the language being learned).
///
/// To add a course: put its JSON under `assets/content/<code>/` (same schema as `zh`),
/// then set [available] to `true` here. Feature flags hide UI that does not apply
/// (e.g. the Draw tab for languages without characters, tone exercises without tones).
class LanguageSpec {
  const LanguageSpec({
    required this.code,
    required this.nativeName,
    required this.badge,
    required this.ttsLocale,
    required this.colorToken,
    this.hasCharacters = false,
    this.hasTones = false,
    this.romanization,
    this.available = false,
    this.direction = TextDirection.ltr,
  });

  final String code;
  final String nativeName;

  /// Short glyph drawn in the language badge (`中`, `En`, `Fr` …).
  final String badge;
  final String ttsLocale;
  final String colorToken;
  final bool hasCharacters;
  final bool hasTones;
  final String? romanization;
  final bool available;
  final TextDirection direction;

  /// Translation key for the language's name in the UI language.
  String get nameKey => 'lang_$code';
}

abstract final class LanguageRegistry {
  static const chinese = LanguageSpec(
    code: 'zh',
    nativeName: '中文',
    badge: '中',
    ttsLocale: 'zh-CN',
    colorToken: 'coral',
    hasCharacters: true,
    hasTones: true,
    romanization: 'Pinyin',
    available: true,
  );

  static const targets = <LanguageSpec>[
    chinese,
    LanguageSpec(code: 'en', nativeName: 'English', badge: 'En', ttsLocale: 'en-US', colorToken: 'sky'),
    LanguageSpec(code: 'fr', nativeName: 'Français', badge: 'Fr', ttsLocale: 'fr-FR', colorToken: 'plum'),
    LanguageSpec(code: 'de', nativeName: 'Deutsch', badge: 'De', ttsLocale: 'de-DE', colorToken: 'sun'),
    LanguageSpec(code: 'es', nativeName: 'Español', badge: 'Es', ttsLocale: 'es-ES', colorToken: 'flame'),
    LanguageSpec(code: 'ja', nativeName: '日本語', badge: '日', ttsLocale: 'ja-JP', colorToken: 'rose', hasCharacters: true),
    LanguageSpec(code: 'ko', nativeName: '한국어', badge: '한', ttsLocale: 'ko-KR', colorToken: 'teal'),
  ];

  static LanguageSpec target(String code) => targets.firstWhere((l) => l.code == code, orElse: () => chinese);
}

/// Interface (UI) languages.
class UiLanguage {
  const UiLanguage(this.code, this.nativeName, this.englishName);
  final String code;
  final String nativeName;
  final String englishName;
  Locale get locale => Locale(code);
}

abstract final class UiLanguages {
  static const all = <UiLanguage>[UiLanguage('en', 'English', 'English'), UiLanguage('ar', 'العربية', 'Arabic'), UiLanguage('zh', '中文', 'Chinese')];
  static List<Locale> get locales => all.map((l) => l.locale).toList();
  static bool supports(String? code) => all.any((l) => l.code == code);
}

/// The active language pair, readable from plain model classes.
abstract final class LangContext {
  static String ui = 'en';
  static String target = 'zh';
}

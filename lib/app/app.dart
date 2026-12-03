import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import '../core/languages/language_registry.dart';
import '../core/services/settings_service.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';
import 'theme/app_ui_style.dart';
import 'translations/app_translations.dart';

class SpeakAnyApp extends StatelessWidget {
  const SpeakAnyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.to;
    return GetMaterialApp(
      title: 'Speak Any',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(settings.uiLang.value),
      translations: AppTranslations(),
      locale: settings.locale,
      fallbackLocale: const Locale('en'),
      supportedLocales: UiLanguages.locales,
      localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      initialRoute: Routes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
      // Default system bar style; screens with a colored top (Learn, Splash) override it.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(value: AppUiStyle.dark, child: child ?? const SizedBox.shrink()),
    );
  }
}

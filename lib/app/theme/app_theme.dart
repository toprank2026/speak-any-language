import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography helpers. Pinyin always uses Poppins (full tone-mark coverage), whatever the UI language.
abstract final class AppText {
  static const latinFont = 'Poppins';
  static const arabicFont = 'Tajawal';

  static String fontFor(String uiLang) => uiLang == 'ar' ? arabicFont : latinFont;

  static TextStyle pinyin(double size, {Color color = AppColors.inkSoft, FontWeight weight = FontWeight.w500}) =>
      TextStyle(fontFamily: latinFont, fontSize: size, color: color, fontWeight: weight, height: 1.2);

  static TextStyle hanzi(double size, {Color color = AppColors.ink, FontWeight weight = FontWeight.w500}) =>
      TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.25);
}

abstract final class AppTheme {
  static ThemeData light(String uiLang) {
    final font = AppText.fontFor(uiLang);
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.sky,
      primary: AppColors.sky,
      onPrimary: Colors.white,
      secondary: AppColors.sun,
      tertiary: AppColors.grass,
      error: AppColors.coral,
      surface: AppColors.card,
      onSurface: AppColors.ink,
      brightness: Brightness.light,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: font,
      scaffoldBackgroundColor: AppColors.paper,
      splashFactory: InkSparkle.splashFactory,
    );
    final t = base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink, fontFamily: font);
    final text = t.copyWith(
      displaySmall: t.displaySmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 30, height: 1.15),
      headlineMedium: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800, fontSize: 26, height: 1.2),
      headlineSmall: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, fontSize: 22, height: 1.2),
      titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 19),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w700, fontSize: 16),
      titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w600, fontSize: 14),
      bodyLarge: t.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
      bodyMedium: t.bodyMedium?.copyWith(fontSize: 14.5, height: 1.45, color: AppColors.inkSoft),
      bodySmall: t.bodySmall?.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w700, fontSize: 15, letterSpacing: 0.2),
    );
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge?.copyWith(fontFamily: font, color: AppColors.ink),
      ),
      cardTheme: const CardThemeData(color: AppColors.card, elevation: 0, margin: EdgeInsets.zero),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppColors.locked,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: text.titleLarge?.copyWith(fontFamily: font),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.card),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? AppColors.grass : AppColors.locked),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      sliderTheme: const SliderThemeData(activeTrackColor: AppColors.sky, thumbColor: AppColors.sky, inactiveTrackColor: AppColors.skyLight),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.sky),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.line, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.line, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.sky, width: 2),
        ),
        hintStyle: const TextStyle(color: AppColors.inkFaint),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()}),
    );
  }
}

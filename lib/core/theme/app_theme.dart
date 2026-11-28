import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';

abstract final class AppTheme {
  static ThemeData light(Locale locale) =>
      _build(locale, brightness: Brightness.light, colors: AppColors.light);

  static ThemeData dark(Locale locale) =>
      _build(locale, brightness: Brightness.dark, colors: AppColors.dark);

  static ThemeData _build(
    Locale locale, {
    required Brightness brightness,
    required AppColors colors,
  }) {
    final isArabic = locale.languageCode == 'ar';
    final primary = brightness == Brightness.dark
        ? colors.sage
        : colors.heroStart;
    final onPrimary = brightness == Brightness.dark
        ? colors.heroStart
        : Colors.white;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.light.heroStart,
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: colors.sage,
      tertiary: colors.gold,
      surface: colors.surface,
      onSurface: colors.foreground,
      error: colors.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      fontFamily: isArabic ? 'Cairo' : 'Roboto',
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
        bodyLarge: TextStyle(fontSize: 15, height: 1.5),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45),
        bodySmall: TextStyle(fontSize: 12, height: 1.4),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
      ),
      extensions: [colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.foreground,
          fontFamily: isArabic ? 'Cairo' : 'Roboto',
          fontWeight: FontWeight.w700,
          fontSize: 19,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: colors.outline),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outline,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceMuted,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        labelStyle: TextStyle(color: colors.foreground),
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

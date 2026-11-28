import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 28;
}

abstract final class AppRadius {
  static const double sm = 14;
  static const double md = 20;
  static const double lg = 26;
  static const double pill = 100;
}

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceMuted,
    required this.foreground,
    required this.foregroundMuted,
    required this.outline,
    required this.error,
    required this.primarySoft,
    required this.sage,
    required this.gold,
    required this.track,
    required this.success,
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.heroMuted,
    required this.isDark,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceMuted;
  final Color foreground;
  final Color foregroundMuted;
  final Color outline;
  final Color error;
  final Color primarySoft;
  final Color sage;
  final Color gold;
  final Color track;
  final Color success;
  final Color heroStart;
  final Color heroEnd;
  final Color onHero;
  final Color heroMuted;
  final bool isDark;

  static const light = AppColors(
    background: Color(0xFFF7F5EF),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFDFCF9),
    surfaceMuted: Color(0xFFF0EFE8),
    foreground: Color(0xFF202923),
    foregroundMuted: Color(0xFF737A73),
    outline: Color(0xFFE7E6DE),
    error: Color(0xFFB74848),
    primarySoft: Color(0xFFE9F0E9),
    sage: Color(0xFF8BAE91),
    gold: Color(0xFFD6B56D),
    track: Color(0xFF48665A),
    success: Color(0xFF4F8465),
    heroStart: Color(0xFF173D32),
    heroEnd: Color(0xFF285442),
    onHero: Color(0xFFF8F5EC),
    heroMuted: Color(0xFFD4E1D5),
    isDark: false,
  );

  static const dark = AppColors(
    background: Color(0xFF111A17),
    surface: Color(0xFF1A2521),
    surfaceRaised: Color(0xFF202D28),
    surfaceMuted: Color(0xFF25332E),
    foreground: Color(0xFFF2F1E9),
    foregroundMuted: Color(0xFFB4BDB5),
    outline: Color(0xFF34433D),
    error: Color(0xFFE17D79),
    primarySoft: Color(0xFF2A3D33),
    sage: Color(0xFFA8C5AA),
    gold: Color(0xFFE1C47F),
    track: Color(0xFF394E43),
    success: Color(0xFF9BC8A5),
    heroStart: Color(0xFF203A30),
    heroEnd: Color(0xFF1B3129),
    onHero: Color(0xFFF2F1E9),
    heroMuted: Color(0xFFC4D5C8),
    isDark: true,
  );

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceMuted,
    Color? foreground,
    Color? foregroundMuted,
    Color? outline,
    Color? error,
    Color? primarySoft,
    Color? sage,
    Color? gold,
    Color? track,
    Color? success,
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
    Color? heroMuted,
    bool? isDark,
  }) {
    return AppColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      foreground: foreground ?? this.foreground,
      foregroundMuted: foregroundMuted ?? this.foregroundMuted,
      outline: outline ?? this.outline,
      error: error ?? this.error,
      primarySoft: primarySoft ?? this.primarySoft,
      sage: sage ?? this.sage,
      gold: gold ?? this.gold,
      track: track ?? this.track,
      success: success ?? this.success,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      onHero: onHero ?? this.onHero,
      heroMuted: heroMuted ?? this.heroMuted,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;

    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      foregroundMuted: Color.lerp(foregroundMuted, other.foregroundMuted, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      error: Color.lerp(error, other.error, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      sage: Color.lerp(sage, other.sage, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      track: Color.lerp(track, other.track, t)!,
      success: Color.lerp(success, other.success, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      heroMuted: Color.lerp(heroMuted, other.heroMuted, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}

abstract final class AppShadows {
  static List<BoxShadow> card(AppColors colors) => [
    BoxShadow(
      color: Colors.black.withValues(alpha: colors.isDark ? 0.16 : 0.045),
      blurRadius: 22,
      offset: const Offset(0, 7),
    ),
  ];
}

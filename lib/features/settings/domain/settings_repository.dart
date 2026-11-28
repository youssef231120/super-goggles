import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.locale,
    required this.onboardingCompleted,
  });

  final ThemeMode themeMode;
  final Locale locale;
  final bool onboardingCompleted;
}

abstract interface class SettingsRepository {
  Future<AppSettings> loadSettings();

  Future<void> saveThemeMode(ThemeMode mode);

  Future<void> saveLocale(Locale locale);

  Future<void> saveOnboardingCompleted(bool completed);
}

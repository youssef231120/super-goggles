import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_student_planner/features/settings/domain/settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  static const _themeKey = 'appearance.theme';
  static const _localeKey = 'appearance.locale';
  static const _onboardingKey = 'onboarding.completed';

  @override
  Future<AppSettings> loadSettings() async {
    final preferences = await SharedPreferences.getInstance();
    final savedTheme = preferences.getString(_themeKey);
    final savedLocale = preferences.getString(_localeKey);
    final onboardingCompleted =
        preferences.getBool(_onboardingKey) ?? false;
    final themeMode = ThemeMode.values
        .where((mode) => mode.name == savedTheme)
        .firstOrNull;
    final languageCode = savedLocale == 'ar' ? 'ar' : 'en';

    return AppSettings(
      themeMode: themeMode ?? ThemeMode.system,
      locale: Locale(languageCode),
      onboardingCompleted: onboardingCompleted,
    );
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, mode.name);
  }

  @override
  Future<void> saveLocale(Locale locale) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_localeKey, locale.languageCode);
  }

  @override
  Future<void> saveOnboardingCompleted(bool completed) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingKey, completed);
  }
}

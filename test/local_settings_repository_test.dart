import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_student_planner/features/settings/data/local_settings_repository.dart';

void main() {
  test('loads defaults and persists theme and language choices', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = LocalSettingsRepository();

    final defaults = await repository.loadSettings();
    expect(defaults.themeMode, ThemeMode.system);
    expect(defaults.locale, const Locale('en'));
    expect(defaults.onboardingCompleted, isFalse);

    await repository.saveThemeMode(ThemeMode.dark);
    await repository.saveLocale(const Locale('ar'));

    final restored = await LocalSettingsRepository().loadSettings();
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.locale, const Locale('ar'));

    await repository.saveOnboardingCompleted(true);
    final completed = await LocalSettingsRepository().loadSettings();
    expect(completed.onboardingCompleted, isTrue);
  });
}

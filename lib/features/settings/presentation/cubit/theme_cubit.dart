import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/settings/domain/settings_repository.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required this.repository, required ThemeMode initialThemeMode})
    : super(initialThemeMode);

  final SettingsRepository repository;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    await repository.saveThemeMode(mode);
  }
}

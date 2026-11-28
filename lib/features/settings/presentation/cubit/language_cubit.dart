import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/settings/domain/settings_repository.dart';

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit({required this.repository, required Locale initialLocale})
    : super(initialLocale);

  final SettingsRepository repository;

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'en' && languageCode != 'ar') {
      throw ArgumentError.value(languageCode, 'languageCode');
    }

    final locale = Locale(languageCode);
    if (locale == state) return;
    emit(locale);
    await repository.saveLocale(locale);
  }
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_student_planner/features/authentication/data/models/user_profile_model.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';

abstract interface class StudentProfileCache {
  Future<StudentProfile?> get(String userId);

  Future<void> put(StudentProfile profile);

  Future<void> remove(String userId);
}

class SharedPreferencesStudentProfileCache implements StudentProfileCache {
  static const _keyPrefix = 'studentProfile.';

  @override
  Future<StudentProfile?> get(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final json = preferences.getString('$_keyPrefix$userId');
    if (json == null) return null;

    final decoded = jsonDecode(json);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Cached student profile is invalid.');
    }
    return UserProfileModel.fromJson(decoded);
  }

  @override
  Future<void> put(StudentProfile profile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      '$_keyPrefix${profile.userId}',
      jsonEncode(_toModel(profile).toJson()),
    );
  }

  @override
  Future<void> remove(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('$_keyPrefix$userId');
  }

  UserProfileModel _toModel(StudentProfile profile) => UserProfileModel(
    userId: profile.userId,
    fullName: profile.fullName,
    email: profile.email,
    profileImage: profile.profileImage,
    university: profile.university,
    department: profile.department,
    academicYear: profile.academicYear,
    preferredStudyTime: profile.preferredStudyTime,
    studyGoals: profile.studyGoals,
    language: profile.language,
    theme: profile.theme,
  );
}

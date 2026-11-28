import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';

class UserProfileModel extends StudentProfile {
  const UserProfileModel({
    required super.userId,
    required super.fullName,
    required super.email,
    super.profileImage,
    super.university,
    super.department,
    super.academicYear,
    super.preferredStudyTime,
    super.studyGoals,
    super.isFromOfflineCache,
    required super.language,
    required super.theme,
  });

  factory UserProfileModel.fromJson(Map<String, Object?> json) {
    final userId = json['userId'];
    final fullName = json['fullName'];
    final email = json['email'];
    final language = json['language'];
    final theme = json['theme'];
    final rawGoals = json['studyGoals'] ?? const <Object?>[];
    if (userId is! String ||
        fullName is! String ||
        email is! String ||
        language is! String ||
        theme is! String ||
        rawGoals is! List<Object?> ||
        rawGoals.any((goal) => goal is! String)) {
      throw const FormatException('Stored student profile is invalid.');
    }

    final studyTimeValue = json['preferredStudyTime'];
    final studyTime = PreferredStudyTime.values
        .where((value) => value.name == studyTimeValue)
        .firstOrNull;

    return UserProfileModel(
      userId: userId,
      fullName: fullName,
      email: email,
      profileImage: json['profileImage'] as String?,
      university: json['university'] as String?,
      department: json['department'] as String?,
      academicYear: json['academicYear'] as String?,
      preferredStudyTime: studyTime,
      studyGoals: rawGoals.cast<String>(),
      language: language,
      theme: theme,
    );
  }

  Map<String, Object?> toJson() => {
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'profileImage': profileImage,
    'university': university,
    'department': department,
    'academicYear': academicYear,
    'preferredStudyTime': preferredStudyTime?.name,
    'studyGoals': studyGoals,
    'language': language,
    'theme': theme,
  };
}

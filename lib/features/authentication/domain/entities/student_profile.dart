import 'package:equatable/equatable.dart';

enum PreferredStudyTime { morning, afternoon, evening, flexible }

abstract final class StudyGoal {
  static const improveGrades = 'improveGrades';
  static const organizeAssignments = 'organizeAssignments';
  static const prepareForExams = 'prepareForExams';
  static const buildStudyHabits = 'buildStudyHabits';
  static const manageUniversitySchedule = 'manageUniversitySchedule';

  static const values = [
    improveGrades,
    organizeAssignments,
    prepareForExams,
    buildStudyHabits,
    manageUniversitySchedule,
  ];
}

class StudentProfile extends Equatable {
  const StudentProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    this.profileImage,
    this.university,
    this.department,
    this.academicYear,
    this.preferredStudyTime,
    this.studyGoals = const [],
    this.isFromOfflineCache = false,
    required this.language,
    required this.theme,
  });

  final String userId;
  final String fullName;
  final String email;
  final String? profileImage;
  final String? university;
  final String? department;
  final String? academicYear;
  final PreferredStudyTime? preferredStudyTime;
  final List<String> studyGoals;
  final bool isFromOfflineCache;
  final String language;
  final String theme;

  @override
  List<Object?> get props => [
    userId,
    fullName,
    email,
    profileImage,
    university,
    department,
    academicYear,
    preferredStudyTime,
    studyGoals,
    isFromOfflineCache,
    language,
    theme,
  ];

  StudentProfile asOfflineCache() => StudentProfile(
    userId: userId,
    fullName: fullName,
    email: email,
    profileImage: profileImage,
    university: university,
    department: department,
    academicYear: academicYear,
    preferredStudyTime: preferredStudyTime,
    studyGoals: studyGoals,
    isFromOfflineCache: true,
    language: language,
    theme: theme,
  );
}

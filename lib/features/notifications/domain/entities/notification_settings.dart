import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';

/// User-configurable reminder preferences persisted per user in Firestore.
class NotificationSettings extends Equatable {
  const NotificationSettings({
    required this.userId,
    this.taskRemindersEnabled = true,
    this.assignmentRemindersEnabled = true,
    this.lectureRemindersEnabled = true,
    this.taskReminderMinutes = defaultTaskMinutes,
    this.assignmentReminderMinutes = defaultAssignmentMinutes,
    this.lectureReminderMinutes = defaultLectureMinutes,
    this.updatedAt,
  });

  static const int defaultTaskMinutes = 60;
  static const int defaultAssignmentMinutes = 120;
  static const int defaultLectureMinutes = 15;
  static const int minCustomMinutes = 1;
  static const int maxCustomMinutes = 10080;

  final String userId;
  final bool taskRemindersEnabled;
  final bool assignmentRemindersEnabled;
  final bool lectureRemindersEnabled;
  final int taskReminderMinutes;
  final int assignmentReminderMinutes;
  final int lectureReminderMinutes;
  final DateTime? updatedAt;

  bool isEnabledFor(NotificationType type) => switch (type) {
    NotificationType.taskDeadline => taskRemindersEnabled,
    NotificationType.assignmentDeadline => assignmentRemindersEnabled,
    NotificationType.upcomingLecture => lectureRemindersEnabled,
  };

  int minutesFor(NotificationType type) => switch (type) {
    NotificationType.taskDeadline => taskReminderMinutes,
    NotificationType.assignmentDeadline => assignmentReminderMinutes,
    NotificationType.upcomingLecture => lectureReminderMinutes,
  };

  NotificationSettings copyWith({
    String? userId,
    bool? taskRemindersEnabled,
    bool? assignmentRemindersEnabled,
    bool? lectureRemindersEnabled,
    int? taskReminderMinutes,
    int? assignmentReminderMinutes,
    int? lectureReminderMinutes,
    DateTime? updatedAt,
  }) => NotificationSettings(
    userId: userId ?? this.userId,
    taskRemindersEnabled: taskRemindersEnabled ?? this.taskRemindersEnabled,
    assignmentRemindersEnabled:
        assignmentRemindersEnabled ?? this.assignmentRemindersEnabled,
    lectureRemindersEnabled:
        lectureRemindersEnabled ?? this.lectureRemindersEnabled,
    taskReminderMinutes: taskReminderMinutes ?? this.taskReminderMinutes,
    assignmentReminderMinutes:
        assignmentReminderMinutes ?? this.assignmentReminderMinutes,
    lectureReminderMinutes:
        lectureReminderMinutes ?? this.lectureReminderMinutes,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  NotificationSettings copyWithTypeEnabled(
    NotificationType type,
    bool enabled,
  ) => switch (type) {
    NotificationType.taskDeadline => copyWith(taskRemindersEnabled: enabled),
    NotificationType.assignmentDeadline => copyWith(
      assignmentRemindersEnabled: enabled,
    ),
    NotificationType.upcomingLecture => copyWith(
      lectureRemindersEnabled: enabled,
    ),
  };

  NotificationSettings copyWithTypeMinutes(
    NotificationType type,
    int minutes,
  ) {
    final clamped = minutes.clamp(minCustomMinutes, maxCustomMinutes);
    return switch (type) {
      NotificationType.taskDeadline => copyWith(taskReminderMinutes: clamped),
      NotificationType.assignmentDeadline => copyWith(
        assignmentReminderMinutes: clamped,
      ),
      NotificationType.upcomingLecture => copyWith(
        lectureReminderMinutes: clamped,
      ),
    };
  }

  @override
  List<Object?> get props => [
    userId,
    taskRemindersEnabled,
    assignmentRemindersEnabled,
    lectureRemindersEnabled,
    taskReminderMinutes,
    assignmentReminderMinutes,
    lectureReminderMinutes,
    updatedAt,
  ];
}

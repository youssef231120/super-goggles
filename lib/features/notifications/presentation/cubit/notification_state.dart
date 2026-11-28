import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_permission_status.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';

enum NotificationLoadStatus { initial, loading, success, failure }

class NotificationState extends Equatable {
  const NotificationState({
    required this.settings,
    this.settingsStatus = NotificationLoadStatus.initial,
    this.historyStatus = NotificationLoadStatus.initial,
    this.history = const [],
    this.permissionStatus = const NotificationPermissionStatus(
      notificationsGranted: false,
      exactAlarmsGranted: false,
    ),
    this.isSavingSettings = false,
    this.errorCode,
  });

  final NotificationLoadStatus settingsStatus;
  final NotificationLoadStatus historyStatus;
  final NotificationSettings settings;
  final List<AppNotification> history;
  final NotificationPermissionStatus permissionStatus;
  final bool isSavingSettings;
  final String? errorCode;

  int get unreadCount => history.where((item) => !item.isRead).length;

  NotificationState copyWith({
    NotificationLoadStatus? settingsStatus,
    NotificationLoadStatus? historyStatus,
    NotificationSettings? settings,
    List<AppNotification>? history,
    NotificationPermissionStatus? permissionStatus,
    bool? isSavingSettings,
    String? errorCode,
    bool clearError = false,
  }) => NotificationState(
    settingsStatus: settingsStatus ?? this.settingsStatus,
    historyStatus: historyStatus ?? this.historyStatus,
    settings: settings ?? this.settings,
    history: history ?? this.history,
    permissionStatus: permissionStatus ?? this.permissionStatus,
    isSavingSettings: isSavingSettings ?? this.isSavingSettings,
    errorCode: clearError ? null : errorCode ?? this.errorCode,
  );

  @override
  List<Object?> get props => [
    settingsStatus,
    historyStatus,
    settings,
    history,
    permissionStatus,
    isSavingSettings,
    errorCode,
  ];
}

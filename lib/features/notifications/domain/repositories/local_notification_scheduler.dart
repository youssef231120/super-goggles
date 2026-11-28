import 'package:smart_student_planner/features/notifications/domain/entities/notification_permission_status.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';

/// Platform abstraction for scheduling, showing, and canceling local reminders.
abstract interface class LocalNotificationScheduler {
  Future<void> initialize({void Function(String? payload)? onNotificationTap});

  Future<NotificationPermissionStatus> getPermissionStatus();

  Future<NotificationPermissionStatus> requestPermissions();

  Future<bool> requestExactAlarmsPermission();

  Future<bool> openSystemSettings();

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required NotificationType type,
    String? payload,
  });

  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required NotificationType type,
    String? payload,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();

  Future<List<int>> pendingIds();
}

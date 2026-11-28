import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';

/// Data source interface for persisting notification settings and history.
abstract interface class NotificationDataSource {
  Stream<NotificationSettings> watchSettings(String userId);

  Future<void> saveSettings(NotificationSettings settings);

  Stream<List<AppNotification>> watchHistory(String userId);

  Future<void> upsertNotification(AppNotification notification);

  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  });

  Future<void> markAllAsRead(String userId);

  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  });
}

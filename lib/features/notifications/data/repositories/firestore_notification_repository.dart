import 'package:smart_student_planner/features/notifications/data/datasources/notification_data_source.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';

/// Repository delegating user notification settings and history to Firestore.
class FirestoreNotificationRepository implements NotificationRepository {
  const FirestoreNotificationRepository(this._dataSource);

  final NotificationDataSource _dataSource;

  @override
  Stream<NotificationSettings> watchSettings(String userId) =>
      _dataSource.watchSettings(userId);

  @override
  Future<void> saveSettings(NotificationSettings settings) =>
      _dataSource.saveSettings(settings);

  @override
  Stream<List<AppNotification>> watchHistory(String userId) =>
      _dataSource.watchHistory(userId);

  @override
  Future<void> upsertNotification(AppNotification notification) =>
      _dataSource.upsertNotification(notification);

  @override
  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  }) => _dataSource.markAsRead(userId: userId, notificationId: notificationId);

  @override
  Future<void> markAllAsRead(String userId) => _dataSource.markAllAsRead(userId);

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) => _dataSource.deleteNotification(
    userId: userId,
    notificationId: notificationId,
  );
}

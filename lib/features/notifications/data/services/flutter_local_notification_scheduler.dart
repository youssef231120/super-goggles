import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_permission_status.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// `flutter_local_notifications` implementation of [LocalNotificationScheduler].
class FlutterLocalNotificationScheduler implements LocalNotificationScheduler {
  FlutterLocalNotificationScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channelId = 'study_reminders';
  static const _channelName = 'Study reminders';
  static const _channelDescription =
      'Reminders for upcoming task deadlines, assignments, and lectures.';

  static bool _timeZonesInitialized = false;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  /// Computes a deterministic non-negative 31-bit Android notification ID.
  static int stableId(NotificationType type, String itemId) {
    var hash = 0x811c9dc5;
    final key = '${type.name}:$itemId';
    for (final codeUnit in key.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  @override
  Future<void> initialize({
    void Function(String? payload)? onNotificationTap,
  }) async {
    if (!_timeZonesInitialized) {
      tz_data.initializeTimeZones();
      _timeZonesInitialized = true;
    }
    if (_initialized) return;

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        onNotificationTap?.call(response.payload);
      },
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
    }

    _initialized = true;
  }

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async {
    if (kIsWeb) {
      return const NotificationPermissionStatus(
        notificationsGranted: false,
        exactAlarmsGranted: false,
        isSupported: false,
      );
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final notificationsGranted =
          await android?.areNotificationsEnabled() ?? false;
      final exactAlarmsGranted =
          await android?.canScheduleExactNotifications() ?? false;
      return NotificationPermissionStatus(
        notificationsGranted: notificationsGranted,
        exactAlarmsGranted: exactAlarmsGranted,
      );
    }
    return const NotificationPermissionStatus(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    );
  }

  @override
  Future<NotificationPermissionStatus> requestPermissions() async {
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.requestNotificationsPermission();
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
    return getPermissionStatus();
  }

  @override
  Future<bool> requestExactAlarmsPermission() async {
    await initialize();
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestExactAlarmsPermission() ?? false;
  }

  @override
  Future<bool> openSystemSettings() async {
    await initialize();
    if (kIsWeb) return false;
    return await _plugin.openAppNotificationSettings() ?? false;
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required NotificationType type,
    String? payload,
  }) async {
    await initialize();
    if (kIsWeb) return;
    if (!scheduledAt.isAfter(DateTime.now())) return;

    final status = await getPermissionStatus();
    if (!status.notificationsGranted) return;

    final scheduleMode = status.exactAlarmsGranted
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;

    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(scheduledAt, tz.UTC),
      notificationDetails: _details(type),
      androidScheduleMode: scheduleMode,
      payload: payload,
    );
  }

  @override
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required NotificationType type,
    String? payload,
  }) async {
    await initialize();
    if (kIsWeb) return;
    final status = await getPermissionStatus();
    if (!status.notificationsGranted) return;

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details(type),
      payload: payload,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await initialize();
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    await initialize();
    await _plugin.cancelAll();
  }

  @override
  Future<List<int>> pendingIds() async {
    await initialize();
    if (kIsWeb) return const [];
    final pending = await _plugin.pendingNotificationRequests();
    return pending.map((request) => request.id).toList(growable: false);
  }

  NotificationDetails _details(NotificationType type) => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: type == NotificationType.upcomingLecture
          ? AndroidNotificationCategory.event
          : AndroidNotificationCategory.reminder,
    ),
    iOS: const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    ),
  );
}

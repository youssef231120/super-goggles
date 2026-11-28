import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/notifications/data/services/flutter_local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_permission_status.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';

void main() {
  group('NotificationCubit', () {
    late _FakeNotificationRepository repository;
    late _FakeLocalNotificationScheduler scheduler;
    late DateTime now;
    late NotificationCubit cubit;

    setUp(() {
      repository = _FakeNotificationRepository();
      scheduler = _FakeLocalNotificationScheduler();
      now = DateTime(2026, 11, 28, 12, 0);
      cubit = NotificationCubit(
        userId: 'user-1',
        repository: repository,
        scheduler: scheduler,
        nowProvider: () => now,
      );
    });

    tearDown(() async {
      await cubit.close();
      await repository.close();
    });

    test(
      'schedules task, assignment, and lecture reminders and cancels completed or disabled ones',
      () async {
        cubit.watch();
        await Future<void>.delayed(Duration.zero);

        final items = [
          PlannerItem(
            id: 't1',
            userId: 'user-1',
            kind: PlannerKind.task,
            title: 'Finish essay',
            dateTime: now.add(const Duration(hours: 3)),
          ),
          PlannerItem(
            id: 't-done',
            userId: 'user-1',
            kind: PlannerKind.task,
            title: 'Done task',
            status: 'completed',
            dateTime: now.add(const Duration(hours: 3)),
          ),
          PlannerItem(
            id: 'a1',
            userId: 'user-1',
            kind: PlannerKind.assignment,
            title: 'Physics lab',
            dateTime: now.add(const Duration(hours: 5)),
          ),
          PlannerItem(
            id: 'l1',
            userId: 'user-1',
            kind: PlannerKind.lecture,
            title: 'Algorithms',
            dateTime: now.add(const Duration(hours: 2)),
          ),
        ];

        await cubit.syncWithPlannerItems(
          items,
          textBuilder: (type, item) => (
            title: '${type.name}:${item.title}',
            body: 'at ${item.dateTime}',
          ),
        );

        final taskId = FlutterLocalNotificationScheduler.stableId(
          NotificationType.taskDeadline,
          't1',
        );
        final assignmentId = FlutterLocalNotificationScheduler.stableId(
          NotificationType.assignmentDeadline,
          'a1',
        );
        final lectureId = FlutterLocalNotificationScheduler.stableId(
          NotificationType.upcomingLecture,
          'l1',
        );

        expect(
          scheduler.scheduled[taskId]?.scheduledAt,
          now.add(const Duration(hours: 2)),
        );
        expect(
          scheduler.scheduled[assignmentId]?.scheduledAt,
          now.add(const Duration(hours: 3)),
        );
        expect(
          scheduler.scheduled[lectureId]?.scheduledAt,
          now.add(const Duration(minutes: 105)),
        );
        expect(scheduler.scheduled.length, 3);

        await cubit.updateLeadMinutes(NotificationType.taskDeadline, 30);
        expect(
          scheduler.scheduled[taskId]?.scheduledAt,
          now.add(const Duration(minutes: 150)),
        );

        await cubit.toggleType(NotificationType.assignmentDeadline, false);
        expect(scheduler.scheduled.containsKey(assignmentId), isFalse);
        expect(scheduler.scheduled.length, 2);
      },
    );

    test(
      'records history when reminder window arrives and marks notifications read',
      () async {
        cubit.watch();
        await Future<void>.delayed(Duration.zero);

        await cubit.syncWithPlannerItems(
          [
            PlannerItem(
              id: 't-soon',
              userId: 'user-1',
              kind: PlannerKind.task,
              title: 'Submit form',
              dateTime: now.add(const Duration(minutes: 20)),
            ),
          ],
          textBuilder: (_, item) => (title: item.title, body: 'Due soon'),
        );

        expect(scheduler.shownNow.length, 1);
        expect(cubit.state.history.length, 1);
        expect(cubit.state.unreadCount, 1);

        final id = cubit.state.history.single.id;
        await cubit.markAsRead(id);
        expect(cubit.state.unreadCount, 0);

        await cubit.sendSampleReminder(title: 'Sample', body: 'Test body');
        expect(cubit.state.history.length, 2);
        expect(cubit.state.unreadCount, 1);

        await cubit.markAllAsRead();
        expect(cubit.state.unreadCount, 0);
      },
    );

    test('reports failure state when history stream errors', () async {
      cubit.watch();
      await Future<void>.delayed(Duration.zero);

      repository.emitHistoryError(StateError('firestore-offline'));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.historyStatus, NotificationLoadStatus.failure);
    });
  });
}

class _ScheduledEntry {
  const _ScheduledEntry({required this.title, required this.scheduledAt});

  final String title;
  final DateTime scheduledAt;
}

class _FakeLocalNotificationScheduler implements LocalNotificationScheduler {
  final Map<int, _ScheduledEntry> scheduled = {};
  final List<String> shownNow = [];
  NotificationPermissionStatus status = const NotificationPermissionStatus(
    notificationsGranted: true,
    exactAlarmsGranted: true,
  );

  @override
  Future<void> initialize({
    void Function(String? payload)? onNotificationTap,
  }) async {}

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async => status;

  @override
  Future<NotificationPermissionStatus> requestPermissions() async => status;

  @override
  Future<bool> requestExactAlarmsPermission() async => true;

  @override
  Future<bool> openSystemSettings() async => true;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required NotificationType type,
    String? payload,
  }) async {
    scheduled[id] = _ScheduledEntry(title: title, scheduledAt: scheduledAt);
  }

  @override
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required NotificationType type,
    String? payload,
  }) async {
    shownNow.add(title);
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
  }

  @override
  Future<List<int>> pendingIds() async => scheduled.keys.toList();
}

class _FakeNotificationRepository implements NotificationRepository {
  NotificationSettings _settings = const NotificationSettings(userId: 'user-1');
  final List<AppNotification> _history = [];
  final _settingsController =
      StreamController<NotificationSettings>.broadcast(sync: true);
  final _historyController =
      StreamController<List<AppNotification>>.broadcast(sync: true);

  @override
  Stream<NotificationSettings> watchSettings(String userId) => Stream.multi((c) {
    c.add(_settings);
    final sub = _settingsController.stream.listen(c.add, onError: c.addError);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> saveSettings(NotificationSettings settings) async {
    _settings = settings;
    _settingsController.add(_settings);
  }

  @override
  Stream<List<AppNotification>> watchHistory(String userId) => Stream.multi((
    c,
  ) {
    c.add(List.unmodifiable(_history));
    final sub = _historyController.stream.listen(c.add, onError: c.addError);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> upsertNotification(AppNotification notification) async {
    _history.removeWhere((item) => item.id == notification.id);
    _history.insert(0, notification);
    _historyController.add(List.unmodifiable(_history));
  }

  @override
  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  }) async {
    final index = _history.indexWhere((item) => item.id == notificationId);
    if (index != -1) {
      _history[index] = _history[index].copyWith(isRead: true);
      _historyController.add(List.unmodifiable(_history));
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    for (var i = 0; i < _history.length; i++) {
      _history[i] = _history[i].copyWith(isRead: true);
    }
    _historyController.add(List.unmodifiable(_history));
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    _history.removeWhere((item) => item.id == notificationId);
    _historyController.add(List.unmodifiable(_history));
  }

  void emitHistoryError(Object error) {
    _historyController.addError(error);
  }

  Future<void> close() async {
    await _settingsController.close();
    await _historyController.close();
  }
}

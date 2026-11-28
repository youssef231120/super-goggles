import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/notifications/data/services/flutter_local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';

typedef ReminderTextBuilder =
    ({String title, String body}) Function(
      NotificationType type,
      PlannerItem item,
    );

/// Coordinates user notification settings, history in Firestore, and local reminders.
class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit({
    required this.userId,
    required this.repository,
    required this.scheduler,
    DateTime Function()? nowProvider,
  }) : _now = nowProvider ?? DateTime.now,
       super(NotificationState(settings: NotificationSettings(userId: userId)));

  final String userId;
  final NotificationRepository repository;
  final LocalNotificationScheduler scheduler;
  final DateTime Function() _now;

  StreamSubscription<NotificationSettings>? _settingsSubscription;
  StreamSubscription<List<AppNotification>>? _historySubscription;
  List<PlannerItem> _latestPlannerItems = const [];
  ReminderTextBuilder? _latestTextBuilder;
  final Set<String> _deliveredThisSession = <String>{};
  bool _historyLoadedOnce = false;
  Future<void>? _activeSync;
  bool _syncPending = false;

  void watch({void Function(String? payload)? onNotificationTap}) {
    _settingsSubscription?.cancel();
    _historySubscription?.cancel();
    _historyLoadedOnce = false;
    emit(
      state.copyWith(
        settingsStatus: NotificationLoadStatus.loading,
        historyStatus: NotificationLoadStatus.loading,
        clearError: true,
      ),
    );

    unawaited(_initializeAndCheckPermissions(onNotificationTap));

    _settingsSubscription = repository
        .watchSettings(userId)
        .listen(
          (settings) {
            emit(
              state.copyWith(
                settingsStatus: NotificationLoadStatus.success,
                settings: settings,
                clearError: true,
              ),
            );
            unawaited(_resyncReminders());
          },
          onError: (Object error, StackTrace stackTrace) {
            _logFailure('watch settings', error, stackTrace);
            emit(
              state.copyWith(
                settingsStatus: NotificationLoadStatus.failure,
                errorCode: _failureCode(error),
              ),
            );
          },
        );

    _historySubscription = repository
        .watchHistory(userId)
        .listen(
          (history) {
            emit(
              state.copyWith(
                historyStatus: NotificationLoadStatus.success,
                history: history,
                clearError: true,
              ),
            );
            if (!_historyLoadedOnce) {
              _historyLoadedOnce = true;
              unawaited(_resyncReminders());
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            _logFailure('watch history', error, stackTrace);
            emit(
              state.copyWith(
                historyStatus: NotificationLoadStatus.failure,
                errorCode: _failureCode(error),
              ),
            );
          },
        );
  }

  Future<void> _initializeAndCheckPermissions(
    void Function(String? payload)? onNotificationTap,
  ) async {
    try {
      await scheduler.initialize(onNotificationTap: onNotificationTap);
      final permissionStatus = await scheduler.getPermissionStatus();
      if (!isClosed) {
        emit(state.copyWith(permissionStatus: permissionStatus));
      }
      if (permissionStatus.notificationsGranted) {
        await _resyncReminders();
      }
    } on Object catch (error, stackTrace) {
      _logFailure('initialize scheduler', error, stackTrace);
    }
  }

  Future<void> refreshPermissionStatus() async {
    try {
      final status = await scheduler.getPermissionStatus();
      if (!isClosed) {
        emit(state.copyWith(permissionStatus: status));
      }
      if (status.notificationsGranted) {
        await _resyncReminders();
      }
    } on Object catch (error, stackTrace) {
      _logFailure('refresh permissions', error, stackTrace);
    }
  }

  Future<void> requestPermissions() async {
    try {
      final status = await scheduler.requestPermissions();
      if (!isClosed) {
        emit(state.copyWith(permissionStatus: status));
      }
      if (status.notificationsGranted) {
        await _resyncReminders();
      }
    } on Object catch (error, stackTrace) {
      _logFailure('request permissions', error, stackTrace);
    }
  }

  Future<void> requestExactAlarmsPermission() async {
    try {
      await scheduler.requestExactAlarmsPermission();
      await refreshPermissionStatus();
    } on Object catch (error, stackTrace) {
      _logFailure('request exact alarms', error, stackTrace);
    }
  }

  Future<bool> openSystemSettings() => scheduler.openSystemSettings();

  Future<void> toggleType(NotificationType type, bool enabled) async {
    await updateSettings(state.settings.copyWithTypeEnabled(type, enabled));
  }

  Future<void> updateLeadMinutes(NotificationType type, int minutes) async {
    await updateSettings(state.settings.copyWithTypeMinutes(type, minutes));
  }

  Future<void> updateSettings(NotificationSettings nextSettings) async {
    final normalized = nextSettings.copyWith(userId: userId);
    emit(state.copyWith(isSavingSettings: true, clearError: true));
    try {
      await repository.saveSettings(normalized);
      if (!isClosed) {
        emit(
          state.copyWith(
            settings: normalized,
            settingsStatus: NotificationLoadStatus.success,
            isSavingSettings: false,
            clearError: true,
          ),
        );
      }
      await _resyncReminders();
    } on Object catch (error, stackTrace) {
      _logFailure('save settings', error, stackTrace);
      if (!isClosed) {
        emit(
          state.copyWith(
            isSavingSettings: false,
            errorCode: _failureCode(error),
          ),
        );
      }
      rethrow;
    }
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      await repository.markAsRead(
        userId: userId,
        notificationId: notificationId,
      );
    } on Object catch (error, stackTrace) {
      _logFailure('mark as read', error, stackTrace);
      if (!isClosed) {
        emit(state.copyWith(errorCode: _failureCode(error)));
      }
      rethrow;
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await repository.markAllAsRead(userId);
    } on Object catch (error, stackTrace) {
      _logFailure('mark all as read', error, stackTrace);
      if (!isClosed) {
        emit(state.copyWith(errorCode: _failureCode(error)));
      }
      rethrow;
    }
  }

  Future<void> deleteNotification(String notificationId) async {
    try {
      await repository.deleteNotification(
        userId: userId,
        notificationId: notificationId,
      );
    } on Object catch (error, stackTrace) {
      _logFailure('delete notification', error, stackTrace);
      if (!isClosed) {
        emit(state.copyWith(errorCode: _failureCode(error)));
      }
      rethrow;
    }
  }

  /// Records and immediately displays a sample reminder to verify device setup.
  Future<void> sendSampleReminder({
    required String title,
    required String body,
  }) async {
    final now = _now();
    final id = 'sample_${now.microsecondsSinceEpoch}';
    final notification = AppNotification(
      id: id,
      userId: userId,
      itemId: id,
      type: NotificationType.taskDeadline,
      title: title,
      body: body,
      eventDateTime: now,
      scheduledFor: now,
    );
    await scheduler.showNow(
      id: FlutterLocalNotificationScheduler.stableId(
        NotificationType.taskDeadline,
        id,
      ),
      title: title,
      body: body,
      type: NotificationType.taskDeadline,
      payload: id,
    );
    await repository.upsertNotification(notification);
  }

  Future<void> syncWithPlannerItems(
    List<PlannerItem> items, {
    required ReminderTextBuilder textBuilder,
  }) async {
    _latestPlannerItems = items;
    _latestTextBuilder = textBuilder;
    await _resyncReminders();
  }

  Future<void> _resyncReminders() async {
    final textBuilder = _latestTextBuilder;
    if (textBuilder == null || isClosed) return;
    if (state.settingsStatus != NotificationLoadStatus.success ||
        state.historyStatus != NotificationLoadStatus.success) {
      return;
    }

    if (_activeSync != null) {
      _syncPending = true;
      await _activeSync;
      return;
    }

    final completer = Completer<void>();
    _activeSync = completer.future;
    try {
      do {
        _syncPending = false;
        await _performSync(
          items: _latestPlannerItems,
          settings: state.settings,
          textBuilder: _latestTextBuilder!,
        );
      } while (_syncPending && !isClosed);
    } finally {
      _activeSync = null;
      completer.complete();
    }
  }

  Future<void> _performSync({
    required List<PlannerItem> items,
    required NotificationSettings settings,
    required ReminderTextBuilder textBuilder,
  }) async {
    final now = _now();
    final desiredIds = <int>{};
    final existingById = {
      for (final item in state.history) item.id: item,
    };

    for (final item in items) {
      final type = _notificationTypeFor(item);
      if (type == null || !settings.isEnabledFor(type)) continue;

      final eventDateTime = item.dateTime;
      if (eventDateTime == null) continue;

      final leadMinutes = settings.minutesFor(type);
      final scheduledFor = eventDateTime.subtract(
        Duration(minutes: leadMinutes),
      );
      final notificationId = FlutterLocalNotificationScheduler.stableId(
        type,
        item.id,
      );
      final docId = '${type.name}_${item.id}';
      final copy = textBuilder(type, item);

      if (scheduledFor.isAfter(now)) {
        desiredIds.add(notificationId);
        await scheduler.schedule(
          id: notificationId,
          title: copy.title,
          body: copy.body,
          scheduledAt: scheduledFor,
          type: type,
          payload: docId,
        );
      } else {
        final withinRecentWindow = eventDateTime.isAfter(
          now.subtract(const Duration(days: 7)),
        );
        if (!withinRecentWindow) continue;

        final existing = existingById[docId];
        final sessionKey =
            '$docId:${eventDateTime.millisecondsSinceEpoch}:$leadMinutes';
        final alreadyRecordedForEvent =
            existing != null &&
            existing.eventDateTime == eventDateTime &&
            existing.scheduledFor == scheduledFor;

        if (eventDateTime.isAfter(now) &&
            !alreadyRecordedForEvent &&
            _deliveredThisSession.add(sessionKey)) {
          await scheduler.showNow(
            id: notificationId,
            title: copy.title,
            body: copy.body,
            type: type,
            payload: docId,
          );
        }

        if (!alreadyRecordedForEvent) {
          await repository.upsertNotification(
            AppNotification(
              id: docId,
              userId: userId,
              itemId: item.id,
              type: type,
              title: copy.title,
              body: copy.body,
              subjectName: item.subjectName,
              eventDateTime: eventDateTime,
              scheduledFor: scheduledFor,
            ),
          );
        }
      }
    }

    final pending = await scheduler.pendingIds();
    for (final pendingId in pending) {
      if (!desiredIds.contains(pendingId)) {
        await scheduler.cancel(pendingId);
      }
    }
  }

  Future<void> clearScheduledOnLogout() async {
    try {
      await scheduler.cancelAll();
    } on Object catch (error, stackTrace) {
      _logFailure('cancel on logout', error, stackTrace);
    }
  }

  static NotificationType? _notificationTypeFor(PlannerItem item) =>
      switch (item.kind) {
        PlannerKind.task when !item.isCompleted && item.dateTime != null =>
          NotificationType.taskDeadline,
        PlannerKind.assignment
            when !item.isCompleted && item.dateTime != null =>
          NotificationType.assignmentDeadline,
        PlannerKind.lecture when item.dateTime != null =>
          NotificationType.upcomingLecture,
        _ => null,
      };

  String _failureCode(Object error) {
    if (error is FirebaseException) return error.code;
    if (error is ArgumentError) return 'invalid-input';
    return 'unknown';
  }

  void _logFailure(String operation, Object error, StackTrace stackTrace) {
    debugPrint('Notification $operation failed: $error');
  }

  @override
  Future<void> close() async {
    await _settingsSubscription?.cancel();
    await _historySubscription?.cancel();
    return super.close();
  }
}

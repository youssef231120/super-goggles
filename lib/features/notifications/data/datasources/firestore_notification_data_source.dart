import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/notifications/data/datasources/notification_data_source.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';

/// Cloud Firestore implementation for user-scoped notification settings and history.
class FirestoreNotificationDataSource implements NotificationDataSource {
  FirestoreNotificationDataSource(this._firestore, this._auth);

  static const _settingsDocId = 'preferences';

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DocumentReference<Map<String, dynamic>> _settingsDoc(String userId) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection('notification_settings')
          .doc(_settingsDocId);

  CollectionReference<Map<String, dynamic>> _historyCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('notifications');

  void _requireOwner(String userId) {
    if (userId.isEmpty || _auth.currentUser?.uid != userId) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unauthenticated',
        message: 'Notification data requires the authenticated Firebase user.',
      );
    }
  }

  @override
  Stream<NotificationSettings> watchSettings(String userId) {
    if (_auth.currentUser?.uid != userId) {
      return Stream<NotificationSettings>.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unauthenticated',
          message:
              'Notification settings require the authenticated Firebase user.',
        ),
      );
    }

    return _settingsDoc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists || snapshot.data() == null) {
        return NotificationSettings(userId: userId);
      }
      return _settingsFromMap(userId, snapshot.data()!);
    }).handleError((Object error, StackTrace stackTrace) {
      debugPrint('Notification settings stream failed: $error');
      throw error;
    });
  }

  @override
  Future<void> saveSettings(NotificationSettings settings) async {
    _requireOwner(settings.userId);
    await _settingsDoc(settings.userId).set({
      'userId': settings.userId,
      'taskRemindersEnabled': settings.taskRemindersEnabled,
      'assignmentRemindersEnabled': settings.assignmentRemindersEnabled,
      'lectureRemindersEnabled': settings.lectureRemindersEnabled,
      'taskReminderMinutes': settings.taskReminderMinutes,
      'assignmentReminderMinutes': settings.assignmentReminderMinutes,
      'lectureReminderMinutes': settings.lectureReminderMinutes,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Stream<List<AppNotification>> watchHistory(String userId) {
    if (_auth.currentUser?.uid != userId) {
      return Stream<List<AppNotification>>.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unauthenticated',
          message:
              'Notification history requires the authenticated Firebase user.',
        ),
      );
    }

    return _historyCollection(userId)
        .orderBy('scheduledFor', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => _notificationFromDoc(userId, doc))
              .toList(growable: false),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Notification history stream failed: $error');
          throw error;
        });
  }

  @override
  Future<void> upsertNotification(AppNotification notification) async {
    _requireOwner(notification.userId);
    if (notification.id.isEmpty) {
      throw ArgumentError('Notification id cannot be empty.');
    }

    final doc = _historyCollection(notification.userId).doc(notification.id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(doc);
      final data = <String, Object?>{
        'id': notification.id,
        'userId': notification.userId,
        'itemId': notification.itemId,
        'type': notification.type.name,
        'title': notification.title,
        'body': notification.body,
        'subjectName': notification.subjectName,
        'eventDateTime': Timestamp.fromDate(notification.eventDateTime),
        'scheduledFor': Timestamp.fromDate(notification.scheduledFor),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (!snapshot.exists) {
        data['isRead'] = notification.isRead;
        data['readAt'] = notification.readAt == null
            ? null
            : Timestamp.fromDate(notification.readAt!);
        data['createdAt'] = FieldValue.serverTimestamp();
      } else {
        // Preserve existing read status when re-syncing the same reminder
        // unless the reminder was rescheduled to a different event timestamp.
        final existingData = snapshot.data();
        final existingEvent = _readDate(existingData?['eventDateTime']);
        if (existingEvent != null &&
            existingEvent != notification.eventDateTime) {
          data['isRead'] = false;
          data['readAt'] = null;
        }
      }
      transaction.set(doc, data, SetOptions(merge: true));
    });
  }

  @override
  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  }) async {
    _requireOwner(userId);
    await _historyCollection(userId).doc(notificationId).set({
      'userId': userId,
      'isRead': true,
      'readAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    _requireOwner(userId);
    final unreadSnapshot = await _historyCollection(
      userId,
    ).where('isRead', isEqualTo: false).get();
    if (unreadSnapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in unreadSnapshot.docs) {
      batch.set(doc.reference, {
        'userId': userId,
        'isRead': true,
        'readAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    _requireOwner(userId);
    await _historyCollection(userId).doc(notificationId).delete();
  }

  NotificationSettings _settingsFromMap(
    String userId,
    Map<String, dynamic> data,
  ) => NotificationSettings(
    userId: data['userId'] as String? ?? userId,
    taskRemindersEnabled: data['taskRemindersEnabled'] as bool? ?? true,
    assignmentRemindersEnabled:
        data['assignmentRemindersEnabled'] as bool? ?? true,
    lectureRemindersEnabled: data['lectureRemindersEnabled'] as bool? ?? true,
    taskReminderMinutes:
        (data['taskReminderMinutes'] as num?)?.toInt() ??
        NotificationSettings.defaultTaskMinutes,
    assignmentReminderMinutes:
        (data['assignmentReminderMinutes'] as num?)?.toInt() ??
        NotificationSettings.defaultAssignmentMinutes,
    lectureReminderMinutes:
        (data['lectureReminderMinutes'] as num?)?.toInt() ??
        NotificationSettings.defaultLectureMinutes,
    updatedAt: _readDate(data['updatedAt']),
  );

  AppNotification _notificationFromDoc(
    String userId,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return AppNotification(
      id: doc.id,
      userId: data['userId'] as String? ?? userId,
      itemId: data['itemId'] as String? ?? '',
      type: NotificationType.values.firstWhere(
        (value) => value.name == data['type'],
        orElse: () => NotificationType.taskDeadline,
      ),
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      subjectName: data['subjectName'] as String?,
      eventDateTime: _readDate(data['eventDateTime']) ?? DateTime.now(),
      scheduledFor: _readDate(data['scheduledFor']) ?? DateTime.now(),
      isRead: data['isRead'] as bool? ?? false,
      readAt: _readDate(data['readAt']),
      createdAt: _readDate(data['createdAt']),
      updatedAt: _readDate(data['updatedAt']),
    );
  }

  DateTime? _readDate(Object? value) => switch (value) {
    Timestamp timestamp => timestamp.toDate(),
    DateTime dateTime => dateTime,
    _ => null,
  };
}

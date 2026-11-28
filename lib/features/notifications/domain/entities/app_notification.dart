import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';

/// Persistent notification history record stored under `users/{uid}/notifications`.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.type,
    required this.title,
    required this.body,
    required this.eventDateTime,
    required this.scheduledFor,
    this.subjectName,
    this.isRead = false,
    this.readAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String itemId;
  final NotificationType type;
  final String title;
  final String body;
  final String? subjectName;
  final DateTime eventDateTime;
  final DateTime scheduledFor;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AppNotification copyWith({
    String? id,
    String? userId,
    String? itemId,
    NotificationType? type,
    String? title,
    String? body,
    String? subjectName,
    DateTime? eventDateTime,
    DateTime? scheduledFor,
    bool? isRead,
    DateTime? readAt,
    bool clearReadAt = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AppNotification(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    itemId: itemId ?? this.itemId,
    type: type ?? this.type,
    title: title ?? this.title,
    body: body ?? this.body,
    subjectName: subjectName ?? this.subjectName,
    eventDateTime: eventDateTime ?? this.eventDateTime,
    scheduledFor: scheduledFor ?? this.scheduledFor,
    isRead: isRead ?? this.isRead,
    readAt: clearReadAt ? null : readAt ?? this.readAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    itemId,
    type,
    title,
    body,
    subjectName,
    eventDateTime,
    scheduledFor,
    isRead,
    readAt,
    createdAt,
    updatedAt,
  ];
}

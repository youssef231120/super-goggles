enum PlannerKind {
  task,
  lecture,
  assignment,
  appointment,
  subject,
  studyMaterial,
}

enum PlannerPriority { low, medium, high }

class PlannerAttachment {
  const PlannerAttachment({
    required this.name,
    required this.storagePath,
    required this.downloadUrl,
    required this.size,
    required this.contentType,
  });

  final String name;
  final String storagePath;
  final String downloadUrl;
  final int size;
  final String contentType;

  Map<String, Object?> toMap() => {
    'name': name,
    'storagePath': storagePath,
    'downloadUrl': downloadUrl,
    'size': size,
    'contentType': contentType,
  };

  factory PlannerAttachment.fromMap(Map<String, dynamic> map) =>
      PlannerAttachment(
        name: map['name'] as String,
        storagePath: map['storagePath'] as String,
        downloadUrl: map['downloadUrl'] as String,
        size: (map['size'] as num).toInt(),
        contentType: map['contentType'] as String,
      );
}

class PlannerItem {
  const PlannerItem({
    required this.id,
    required this.userId,
    required this.kind,
    required this.title,
    this.description = '',
    this.priority = PlannerPriority.medium,
    this.status = 'planned',
    this.dateTime,
    this.endDateTime,
    this.subjectId,
    this.subjectName,
    this.lecturer,
    this.location,
    this.colorValue,
    this.attachments = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final PlannerKind kind;
  final String title;
  final String description;
  final PlannerPriority priority;
  final String status;
  final DateTime? dateTime;
  final DateTime? endDateTime;
  final String? subjectId;
  final String? subjectName;
  final String? lecturer;
  final String? location;
  final int? colorValue;
  final List<PlannerAttachment> attachments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isCompleted => status == 'completed' || status == 'submitted';

  PlannerItem copyWith({
    String? id,
    String? userId,
    PlannerKind? kind,
    String? title,
    String? description,
    PlannerPriority? priority,
    String? status,
    DateTime? dateTime,
    DateTime? endDateTime,
    bool clearDateTime = false,
    bool clearEndDateTime = false,
    String? subjectId,
    String? subjectName,
    bool clearSubjectId = false,
    bool clearSubjectName = false,
    String? lecturer,
    bool clearLecturer = false,
    String? location,
    bool clearLocation = false,
    int? colorValue,
    List<PlannerAttachment>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlannerItem(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    status: status ?? this.status,
    dateTime: clearDateTime ? null : dateTime ?? this.dateTime,
    endDateTime: clearEndDateTime ? null : endDateTime ?? this.endDateTime,
    subjectId: clearSubjectId ? null : subjectId ?? this.subjectId,
    subjectName: clearSubjectName ? null : subjectName ?? this.subjectName,
    lecturer: clearLecturer ? null : lecturer ?? this.lecturer,
    location: clearLocation ? null : location ?? this.location,
    colorValue: colorValue ?? this.colorValue,
    attachments: attachments ?? this.attachments,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

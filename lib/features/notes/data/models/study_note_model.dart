import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';

class StudyNoteModel extends StudyNote {
  const StudyNoteModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.content,
    super.createdAt,
    super.updatedAt,
  });

  factory StudyNoteModel.fromEntity(StudyNote note) => StudyNoteModel(
    id: note.id,
    userId: note.userId,
    title: note.title,
    content: note.content,
    createdAt: note.createdAt,
    updatedAt: note.updatedAt,
  );

  factory StudyNoteModel.fromMap({
    required String id,
    required String fallbackUserId,
    required Map<String, dynamic> data,
  }) => StudyNoteModel(
    id: id,
    userId: data['userId'] as String? ?? fallbackUserId,
    title: data['title'] as String? ?? '',
    content: data['content'] as String? ?? '',
    createdAt: _readDate(data['createdAt']),
    updatedAt: _readDate(data['updatedAt']),
  );

  Map<String, Object?> toFirestoreData() => {
    'id': id,
    'userId': userId,
    'title': title.trim(),
    'content': content.trim(),
  };

  static DateTime? _readDate(Object? value) => switch (value) {
    Timestamp timestamp => timestamp.toDate(),
    DateTime dateTime => dateTime,
    _ => null,
  };
}

import 'package:equatable/equatable.dart';

class StudyConversation extends Equatable {
  const StudyConversation({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.subjectName,
    required this.title,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String subjectId;
  final String subjectName;
  final String title;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, userId, subjectId, subjectName, title, updatedAt];
}

enum StudyMessageRole { user, assistant }

class StudyMessage extends Equatable {
  const StudyMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final StudyMessageRole role;
  final String content;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, role, content, createdAt];
}

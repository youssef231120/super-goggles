import 'package:equatable/equatable.dart';

class StudyNote extends Equatable {
  const StudyNote({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final String content;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  StudyNote copyWith({
    String? id,
    String? userId,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => StudyNote(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    content: content ?? this.content,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    content,
    createdAt,
    updatedAt,
  ];
}

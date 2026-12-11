import 'package:equatable/equatable.dart';

enum FlashcardReviewStatus { review, known }

class StudyFlashcard extends Equatable {
  const StudyFlashcard({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.subjectName,
    required this.question,
    required this.answer,
    required this.reviewStatus,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String subjectId;
  final String subjectName;
  final String question;
  final String answer;
  final FlashcardReviewStatus reviewStatus;
  final DateTime updatedAt;

  StudyFlashcard copyWith({
    String? question,
    String? answer,
    FlashcardReviewStatus? reviewStatus,
  }) => StudyFlashcard(
    id: id,
    userId: userId,
    subjectId: subjectId,
    subjectName: subjectName,
    question: question ?? this.question,
    answer: answer ?? this.answer,
    reviewStatus: reviewStatus ?? this.reviewStatus,
    updatedAt: DateTime.now(),
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    subjectId,
    subjectName,
    question,
    answer,
    reviewStatus,
    updatedAt,
  ];
}

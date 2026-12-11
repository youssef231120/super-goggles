import 'package:equatable/equatable.dart';

class StudyQuizQuestion extends Equatable {
  const StudyQuizQuestion({
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    this.explanation = '',
  });

  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  @override
  List<Object?> get props => [
    question,
    options,
    correctOptionIndex,
    explanation,
  ];
}

class StudyQuiz extends Equatable {
  const StudyQuiz({
    required this.id,
    required this.userId,
    required this.subjectId,
    required this.subjectName,
    required this.title,
    required this.questions,
    required this.updatedAt,
    this.sourceMaterialId,
  });

  final String id;
  final String userId;
  final String subjectId;
  final String subjectName;
  final String title;
  final List<StudyQuizQuestion> questions;
  final DateTime updatedAt;
  final String? sourceMaterialId;

  StudyQuiz copyWith({
    String? title,
    List<StudyQuizQuestion>? questions,
  }) => StudyQuiz(
    id: id,
    userId: userId,
    subjectId: subjectId,
    subjectName: subjectName,
    title: title ?? this.title,
    questions: questions ?? this.questions,
    updatedAt: DateTime.now(),
    sourceMaterialId: sourceMaterialId,
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    subjectId,
    subjectName,
    title,
    questions,
    updatedAt,
    sourceMaterialId,
  ];
}

class QuizAttempt extends Equatable {
  const QuizAttempt({
    required this.id,
    required this.userId,
    required this.quizId,
    required this.subjectId,
    required this.score,
    required this.total,
    required this.selectedOptionIndices,
    required this.completedAt,
  });

  final String id;
  final String userId;
  final String quizId;
  final String subjectId;
  final int score;
  final int total;
  final List<int> selectedOptionIndices;
  final DateTime completedAt;

  @override
  List<Object?> get props => [
    id,
    userId,
    quizId,
    subjectId,
    score,
    total,
    selectedOptionIndices,
    completedAt,
  ];
}

int calculateQuizScore(StudyQuiz quiz, List<int> selectedOptionIndices) =>
    quiz.questions
        .asMap()
        .entries
        .where(
          (entry) =>
              entry.key < selectedOptionIndices.length &&
              selectedOptionIndices[entry.key] ==
                  entry.value.correctOptionIndex,
        )
        .length;

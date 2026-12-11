import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';

class QuizzesState extends Equatable {
  const QuizzesState({
    this.quizzes = const [],
    this.attempts = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.isGenerating = false,
    this.failure,
  });

  final List<StudyQuiz> quizzes;
  final List<QuizAttempt> attempts;
  final bool isLoading;
  final bool isSaving;
  final bool isGenerating;
  final Object? failure;

  @override
  List<Object?> get props => [
    quizzes,
    attempts,
    isLoading,
    isSaving,
    isGenerating,
    failure,
  ];
}

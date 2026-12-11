import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';

abstract interface class QuizzesRepository {
  Stream<List<StudyQuiz>> watchQuizzes(String userId);

  Stream<List<QuizAttempt>> watchAttempts(String userId);

  String newId(String userId);

  QuizAttempt createAttempt({
    required String userId,
    required StudyQuiz quiz,
    required List<int> selectedOptionIndices,
  });

  Future<void> saveQuiz(StudyQuiz quiz);

  Future<void> deleteQuiz({
    required String userId,
    required String quizId,
  });

  Future<void> saveAttempt(QuizAttempt attempt);

  Future<StudyQuiz> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  });
}

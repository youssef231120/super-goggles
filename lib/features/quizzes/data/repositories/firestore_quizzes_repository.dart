import 'package:smart_student_planner/core/ai/ai_study_service.dart';
import 'package:smart_student_planner/features/quizzes/data/datasources/firestore_quizzes_data_source.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';

class FirestoreQuizzesRepository implements QuizzesRepository {
  FirestoreQuizzesRepository({
    required this.dataSource,
    required this.aiStudyService,
  });

  final FirestoreQuizzesDataSource dataSource;
  final AiStudyService aiStudyService;

  @override
  Stream<List<StudyQuiz>> watchQuizzes(String userId) =>
      dataSource.watchQuizzes(userId);

  @override
  Stream<List<QuizAttempt>> watchAttempts(String userId) =>
      dataSource.watchAttempts(userId);

  @override
  String newId(String userId) => dataSource.newId(userId, 'quizzes');

  String _newAttemptId(String userId) =>
      dataSource.newId(userId, 'quiz_attempts');

  @override
  Future<void> saveQuiz(StudyQuiz quiz) => dataSource.saveQuiz(quiz);

  @override
  Future<void> deleteQuiz({
    required String userId,
    required String quizId,
  }) => dataSource.deleteQuiz(userId: userId, quizId: quizId);

  @override
  Future<void> saveAttempt(QuizAttempt attempt) =>
      dataSource.saveAttempt(attempt);

  @override
  Future<StudyQuiz> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async {
    final generatedQuestions = await aiStudyService.generateQuiz(
      subjectId: subjectId,
      materialId: materialId,
      languageCode: languageCode,
    );
    final quiz = StudyQuiz(
      id: newId(userId),
      userId: userId,
      subjectId: subjectId,
      subjectName: subjectName,
      title: subjectName,
      sourceMaterialId: materialId,
      questions: generatedQuestions
          .map(
            (question) => StudyQuizQuestion(
              question: question.question,
              options: question.options,
              correctOptionIndex: question.correctOptionIndex,
              explanation: question.explanation,
            ),
          )
          .toList(growable: false),
      updatedAt: DateTime.now(),
    );
    await saveQuiz(quiz);
    return quiz;
  }

  @override
  QuizAttempt createAttempt({
    required String userId,
    required StudyQuiz quiz,
    required List<int> selectedOptionIndices,
  }) {
    final score = calculateQuizScore(quiz, selectedOptionIndices);
    return QuizAttempt(
      id: _newAttemptId(userId),
      userId: userId,
      quizId: quiz.id,
      subjectId: quiz.subjectId,
      score: score,
      total: quiz.questions.length,
      selectedOptionIndices: selectedOptionIndices,
      completedAt: DateTime.now(),
    );
  }
}

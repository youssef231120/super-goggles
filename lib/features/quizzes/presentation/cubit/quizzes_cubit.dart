import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';
import 'package:smart_student_planner/features/quizzes/presentation/cubit/quizzes_state.dart';

class QuizzesCubit extends Cubit<QuizzesState> {
  QuizzesCubit({required this.userId, required this.repository})
    : super(const QuizzesState());

  final String userId;
  final QuizzesRepository repository;
  StreamSubscription<List<StudyQuiz>>? _quizzesSubscription;
  StreamSubscription<List<QuizAttempt>>? _attemptsSubscription;

  void watch() {
    emit(QuizzesState(quizzes: state.quizzes, attempts: state.attempts, isLoading: true));
    _quizzesSubscription?.cancel();
    _attemptsSubscription?.cancel();
    _quizzesSubscription = repository.watchQuizzes(userId).listen(
      (quizzes) => emit(
        QuizzesState(quizzes: quizzes, attempts: state.attempts),
      ),
      onError: (Object error, StackTrace stackTrace) => emit(
        QuizzesState(
          quizzes: state.quizzes,
          attempts: state.attempts,
          failure: error,
        ),
      ),
    );
    _attemptsSubscription = repository.watchAttempts(userId).listen(
      (attempts) => emit(
        QuizzesState(quizzes: state.quizzes, attempts: attempts),
      ),
      onError: (Object error, StackTrace stackTrace) => emit(
        QuizzesState(
          quizzes: state.quizzes,
          attempts: state.attempts,
          failure: error,
        ),
      ),
    );
  }

  String newId() => repository.newId(userId);

  QuizAttempt createAttempt(
    StudyQuiz quiz,
    List<int> selectedOptionIndices,
  ) => repository.createAttempt(
    userId: userId,
    quiz: quiz,
    selectedOptionIndices: selectedOptionIndices,
  );

  Future<void> saveQuiz(StudyQuiz quiz) async {
    emit(QuizzesState(quizzes: state.quizzes, attempts: state.attempts, isSaving: true));
    try {
      await repository.saveQuiz(quiz);
      emit(QuizzesState(quizzes: state.quizzes, attempts: state.attempts));
    } catch (error) {
      emit(
        QuizzesState(
          quizzes: state.quizzes,
          attempts: state.attempts,
          failure: error,
        ),
      );
      rethrow;
    }
  }

  Future<void> deleteQuiz(String quizId) async {
    try {
      await repository.deleteQuiz(userId: userId, quizId: quizId);
    } catch (error) {
      emit(
        QuizzesState(
          quizzes: state.quizzes,
          attempts: state.attempts,
          failure: error,
        ),
      );
      rethrow;
    }
  }

  Future<void> saveAttempt(QuizAttempt attempt) async {
    try {
      await repository.saveAttempt(attempt);
    } catch (error) {
      emit(
        QuizzesState(
          quizzes: state.quizzes,
          attempts: state.attempts,
          failure: error,
        ),
      );
      rethrow;
    }
  }

  Future<StudyQuiz> generate({
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async {
    emit(
      QuizzesState(
        quizzes: state.quizzes,
        attempts: state.attempts,
        isGenerating: true,
      ),
    );
    try {
      final quiz = await repository.generateFromMaterial(
        userId: userId,
        subjectId: subjectId,
        subjectName: subjectName,
        materialId: materialId,
        languageCode: languageCode,
      );
      emit(QuizzesState(quizzes: state.quizzes, attempts: state.attempts));
      return quiz;
    } catch (error) {
      emit(
        QuizzesState(
          quizzes: state.quizzes,
          attempts: state.attempts,
          failure: error,
        ),
      );
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    await _quizzesSubscription?.cancel();
    await _attemptsSubscription?.cancel();
    await super.close();
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/core/theme/app_theme.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:smart_student_planner/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:smart_student_planner/features/learning/presentation/pages/learning_hub_page.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';
import 'package:smart_student_planner/features/quizzes/presentation/cubit/quizzes_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

void main() {
  testWidgets('learning hub supports Arabic RTL in dark theme without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final locale = const Locale('ar');
    final subject = const PlannerItem(
      id: 'biology',
      userId: 'student-1',
      kind: PlannerKind.subject,
      title: 'الأحياء',
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => FlashcardsCubit(
              userId: 'student-1',
              repository: _WidgetFlashcardsRepository(),
            ),
          ),
          BlocProvider(
            create: (_) => QuizzesCubit(
              userId: 'student-1',
              repository: _WidgetQuizzesRepository(),
            ),
          ),
        ],
        child: MaterialApp(
          locale: locale,
          theme: AppTheme.dark(locale),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: LearningHubPage(
            subjects: [subject],
            materials: const [],
            languageCode: 'ar',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('البطاقات التعليمية'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('الاختبارات'));
    await tester.pumpAndSettle();
    expect(find.text('لا توجد اختبارات بعد. أنشئ اختبارًا أو ولّده من ملف PDF.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _WidgetFlashcardsRepository implements FlashcardsRepository {
  @override
  String newId(String userId) => 'new-card';

  @override
  Stream<List<StudyFlashcard>> watchCards(String userId) =>
      Stream.value(const []);

  @override
  Future<void> saveCard(StudyFlashcard card) async {}

  @override
  Future<void> deleteCard({
    required String userId,
    required String cardId,
  }) async {}

  @override
  Future<List<StudyFlashcard>> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async => const [];
}

class _WidgetQuizzesRepository implements QuizzesRepository {
  @override
  Stream<List<StudyQuiz>> watchQuizzes(String userId) =>
      Stream.value(const []);

  @override
  Stream<List<QuizAttempt>> watchAttempts(String userId) =>
      Stream.value(const []);

  @override
  String newId(String userId) => 'new-quiz';

  @override
  QuizAttempt createAttempt({
    required String userId,
    required StudyQuiz quiz,
    required List<int> selectedOptionIndices,
  }) => QuizAttempt(
    id: 'attempt-1',
    userId: userId,
    quizId: quiz.id,
    subjectId: quiz.subjectId,
    score: calculateQuizScore(quiz, selectedOptionIndices),
    total: quiz.questions.length,
    selectedOptionIndices: selectedOptionIndices,
    completedAt: DateTime.now(),
  );

  @override
  Future<void> saveQuiz(StudyQuiz quiz) async {}

  @override
  Future<void> deleteQuiz({
    required String userId,
    required String quizId,
  }) async {}

  @override
  Future<void> saveAttempt(QuizAttempt attempt) async {}

  @override
  Future<StudyQuiz> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async => throw UnimplementedError();
}

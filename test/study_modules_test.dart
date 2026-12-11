import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';
import 'package:smart_student_planner/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:smart_student_planner/features/assistant/presentation/cubit/assistant_cubit.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:smart_student_planner/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';
import 'package:smart_student_planner/features/quizzes/presentation/cubit/quizzes_cubit.dart';

void main() {
  group('AssistantCubit', () {
    test('starts a subject conversation and sends prior history to the repo', () async {
      final repository = _FakeAssistantRepository();
      final cubit = AssistantCubit(
        userId: 'student-1',
        repository: repository,
      );
      addTearDown(cubit.close);

      cubit.watchConversations();
      await cubit.startConversation(
        subjectId: 'biology',
        subjectName: 'Biology',
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.activeConversation?.subjectId, 'biology');
      expect(cubit.state.messages, hasLength(2));
      await cubit.sendMessage(
        'Explain this more simply',
        'ar',
        materialId: 'material-1',
      );

      expect(repository.sentContent, 'Explain this more simply');
      expect(repository.sentLanguage, 'ar');
      expect(repository.sentMaterialId, 'material-1');
      expect(repository.sentHistory, hasLength(2));
    });
  });

  group('FlashcardsCubit', () {
    test('saves review state and exposes known-card progress', () async {
      final repository = _FakeFlashcardsRepository();
      final cubit = FlashcardsCubit(
        userId: 'student-1',
        repository: repository,
      );
      addTearDown(cubit.close);
      cubit.watch();
      await Future<void>.delayed(Duration.zero);

      await cubit.save(
        repository.cards.single.copyWith(
          reviewStatus: FlashcardReviewStatus.known,
        ),
      );

      expect(cubit.state.cards.single.reviewStatus, FlashcardReviewStatus.known);
      expect(
        cubit.state.cards
            .where((card) => card.reviewStatus == FlashcardReviewStatus.known)
            .length,
        1,
      );
    });
  });

  group('Quiz scoring', () {
    test('scores only correct submitted answers and persists attempts', () async {
      final quiz = StudyQuiz(
        id: 'quiz-1',
        userId: 'student-1',
        subjectId: 'biology',
        subjectName: 'Biology',
        title: 'Cells',
        questions: [
          StudyQuizQuestion(
            question: 'Q1',
            options: ['A', 'B', 'C', 'D'],
            correctOptionIndex: 2,
          ),
          StudyQuizQuestion(
            question: 'Q2',
            options: ['A', 'B', 'C', 'D'],
            correctOptionIndex: 0,
          ),
          StudyQuizQuestion(
            question: 'Q3',
            options: ['A', 'B', 'C', 'D'],
            correctOptionIndex: 3,
          ),
        ],
        updatedAt: DateTime(2026),
      );
      expect(calculateQuizScore(quiz, const [2, 1, 3]), 2);
      expect(calculateQuizScore(quiz, const [2]), 1);

      final repository = _FakeQuizzesRepository();
      final cubit = QuizzesCubit(userId: 'student-1', repository: repository);
      addTearDown(cubit.close);
      final attempt = cubit.createAttempt(quiz, const [2, 1, 3]);
      await cubit.saveAttempt(attempt);

      expect(repository.savedAttempts.single.score, 2);
      expect(repository.savedAttempts.single.total, 3);
    });
  });
}

class _FakeAssistantRepository implements AssistantRepository {
  _FakeAssistantRepository() : _conversationStream = Stream.value(const []);

  final Stream<List<StudyConversation>> _conversationStream;
  final List<StudyMessage> initialMessages = [
    StudyMessage(
      id: 'message-1',
      role: StudyMessageRole.user,
      content: 'What is a cell?',
      createdAt: DateTime(2026),
    ),
    StudyMessage(
      id: 'message-2',
      role: StudyMessageRole.assistant,
      content: 'A cell is the basic unit of life.',
      createdAt: DateTime(2026, 1, 2),
    ),
  ];
  String? sentContent;
  String? sentLanguage;
  String? sentMaterialId;
  List<StudyMessage> sentHistory = const [];

  @override
  Stream<List<StudyConversation>> watchConversations(String userId) =>
      _conversationStream;

  @override
  Stream<List<StudyMessage>> watchMessages({
    required String userId,
    required String conversationId,
  }) => Stream.value(initialMessages);

  @override
  Future<StudyConversation> createConversation({
    required String userId,
    required String subjectId,
    required String subjectName,
  }) async => StudyConversation(
    id: 'conversation-1',
    userId: userId,
    subjectId: subjectId,
    subjectName: subjectName,
    title: subjectName,
    updatedAt: DateTime(2026),
  );

  @override
  Future<void> deleteConversation({
    required String userId,
    required String conversationId,
  }) async {}

  @override
  Future<StudyMessage> sendMessage({
    required String userId,
    required StudyConversation conversation,
    required String content,
    required String languageCode,
    required List<StudyMessage> history,
    String? materialId,
  }) async {
    sentContent = content;
    sentLanguage = languageCode;
    sentMaterialId = materialId;
    sentHistory = history;
    return StudyMessage(
      id: 'reply',
      role: StudyMessageRole.assistant,
      content: 'A simpler explanation.',
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<StudyMessage> summarizeMaterial({
    required String userId,
    required StudyConversation conversation,
    required String materialId,
    required String languageCode,
  }) async => StudyMessage(
    id: 'summary',
    role: StudyMessageRole.assistant,
    content: 'Summary',
    createdAt: DateTime.now(),
  );
}

class _FakeFlashcardsRepository implements FlashcardsRepository {
  final List<StudyFlashcard> cards = [
    StudyFlashcard(
      id: 'card-1',
      userId: 'student-1',
      subjectId: 'biology',
      subjectName: 'Biology',
      question: 'What is a cell?',
      answer: 'The basic unit of life.',
      reviewStatus: FlashcardReviewStatus.review,
      updatedAt: DateTime(2026),
    ),
  ];
  final _changes = StreamController<List<StudyFlashcard>>.broadcast(sync: true);

  @override
  String newId(String userId) => 'new-card';

  @override
  Stream<List<StudyFlashcard>> watchCards(String userId) => Stream.multi((
    controller,
  ) {
    controller.add(List.unmodifiable(cards));
    final subscription = _changes.stream.listen(controller.add);
    controller.onCancel = subscription.cancel;
  });

  @override
  Future<void> saveCard(StudyFlashcard card) async {
    cards.removeWhere((value) => value.id == card.id);
    cards.add(card);
    _changes.add(List.unmodifiable(cards));
  }

  @override
  Future<void> deleteCard({
    required String userId,
    required String cardId,
  }) async {
    cards.removeWhere((card) => card.id == cardId);
    _changes.add(List.unmodifiable(cards));
  }

  @override
  Future<List<StudyFlashcard>> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async => cards;
}

class _FakeQuizzesRepository implements QuizzesRepository {
  final savedAttempts = <QuizAttempt>[];

  @override
  Stream<List<StudyQuiz>> watchQuizzes(String userId) => Stream.value(const []);

  @override
  Stream<List<QuizAttempt>> watchAttempts(String userId) =>
      Stream.value(const []);

  @override
  String newId(String userId) => 'quiz';

  @override
  QuizAttempt createAttempt({
    required String userId,
    required StudyQuiz quiz,
    required List<int> selectedOptionIndices,
  }) => QuizAttempt(
    id: 'attempt-${savedAttempts.length}',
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
  Future<void> saveAttempt(QuizAttempt attempt) async {
    savedAttempts.add(attempt);
  }

  @override
  Future<StudyQuiz> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async => throw UnimplementedError();
}

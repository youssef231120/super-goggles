import 'package:smart_student_planner/core/ai/ai_study_service.dart';
import 'package:smart_student_planner/features/flashcards/data/datasources/firestore_flashcards_data_source.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';

class FirestoreFlashcardsRepository implements FlashcardsRepository {
  FirestoreFlashcardsRepository({
    required this.dataSource,
    required this.aiStudyService,
  });

  final FirestoreFlashcardsDataSource dataSource;
  final AiStudyService aiStudyService;

  @override
  Stream<List<StudyFlashcard>> watchCards(String userId) =>
      dataSource.watchCards(userId);

  @override
  String newId(String userId) => dataSource.newId(userId);

  @override
  Future<void> saveCard(StudyFlashcard card) => dataSource.save(card);

  @override
  Future<void> deleteCard({
    required String userId,
    required String cardId,
  }) => dataSource.delete(userId: userId, cardId: cardId);

  @override
  Future<List<StudyFlashcard>> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async {
    final suggestions = await aiStudyService.generateFlashcards(
      subjectId: subjectId,
      materialId: materialId,
      languageCode: languageCode,
    );
    final cards = suggestions
        .map(
          (suggestion) => StudyFlashcard(
            id: newId(userId),
            userId: userId,
            subjectId: subjectId,
            subjectName: subjectName,
            question: suggestion.question,
            answer: suggestion.answer,
            reviewStatus: FlashcardReviewStatus.review,
            updatedAt: DateTime.now(),
          ),
        )
        .toList(growable: false);
    for (final card in cards) {
      await saveCard(card);
    }
    return cards;
  }
}

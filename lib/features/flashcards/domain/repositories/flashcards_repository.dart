import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';

abstract interface class FlashcardsRepository {
  Stream<List<StudyFlashcard>> watchCards(String userId);

  String newId(String userId);

  Future<void> saveCard(StudyFlashcard card);

  Future<void> deleteCard({
    required String userId,
    required String cardId,
  });

  Future<List<StudyFlashcard>> generateFromMaterial({
    required String userId,
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  });
}

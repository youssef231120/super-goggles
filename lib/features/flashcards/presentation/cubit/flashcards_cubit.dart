import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:smart_student_planner/features/flashcards/presentation/cubit/flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit({required this.userId, required this.repository})
    : super(const FlashcardsState());

  final String userId;
  final FlashcardsRepository repository;
  StreamSubscription<List<StudyFlashcard>>? _subscription;

  String newId() => repository.newId(userId);

  void watch() {
    emit(FlashcardsState(cards: state.cards, isLoading: true));
    _subscription?.cancel();
    _subscription = repository.watchCards(userId).listen(
      (cards) => emit(FlashcardsState(cards: cards)),
      onError: (Object error, StackTrace stackTrace) {
        emit(FlashcardsState(cards: state.cards, failure: error));
      },
    );
  }

  Future<void> save(StudyFlashcard card) async {
    emit(FlashcardsState(cards: state.cards, isSaving: true));
    try {
      await repository.saveCard(card);
      emit(FlashcardsState(cards: state.cards));
    } catch (error) {
      emit(FlashcardsState(cards: state.cards, failure: error));
      rethrow;
    }
  }

  Future<void> delete(String cardId) async {
    emit(FlashcardsState(cards: state.cards, isSaving: true));
    try {
      await repository.deleteCard(userId: userId, cardId: cardId);
      emit(FlashcardsState(cards: state.cards));
    } catch (error) {
      emit(FlashcardsState(cards: state.cards, failure: error));
      rethrow;
    }
  }

  Future<List<StudyFlashcard>> generate({
    required String subjectId,
    required String subjectName,
    required String materialId,
    required String languageCode,
  }) async {
    emit(FlashcardsState(cards: state.cards, isGenerating: true));
    try {
      final cards = await repository.generateFromMaterial(
        userId: userId,
        subjectId: subjectId,
        subjectName: subjectName,
        materialId: materialId,
        languageCode: languageCode,
      );
      emit(FlashcardsState(cards: state.cards));
      return cards;
    } catch (error) {
      emit(FlashcardsState(cards: state.cards, failure: error));
      rethrow;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

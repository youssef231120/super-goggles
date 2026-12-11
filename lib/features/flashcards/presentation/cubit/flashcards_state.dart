import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.cards = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.isGenerating = false,
    this.failure,
  });

  final List<StudyFlashcard> cards;
  final bool isLoading;
  final bool isSaving;
  final bool isGenerating;
  final Object? failure;

  @override
  List<Object?> get props => [
    cards,
    isLoading,
    isSaving,
    isGenerating,
    failure,
  ];
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/notes/domain/entities/notes_failure.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit({required this.userId, required this.repository})
    : super(const NotesState());

  final String userId;
  final NotesRepository repository;
  StreamSubscription<List<StudyNote>>? _subscription;

  void watch() {
    _subscription?.cancel();
    emit(state.copyWith(status: NotesLoadStatus.loading, clearFailure: true));
    _subscription = repository
        .watchNotes(userId)
        .listen(
          (notes) => emit(
            state.copyWith(
              status: NotesLoadStatus.success,
              notes: notes,
              clearFailure: true,
            ),
          ),
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('Notes watch failed: $error');
            emit(
              state.copyWith(
                status: NotesLoadStatus.failure,
                failureCode: _failureCode(error),
              ),
            );
          },
        );
  }

  Future<void> saveNote(StudyNote note) async {
    emit(state.copyWith(isSaving: true, clearFailure: true));
    try {
      final normalized = note.copyWith(
        userId: userId,
        title: note.title.trim(),
        content: note.content.trim(),
      );
      await repository.saveNote(normalized);
      final updatedList = state.notes.toList();
      final existingIndex = updatedList.indexWhere(
        (existing) => existing.id == normalized.id,
      );
      if (existingIndex == -1) {
        updatedList.insert(0, normalized);
      } else {
        updatedList[existingIndex] = normalized;
      }
      if (!isClosed) {
        emit(
          state.copyWith(
            notes: updatedList,
            isSaving: false,
            clearFailure: true,
          ),
        );
      }
    } on Object catch (error) {
      debugPrint('Notes save failed: $error');
      if (!isClosed) {
        emit(
          state.copyWith(isSaving: false, failureCode: _failureCode(error)),
        );
      }
      rethrow;
    }
  }

  Future<void> deleteNote(String noteId) async {
    emit(state.copyWith(isSaving: true, clearFailure: true));
    try {
      await repository.deleteNote(userId: userId, noteId: noteId);
      if (!isClosed) {
        emit(
          state.copyWith(
            notes: state.notes
                .where((existing) => existing.id != noteId)
                .toList(growable: false),
            isSaving: false,
            clearFailure: true,
          ),
        );
      }
    } on Object catch (error) {
      debugPrint('Notes delete failed: $error');
      if (!isClosed) {
        emit(
          state.copyWith(isSaving: false, failureCode: _failureCode(error)),
        );
      }
      rethrow;
    }
  }

  static NotesFailureCode _failureCode(Object error) {
    if (error is NotesFailure) return error.code;
    if (error is ArgumentError) return NotesFailureCode.invalidInput;
    return NotesFailureCode.unknown;
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

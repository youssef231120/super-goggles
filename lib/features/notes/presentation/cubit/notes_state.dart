import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/notes/domain/entities/notes_failure.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';

enum NotesLoadStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesLoadStatus.initial,
    this.notes = const [],
    this.isSaving = false,
    this.failureCode,
  });

  final NotesLoadStatus status;
  final List<StudyNote> notes;
  final bool isSaving;
  final NotesFailureCode? failureCode;

  NotesState copyWith({
    NotesLoadStatus? status,
    List<StudyNote>? notes,
    bool? isSaving,
    NotesFailureCode? failureCode,
    bool clearFailure = false,
  }) => NotesState(
    status: status ?? this.status,
    notes: notes ?? this.notes,
    isSaving: isSaving ?? this.isSaving,
    failureCode: clearFailure ? null : failureCode ?? this.failureCode,
  );

  @override
  List<Object?> get props => [status, notes, isSaving, failureCode];
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/notes/domain/entities/notes_failure.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_state.dart';

void main() {
  group('NotesCubit', () {
    late _FakeNotesRepository repository;
    late NotesCubit cubit;

    setUp(() {
      repository = _FakeNotesRepository();
      cubit = NotesCubit(userId: 'user-1', repository: repository);
    });

    tearDown(() async {
      await cubit.close();
      await repository.close();
    });

    test('emits loading then empty success state', () async {
      cubit.watch();
      expect(cubit.state.status, NotesLoadStatus.loading);

      repository.emitNotes(const []);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, NotesLoadStatus.success);
      expect(cubit.state.notes, isEmpty);
    });

    test('creates, updates, and deletes notes', () async {
      cubit.watch();
      repository.emitNotes(const []);
      await Future<void>.delayed(Duration.zero);

      final created = StudyNote(
        id: repository.newId('user-1'),
        userId: 'user-1',
        title: 'Biology Chapter 3',
        content: 'Review cell respiration steps.',
      );
      await cubit.saveNote(created);
      expect(cubit.state.notes, hasLength(1));
      expect(cubit.state.notes.single.title, 'Biology Chapter 3');
      expect(cubit.state.isSaving, isFalse);

      final updated = created.copyWith(
        title: 'Biology Chapter 3 (Updated)',
        content: 'Review glycolysis and Krebs cycle.',
      );
      await cubit.saveNote(updated);
      expect(cubit.state.notes, hasLength(1));
      expect(cubit.state.notes.single.title, 'Biology Chapter 3 (Updated)');

      await cubit.deleteNote(created.id);
      expect(cubit.state.notes, isEmpty);
      expect(cubit.state.isSaving, isFalse);
    });

    test('emits failure state when notes stream errors', () async {
      cubit.watch();
      repository.emitError(const NotesFailure(NotesFailureCode.network));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, NotesLoadStatus.failure);
      expect(cubit.state.failureCode, NotesFailureCode.network);
    });

    test('rethrows and resets isSaving when save or delete fails', () async {
      cubit.watch();
      repository.emitNotes(const []);
      await Future<void>.delayed(Duration.zero);

      repository.writeFailure = const NotesFailure(
        NotesFailureCode.permissionDenied,
      );
      await expectLater(
        cubit.saveNote(
          const StudyNote(
            id: 'n1',
            userId: 'user-1',
            title: 'Test',
            content: 'Body',
          ),
        ),
        throwsA(isA<NotesFailure>()),
      );
      expect(cubit.state.isSaving, isFalse);
      expect(cubit.state.failureCode, NotesFailureCode.permissionDenied);
    });
  });
}

class _FakeNotesRepository implements NotesRepository {
  int _nextId = 0;
  final List<StudyNote> _items = [];
  final _controller = StreamController<List<StudyNote>>.broadcast(sync: true);
  NotesFailure? writeFailure;

  @override
  String newId(String userId) => 'note-${_nextId++}';

  @override
  Stream<List<StudyNote>> watchNotes(String userId) => _controller.stream;

  @override
  Future<void> saveNote(StudyNote note) async {
    final failure = writeFailure;
    if (failure != null) throw failure;
    _items.removeWhere((item) => item.id == note.id);
    _items.insert(0, note);
    _controller.add(List.unmodifiable(_items));
  }

  @override
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    final failure = writeFailure;
    if (failure != null) throw failure;
    _items.removeWhere((item) => item.id == noteId);
    _controller.add(List.unmodifiable(_items));
  }

  void emitNotes(List<StudyNote> notes) {
    _items
      ..clear()
      ..addAll(notes);
    _controller.add(List.unmodifiable(_items));
  }

  void emitError(Object error) {
    _controller.addError(error);
  }

  Future<void> close() => _controller.close();
}

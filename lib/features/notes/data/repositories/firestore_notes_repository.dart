import 'package:smart_student_planner/features/notes/data/datasources/notes_data_source.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';

class FirestoreNotesRepository implements NotesRepository {
  const FirestoreNotesRepository(this._dataSource);

  final NotesDataSource _dataSource;

  @override
  String newId(String userId) => _dataSource.newId(userId);

  @override
  Stream<List<StudyNote>> watchNotes(String userId) =>
      _dataSource.watchNotes(userId);

  @override
  Future<void> saveNote(StudyNote note) => _dataSource.saveNote(note);

  @override
  Future<void> deleteNote({required String userId, required String noteId}) =>
      _dataSource.deleteNote(userId: userId, noteId: noteId);
}

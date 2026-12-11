import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';

abstract interface class NotesDataSource {
  String newId(String userId);

  Stream<List<StudyNote>> watchNotes(String userId);

  Future<void> saveNote(StudyNote note);

  Future<void> deleteNote({required String userId, required String noteId});
}

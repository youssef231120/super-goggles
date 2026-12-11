import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/notes/data/datasources/notes_data_source.dart';
import 'package:smart_student_planner/features/notes/data/models/study_note_model.dart';
import 'package:smart_student_planner/features/notes/domain/entities/notes_failure.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';

/// Cloud Firestore implementation for user-scoped study notes (`users/{uid}/notes`).
class FirestoreNotesDataSource implements NotesDataSource {
  FirestoreNotesDataSource(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _collection(String userId) =>
      _firestore.collection('users').doc(userId).collection('notes');

  void _requireOwner(String userId) {
    if (userId.isEmpty || _auth.currentUser?.uid != userId) {
      throw const NotesFailure(NotesFailureCode.unauthenticated);
    }
  }

  @override
  String newId(String userId) => _collection(userId).doc().id;

  @override
  Stream<List<StudyNote>> watchNotes(String userId) {
    if (userId.isEmpty || _auth.currentUser?.uid != userId) {
      return Stream<List<StudyNote>>.error(
        const NotesFailure(NotesFailureCode.unauthenticated),
      );
    }

    return _collection(userId)
        .snapshots()
        .map<List<StudyNote>>((snapshot) {
          final notes = snapshot.docs
              .map<StudyNote>(
                (doc) => StudyNoteModel.fromMap(
                  id: doc.id,
                  fallbackUserId: userId,
                  data: doc.data(),
                ),
              )
              .toList(growable: false)
            ..sort(_compareNotes);
          return notes;
        })
        .transform(
          StreamTransformer<List<StudyNote>, List<StudyNote>>.fromHandlers(
            handleError: (error, stackTrace, sink) {
              if (error is NotesFailure) {
                sink.addError(error, stackTrace);
              } else if (error is FirebaseException) {
                _logFirestoreError('notes watch', error);
                sink.addError(_mapFirestoreError(error), stackTrace);
              } else {
                debugPrint('Notes stream failed: $error');
                sink.addError(
                  const NotesFailure(NotesFailureCode.unknown),
                  stackTrace,
                );
              }
            },
          ),
        );
  }

  @override
  Future<void> saveNote(StudyNote note) async {
    _requireOwner(note.userId);
    if (note.id.isEmpty ||
        note.title.trim().isEmpty ||
        note.content.trim().isEmpty) {
      throw const NotesFailure(NotesFailureCode.invalidInput);
    }

    try {
      final document = _collection(note.userId).doc(note.id);
      final data = <String, Object?>{
        ...StudyNoteModel.fromEntity(note).toFirestoreData(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(document);
        if (!snapshot.exists) {
          data['createdAt'] = FieldValue.serverTimestamp();
        }
        transaction.set(document, data, SetOptions(merge: true));
      });
    } on FirebaseException catch (error) {
      _logFirestoreError('note save', error);
      throw _mapFirestoreError(error);
    }
  }

  @override
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    _requireOwner(userId);
    if (noteId.isEmpty) {
      throw const NotesFailure(NotesFailureCode.invalidInput);
    }
    try {
      await _collection(userId).doc(noteId).delete();
    } on FirebaseException catch (error) {
      _logFirestoreError('note deletion', error);
      throw _mapFirestoreError(error);
    }
  }

  static int _compareNotes(StudyNote left, StudyNote right) {
    final leftTime =
        left.updatedAt ?? left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final rightTime =
        right.updatedAt ??
        right.createdAt ??
        DateTime.fromMillisecondsSinceEpoch(0);
    return rightTime.compareTo(leftTime);
  }

  static NotesFailure _mapFirestoreError(FirebaseException error) =>
      NotesFailure(switch (error.code) {
        'unauthenticated' => NotesFailureCode.unauthenticated,
        'permission-denied' => NotesFailureCode.permissionDenied,
        'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' => NotesFailureCode.network,
        _ => NotesFailureCode.unknown,
      });

  static void _logFirestoreError(String operation, FirebaseException error) {
    debugPrint(
      'Cloud Firestore $operation failed: '
      'code=${error.code}, message=${error.message}',
    );
  }
}

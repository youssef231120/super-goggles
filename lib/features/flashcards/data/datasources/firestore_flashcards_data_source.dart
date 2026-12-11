import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';

class FirestoreFlashcardsDataSource {
  FirestoreFlashcardsDataSource(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String newId(String userId) {
    _requireOwner(userId);
    return _cards(userId).doc().id;
  }

  Stream<List<StudyFlashcard>> watchCards(String userId) {
    _requireOwner(userId);
    return _cards(userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_fromDocument)
              .toList(growable: false)
            ..sort((first, second) => second.updatedAt.compareTo(first.updatedAt)),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Flashcards stream failed: $error');
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  Future<void> save(StudyFlashcard card) async {
    _requireOwner(card.userId);
    final reference = _cards(card.userId).doc(card.id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      transaction.set(reference, {
        'userId': card.userId,
        'subjectId': card.subjectId,
        'subjectName': card.subjectName,
        'question': card.question,
        'answer': card.answer,
        'reviewStatus': card.reviewStatus.name,
        'updatedAt': FieldValue.serverTimestamp(),
        if (!snapshot.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> delete({
    required String userId,
    required String cardId,
  }) async {
    _requireOwner(userId);
    await _cards(userId).doc(cardId).delete();
  }

  CollectionReference<Map<String, dynamic>> _cards(String userId) => _firestore
      .collection('users')
      .doc(userId)
      .collection('flashcards');

  StudyFlashcard _fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return StudyFlashcard(
      id: document.id,
      userId: data['userId'] as String,
      subjectId: data['subjectId'] as String,
      subjectName: data['subjectName'] as String? ?? '',
      question: data['question'] as String,
      answer: data['answer'] as String,
      reviewStatus: data['reviewStatus'] == 'known'
          ? FlashcardReviewStatus.known
          : FlashcardReviewStatus.review,
      updatedAt: switch (data['updatedAt']) {
        Timestamp timestamp => timestamp.toDate(),
        DateTime dateTime => dateTime,
        _ => DateTime.now(),
      },
    );
  }

  void _requireOwner(String userId) {
    if (_auth.currentUser?.uid != userId) {
      throw StateError('Flashcards require their authenticated owner.');
    }
  }
}

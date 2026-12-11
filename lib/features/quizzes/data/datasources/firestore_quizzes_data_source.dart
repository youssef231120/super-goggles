import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';

class FirestoreQuizzesDataSource {
  FirestoreQuizzesDataSource(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String newId(String userId, String collection) {
    _requireOwner(userId);
    return _collection(userId, collection).doc().id;
  }

  Stream<List<StudyQuiz>> watchQuizzes(String userId) {
    _requireOwner(userId);
    return _collection(userId, 'quizzes')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_quizFromDocument)
              .toList(growable: false)
            ..sort((first, second) => second.updatedAt.compareTo(first.updatedAt)),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Quiz stream failed: $error');
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  Stream<List<QuizAttempt>> watchAttempts(String userId) {
    _requireOwner(userId);
    return _collection(userId, 'quiz_attempts')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_attemptFromDocument)
              .toList(growable: false)
            ..sort(
              (first, second) =>
                  second.completedAt.compareTo(first.completedAt),
            ),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Quiz attempt stream failed: $error');
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  Future<void> saveQuiz(StudyQuiz quiz) async {
    _requireOwner(quiz.userId);
    final reference = _collection(quiz.userId, 'quizzes').doc(quiz.id);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      transaction.set(reference, {
        'userId': quiz.userId,
        'subjectId': quiz.subjectId,
        'subjectName': quiz.subjectName,
        'title': quiz.title,
        'sourceMaterialId': quiz.sourceMaterialId,
        'questions': quiz.questions
            .map(
              (question) => {
                'question': question.question,
                'options': question.options,
                'correctOptionIndex': question.correctOptionIndex,
                'explanation': question.explanation,
              },
            )
            .toList(growable: false),
        'updatedAt': FieldValue.serverTimestamp(),
        if (!snapshot.exists) 'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  Future<void> deleteQuiz({
    required String userId,
    required String quizId,
  }) async {
    _requireOwner(userId);
    await _collection(userId, 'quizzes').doc(quizId).delete();
  }

  Future<void> saveAttempt(QuizAttempt attempt) async {
    _requireOwner(attempt.userId);
    await _collection(attempt.userId, 'quiz_attempts')
        .doc(attempt.id)
        .set({
          'userId': attempt.userId,
          'quizId': attempt.quizId,
          'subjectId': attempt.subjectId,
          'score': attempt.score,
          'total': attempt.total,
          'selectedOptionIndices': attempt.selectedOptionIndices,
          'completedAt': Timestamp.fromDate(attempt.completedAt),
        });
  }

  CollectionReference<Map<String, dynamic>> _collection(
    String userId,
    String name,
  ) => _firestore.collection('users').doc(userId).collection(name);

  StudyQuiz _quizFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final rawQuestions = data['questions'];
    final questions = rawQuestions is List
        ? rawQuestions
              .whereType<Map>()
              .map((raw) {
                final item = Map<String, dynamic>.from(raw);
                final options = item['options'] as List? ?? const [];
                return StudyQuizQuestion(
                  question: item['question'] as String? ?? '',
                  options: options.whereType<String>().toList(growable: false),
                  correctOptionIndex:
                      (item['correctOptionIndex'] as num?)?.toInt() ?? 0,
                  explanation: item['explanation'] as String? ?? '',
                );
              })
              .toList(growable: false)
        : const <StudyQuizQuestion>[];
    return StudyQuiz(
      id: document.id,
      userId: data['userId'] as String,
      subjectId: data['subjectId'] as String,
      subjectName: data['subjectName'] as String? ?? '',
      title: data['title'] as String,
      questions: questions,
      updatedAt: _dateTime(data['updatedAt']),
      sourceMaterialId: data['sourceMaterialId'] as String?,
    );
  }

  QuizAttempt _attemptFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final indices = data['selectedOptionIndices'] as List? ?? const [];
    return QuizAttempt(
      id: document.id,
      userId: data['userId'] as String,
      quizId: data['quizId'] as String,
      subjectId: data['subjectId'] as String,
      score: (data['score'] as num).toInt(),
      total: (data['total'] as num).toInt(),
      selectedOptionIndices: indices
          .map((index) => (index as num).toInt())
          .toList(growable: false),
      completedAt: _dateTime(data['completedAt']),
    );
  }

  DateTime _dateTime(Object? value) => switch (value) {
    Timestamp timestamp => timestamp.toDate(),
    DateTime dateTime => dateTime,
    _ => DateTime.now(),
  };

  void _requireOwner(String userId) {
    if (_auth.currentUser?.uid != userId) {
      throw StateError('Quiz data requires its authenticated owner.');
    }
  }
}

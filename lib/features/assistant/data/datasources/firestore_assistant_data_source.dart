import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';

class FirestoreAssistantDataSource {
  FirestoreAssistantDataSource(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String newConversationId(String userId) {
    _requireOwner(userId);
    return _conversations(userId).doc().id;
  }

  Stream<List<StudyConversation>> watchConversations(String userId) {
    _requireOwner(userId);
    return _conversations(userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_conversationFromDocument)
              .toList(growable: false),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Assistant conversation stream failed: $error');
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  Stream<List<StudyMessage>> watchMessages({
    required String userId,
    required String conversationId,
  }) {
    _requireOwner(userId);
    return _messages(userId, conversationId)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_messageFromDocument)
              .toList(growable: false),
        )
        .handleError((Object error, StackTrace stackTrace) {
          debugPrint('Assistant message stream failed: $error');
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  Future<StudyConversation> createConversation({
    required String userId,
    required String subjectId,
    required String subjectName,
  }) async {
    _requireOwner(userId);
    final document = _conversations(userId).doc();
    final now = DateTime.now();
    final conversation = StudyConversation(
      id: document.id,
      userId: userId,
      subjectId: subjectId,
      subjectName: subjectName,
      title: subjectName,
      updatedAt: now,
    );
    await document.set({
      'userId': userId,
      'subjectId': subjectId,
      'subjectName': subjectName,
      'title': subjectName,
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });
    return conversation;
  }

  Future<StudyMessage> saveMessage({
    required String userId,
    required String conversationId,
    required StudyMessageRole role,
    required String content,
    String? title,
  }) async {
    _requireOwner(userId);
    final now = DateTime.now();
    final document = _messages(userId, conversationId).doc();
    final batch = _firestore.batch()
      ..set(document, {
        'userId': userId,
        'role': role.name,
        'content': content,
        'createdAt': Timestamp.fromDate(now),
      })
      ..set(
        _conversations(userId).doc(conversationId),
        {
          'userId': userId,
          'updatedAt': Timestamp.fromDate(now),
          'title': ?title,
        },
        SetOptions(merge: true),
      );
    await batch.commit();
    return StudyMessage(
      id: document.id,
      role: role,
      content: content,
      createdAt: now,
    );
  }

  Future<void> deleteConversation({
    required String userId,
    required String conversationId,
  }) async {
    _requireOwner(userId);
    final conversation = _conversations(userId).doc(conversationId);
    while (true) {
      final messages = await _messages(userId, conversationId).limit(400).get();
      if (messages.docs.isEmpty) break;
      final batch = _firestore.batch();
      for (final message in messages.docs) {
        batch.delete(message.reference);
      }
      await batch.commit();
    }
    final batch = _firestore.batch();
    batch.delete(conversation);
    await batch.commit();
  }

  CollectionReference<Map<String, dynamic>> _conversations(String userId) =>
      _firestore
          .collection('users')
          .doc(userId)
          .collection('assistant_conversations');

  CollectionReference<Map<String, dynamic>> _messages(
    String userId,
    String conversationId,
  ) => _conversations(userId).doc(conversationId).collection('messages');

  StudyConversation _conversationFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return StudyConversation(
      id: document.id,
      userId: data['userId'] as String,
      subjectId: data['subjectId'] as String,
      subjectName: data['subjectName'] as String,
      title: data['title'] as String,
      updatedAt: _dateTime(data['updatedAt']),
    );
  }

  StudyMessage _messageFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return StudyMessage(
      id: document.id,
      role: data['role'] == 'assistant'
          ? StudyMessageRole.assistant
          : StudyMessageRole.user,
      content: data['content'] as String,
      createdAt: _dateTime(data['createdAt']),
    );
  }

  DateTime _dateTime(Object? value) => switch (value) {
    Timestamp timestamp => timestamp.toDate(),
    DateTime dateTime => dateTime,
    _ => DateTime.now(),
  };

  void _requireOwner(String userId) {
    if (_auth.currentUser?.uid != userId) {
      throw StateError('Assistant data requires its authenticated owner.');
    }
  }
}

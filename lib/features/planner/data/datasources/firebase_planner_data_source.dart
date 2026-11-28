import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/planner/data/datasources/planner_data_source.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';

class FirebasePlannerDataSource implements PlannerDataSource {
  FirebasePlannerDataSource(this._firestore, this._storage, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  @override
  String newId(String userId, PlannerKind kind) =>
      _collection(userId, kind).doc().id;

  @override
  Stream<List<PlannerItem>> watchItems(String userId) {
    if (_auth.currentUser?.uid != userId) {
      return Stream<List<PlannerItem>>.error(
        FirebaseException(
          plugin: 'cloud_firestore',
          code: 'unauthenticated',
          message: 'Planner data requires the authenticated Firebase user.',
        ),
      );
    }
    final controller = StreamController<List<PlannerItem>>();
    final itemsByKind = <PlannerKind, List<PlannerItem>>{};
    final subscriptions =
        <StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>[];
    for (final kind in PlannerKind.values) {
      final subscription = _collection(userId, kind).snapshots().listen(
        (snapshot) {
          itemsByKind[kind] = snapshot.docs
              .map((document) => _fromDocument(kind, document))
              .toList(growable: false);
          if (itemsByKind.length == PlannerKind.values.length) {
            final items =
                itemsByKind.values
                    .expand((group) => group)
                    .toList(growable: false)
                  ..sort(_compareItems);
            controller.add(items);
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Planner stream failed: $error');
          controller.addError(error, stackTrace);
        },
      );
      subscriptions.add(subscription);
    }

    controller.onCancel = () async {
      await Future.wait(
        subscriptions.map((subscription) => subscription.cancel()),
      );
    };
    return controller.stream;
  }

  @override
  Future<void> save(PlannerItem item) async {
    if (item.userId.isEmpty ||
        item.id.isEmpty ||
        _auth.currentUser?.uid != item.userId) {
      throw ArgumentError(
        'A planner item requires an authenticated user and id.',
      );
    }
    final document = _collection(item.userId, item.kind).doc(item.id);
    final data = _toMap(item);
    data['updatedAt'] = FieldValue.serverTimestamp();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(document);
      if (!snapshot.exists) {
        data['createdAt'] = FieldValue.serverTimestamp();
      }
      transaction.set(document, data, SetOptions(merge: true));
    });
  }

  @override
  Future<void> delete(PlannerItem item) async {
    if (_auth.currentUser?.uid != item.userId) {
      throw ArgumentError('Planner data can only be deleted by its owner.');
    }
    final reference = _collection(item.userId, item.kind).doc(item.id);
    for (final attachment in item.attachments) {
      await _storage.ref(attachment.storagePath).delete();
    }
    await reference.delete();
  }

  @override
  Future<void> deleteAttachment({
    required String userId,
    required PlannerAttachment attachment,
  }) async {
    if (_auth.currentUser?.uid != userId ||
        !attachment.storagePath.startsWith('users/$userId/')) {
      throw ArgumentError('Files can only be deleted by their owner.');
    }
    await _storage.ref(attachment.storagePath).delete();
  }

  @override
  Future<PlannerAttachment> uploadAttachment({
    required String userId,
    required PlannerKind kind,
    required String itemId,
    required PlatformFile file,
    void Function(double progress)? onProgress,
  }) async {
    if (_auth.currentUser?.uid != userId) {
      throw ArgumentError('Files can only be uploaded to the owner account.');
    }
    final size = await file.length();
    if (size == null || size == 0) {
      throw ArgumentError('The selected file could not be read.');
    }
    if (size > 10 * 1024 * 1024) {
      throw ArgumentError('The selected file exceeds the 10 MB limit.');
    }
    final bytes = await file.readAsBytes();

    final contentType = _contentType(file.name);
    if (contentType == null) {
      throw ArgumentError('This file type is not supported.');
    }
    final safeFileName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final path =
        'users/$userId/${_collectionName(kind)}/$itemId/'
        '${DateTime.now().microsecondsSinceEpoch}_$safeFileName';
    final task = _storage
        .ref(path)
        .putData(
          bytes,
          SettableMetadata(
            contentType: contentType,
            customMetadata: {'ownerId': userId},
          ),
        );
    final progressSubscription = task.snapshotEvents.listen((snapshot) {
      if (snapshot.totalBytes > 0) {
        onProgress?.call(snapshot.bytesTransferred / snapshot.totalBytes);
      }
    });
    try {
      final snapshot = await task;
      final url = await snapshot.ref.getDownloadURL();
      return PlannerAttachment(
        name: file.name,
        storagePath: path,
        downloadUrl: url,
        size: size,
        contentType: contentType,
      );
    } finally {
      await progressSubscription.cancel();
    }
  }

  CollectionReference<Map<String, dynamic>> _collection(
    String userId,
    PlannerKind kind,
  ) => _firestore
      .collection('users')
      .doc(userId)
      .collection(_collectionName(kind));

  String _collectionName(PlannerKind kind) => switch (kind) {
    PlannerKind.task => 'tasks',
    PlannerKind.lecture => 'lectures',
    PlannerKind.assignment => 'assignments',
    PlannerKind.appointment => 'appointments',
    PlannerKind.subject => 'subjects',
    PlannerKind.studyMaterial => 'study_materials',
  };

  PlannerItem _fromDocument(
    PlannerKind kind,
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    DateTime? readDate(Object? value) => switch (value) {
      Timestamp timestamp => timestamp.toDate(),
      DateTime dateTime => dateTime,
      _ => null,
    };
    final rawAttachments = data['attachments'];
    final attachments = rawAttachments is List
        ? rawAttachments
              .whereType<Map>()
              .map(
                (value) =>
                    PlannerAttachment.fromMap(Map<String, dynamic>.from(value)),
              )
              .toList(growable: false)
        : const <PlannerAttachment>[];

    return PlannerItem(
      id: document.id,
      userId: data['userId'] as String,
      kind: kind,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      priority: PlannerPriority.values.firstWhere(
        (value) => value.name == data['priority'],
        orElse: () => PlannerPriority.medium,
      ),
      status: data['status'] as String? ?? 'planned',
      dateTime: readDate(data['dateTime']),
      endDateTime: readDate(data['endDateTime']),
      subjectId: data['subjectId'] as String?,
      subjectName: data['subjectName'] as String?,
      lecturer: data['lecturer'] as String?,
      location: data['location'] as String?,
      colorValue: (data['colorValue'] as num?)?.toInt(),
      attachments: attachments,
      createdAt: readDate(data['createdAt']),
      updatedAt: readDate(data['updatedAt']),
    );
  }

  Map<String, Object?> _toMap(PlannerItem item) => {
    'id': item.id,
    'userId': item.userId,
    'title': item.title.trim(),
    'description': item.description.trim(),
    'priority': item.priority.name,
    'status': item.status,
    'dateTime': item.dateTime == null
        ? null
        : Timestamp.fromDate(item.dateTime!),
    'dueDate':
        item.dateTime == null ||
            (item.kind != PlannerKind.task &&
                item.kind != PlannerKind.assignment)
        ? null
        : Timestamp.fromDate(
            DateTime(
              item.dateTime!.year,
              item.dateTime!.month,
              item.dateTime!.day,
            ),
          ),
    'dueTime': item.dateTime == null
        ? null
        : '${item.dateTime!.hour.toString().padLeft(2, '0')}:'
              '${item.dateTime!.minute.toString().padLeft(2, '0')}',
    'endDateTime': item.endDateTime == null
        ? null
        : Timestamp.fromDate(item.endDateTime!),
    'subjectId': item.subjectId,
    'subjectName': item.subjectName,
    'lecturer': item.lecturer,
    'location': item.location,
    'colorValue': item.colorValue,
    'attachments': item.attachments.map((file) => file.toMap()).toList(),
  };

  int _compareItems(PlannerItem left, PlannerItem right) {
    final leftDate = left.dateTime ?? DateTime.utc(9999);
    final rightDate = right.dateTime ?? DateTime.utc(9999);
    return leftDate.compareTo(rightDate);
  }

  String? _contentType(String name) => switch (name
      .split('.')
      .last
      .toLowerCase()) {
    'pdf' => 'application/pdf',
    'doc' => 'application/msword',
    'docx' =>
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'ppt' => 'application/vnd.ms-powerpoint',
    'pptx' => 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'png' => 'image/png',
    'jpg' || 'jpeg' => 'image/jpeg',
    'webp' => 'image/webp',
    _ => null,
  };
}

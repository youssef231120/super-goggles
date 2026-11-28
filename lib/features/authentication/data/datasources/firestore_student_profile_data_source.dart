import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/student_profile_data_source.dart';
import 'package:smart_student_planner/features/authentication/data/models/user_profile_model.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/profile_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';

class FirestoreStudentProfileDataSource implements StudentProfileDataSource {
  const FirestoreStudentProfileDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Future<StudentProfile?> getForUser(String userId) async {
    try {
      final snapshot = await _users.doc(userId).get();
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) {
        throw const ProfileFailure(ProfileFailureCode.unknown);
      }
      final parsedProfile = UserProfileModel.fromJson(data);
      final profile = snapshot.metadata.isFromCache
          ? parsedProfile.asOfflineCache()
          : parsedProfile;
      if (profile.userId != userId) {
        throw const ProfileFailure(ProfileFailureCode.unknown);
      }
      return profile;
    } on ProfileFailure {
      rethrow;
    } on FormatException {
      throw const ProfileFailure(ProfileFailureCode.unknown);
    } on TypeError {
      throw const ProfileFailure(ProfileFailureCode.unknown);
    } on FirebaseException catch (error) {
      _logFirestoreError('profile read', error);
      throw _mapFirestoreError(error);
    }
  }

  @override
  Future<bool> exists(String userId) async {
    try {
      final snapshot = await _users.doc(userId).get();
      return snapshot.exists;
    } on FirebaseException catch (error) {
      _logFirestoreError('profile existence check', error);
      throw _mapFirestoreError(error);
    }
  }

  @override
  Future<void> create(StudentProfile profile) async {
    try {
      final reference = _users.doc(profile.userId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        if (snapshot.exists) {
          throw const ProfileFailure(ProfileFailureCode.unknown);
        }
        transaction.set(reference, {
          ..._profileData(profile),
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (error) {
      _logFirestoreError('profile creation', error);
      throw _mapFirestoreError(error);
    }
  }

  @override
  Future<void> update(StudentProfile profile) async {
    try {
      final reference = _users.doc(profile.userId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(reference);
        if (!snapshot.exists) {
          throw const ProfileFailure(ProfileFailureCode.unknown);
        }
        transaction.set(reference, {
          ..._profileData(profile),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
    } on FirebaseException catch (error) {
      _logFirestoreError('profile update', error);
      throw _mapFirestoreError(error);
    }
  }

  @override
  Future<void> delete(String userId) async {
    try {
      await _users.doc(userId).delete();
    } on FirebaseException catch (error) {
      _logFirestoreError('profile deletion', error);
      throw _mapFirestoreError(error);
    }
  }

  Map<String, Object?> _profileData(StudentProfile profile) => {
    'userId': profile.userId,
    'fullName': profile.fullName,
    'email': profile.email,
    'profileImage': profile.profileImage,
    'university': profile.university,
    'department': profile.department,
    'academicYear': profile.academicYear,
    'preferredStudyTime': profile.preferredStudyTime?.name,
    'studyGoals': profile.studyGoals,
    'language': profile.language,
    'theme': profile.theme,
  };

  ProfileFailure _mapFirestoreError(FirebaseException error) =>
      ProfileFailure(switch (error.code) {
        'unauthenticated' => ProfileFailureCode.unauthenticated,
        'permission-denied' => ProfileFailureCode.permissionDenied,
        'unavailable' ||
        'deadline-exceeded' ||
        'network-request-failed' => ProfileFailureCode.network,
        'failed-precondition' ||
        'not-found' => ProfileFailureCode.configurationRequired,
        _ => ProfileFailureCode.unknown,
      });

  void _logFirestoreError(String operation, FirebaseException error) {
    debugPrint(
      'Cloud Firestore $operation failed: '
      'code=${error.code}, message=${error.message}',
    );
  }
}

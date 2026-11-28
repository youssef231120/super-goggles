import 'package:smart_student_planner/features/authentication/data/datasources/student_profile_data_source.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/student_profile_cache.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/profile_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/student_profile_repository.dart';

class FirestoreStudentProfileRepository implements StudentProfileRepository {
  const FirestoreStudentProfileRepository({
    required this._dataSource,
    required this._cache,
  });

  final StudentProfileDataSource _dataSource;
  final StudentProfileCache _cache;

  @override
  Future<StudentProfile?> getForUser(String userId) async {
    try {
      final profile = await _dataSource.getForUser(userId);
      if (profile == null) {
        await _cache.remove(userId);
        return null;
      }
      await _cache.put(profile);
      return profile;
    } on ProfileFailure {
      final cachedProfile = await _readCache(userId);
      if (cachedProfile != null) return cachedProfile.asOfflineCache();
      rethrow;
    }
  }

  @override
  Future<bool> exists(String userId) async {
    try {
      final exists = await _dataSource.exists(userId);
      if (!exists) await _cache.remove(userId);
      return exists;
    } on ProfileFailure {
      if (await _readCache(userId) != null) return true;
      rethrow;
    }
  }

  @override
  Future<void> create(StudentProfile profile) async {
    _validateUserId(profile);
    await _dataSource.create(profile);
    await _cache.put(profile);
  }

  @override
  Future<void> update(StudentProfile profile) async {
    _validateUserId(profile);
    await _dataSource.update(profile);
    await _cache.put(profile);
  }

  @override
  Future<void> delete(String userId) async {
    await _dataSource.delete(userId);
    await _cache.remove(userId);
  }

  void _validateUserId(StudentProfile profile) {
    if (profile.userId.isEmpty) {
      throw const ProfileFailure(ProfileFailureCode.unauthenticated);
    }
  }

  Future<StudentProfile?> _readCache(String userId) async {
    try {
      return await _cache.get(userId);
    } on FormatException {
      throw const ProfileFailure(ProfileFailureCode.unknown);
    } on TypeError {
      throw const ProfileFailure(ProfileFailureCode.unknown);
    }
  }
}

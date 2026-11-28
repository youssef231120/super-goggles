import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/student_profile_data_source.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/firestore_student_profile_repository.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/student_profile_cache.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/profile_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';

void main() {
  late _FakeProfileDataSource dataSource;
  late _FakeProfileCache cache;
  late FirestoreStudentProfileRepository repository;

  setUp(() {
    dataSource = _FakeProfileDataSource();
    cache = _FakeProfileCache();
    repository = FirestoreStudentProfileRepository(
      dataSource: dataSource,
      cache: cache,
    );
  });

  test('creates and retrieves a profile from the cloud source', () async {
    await repository.create(_profile);

    expect(dataSource.created.single, _profile);
    expect(cache.profiles[_profile.userId], _profile);
    final cached = await repository.getForUser(_profile.userId);
    expect(cached, isNotNull);
    expect(cached!.isFromOfflineCache, isFalse);
    expect(await repository.exists(_profile.userId), isTrue);
  });

  test('updates and deletes the cloud profile and local cache', () async {
    await repository.create(_profile);
    final updated = _profileWithName('Alexandra Morgan');

    await repository.update(updated);
    expect(dataSource.updated.single, updated);
    expect(cache.profiles[_profile.userId], updated);

    await repository.delete(_profile.userId);
    expect(dataSource.deleted, [_profile.userId]);
    expect(cache.profiles, isEmpty);
    expect(await repository.getForUser(_profile.userId), isNull);
  });

  test(
    'falls back to the last cached profile when cloud is unavailable',
    () async {
      await cache.put(_profile);
      dataSource.failure = const ProfileFailure(ProfileFailureCode.network);

      final cached = await repository.getForUser(_profile.userId);
      expect(cached, isNotNull);
      expect(cached!.isFromOfflineCache, isTrue);
      expect(await repository.exists(_profile.userId), isTrue);
    },
  );

  test(
    'does not treat a missing cloud profile as an offline cache hit',
    () async {
      await cache.put(_profile);

      expect(await repository.getForUser(_profile.userId), isNull);
      expect(cache.profiles, isEmpty);
    },
  );

  test('rejects a profile without a Firebase UID', () async {
    final invalid = _profileWithName('No UID', userId: '');

    await expectLater(
      repository.create(invalid),
      throwsA(
        isA<ProfileFailure>().having(
          (failure) => failure.code,
          'code',
          ProfileFailureCode.unauthenticated,
        ),
      ),
    );
    expect(dataSource.created, isEmpty);
  });
}

const _profile = StudentProfile(
  userId: 'auth-uid-42',
  fullName: 'Alex Morgan',
  email: 'student@example.com',
  university: 'North College',
  department: 'Biology',
  academicYear: '2',
  preferredStudyTime: PreferredStudyTime.morning,
  studyGoals: [StudyGoal.improveGrades],
  language: 'en',
  theme: 'system',
);

StudentProfile _profileWithName(String name, {String? userId}) =>
    StudentProfile(
      userId: userId ?? _profile.userId,
      fullName: name,
      email: _profile.email,
      university: _profile.university,
      department: _profile.department,
      academicYear: _profile.academicYear,
      preferredStudyTime: _profile.preferredStudyTime,
      studyGoals: _profile.studyGoals,
      language: _profile.language,
      theme: _profile.theme,
    );

class _FakeProfileDataSource implements StudentProfileDataSource {
  final Map<String, StudentProfile> profiles = {};
  final List<StudentProfile> created = [];
  final List<StudentProfile> updated = [];
  final List<String> deleted = [];
  ProfileFailure? failure;

  void _throwIfFailed() {
    final failure = this.failure;
    if (failure != null) throw failure;
  }

  @override
  Future<StudentProfile?> getForUser(String userId) async {
    _throwIfFailed();
    return profiles[userId];
  }

  @override
  Future<bool> exists(String userId) async {
    _throwIfFailed();
    return profiles.containsKey(userId);
  }

  @override
  Future<void> create(StudentProfile profile) async {
    _throwIfFailed();
    created.add(profile);
    profiles[profile.userId] = profile;
  }

  @override
  Future<void> update(StudentProfile profile) async {
    _throwIfFailed();
    updated.add(profile);
    profiles[profile.userId] = profile;
  }

  @override
  Future<void> delete(String userId) async {
    _throwIfFailed();
    deleted.add(userId);
    profiles.remove(userId);
  }
}

class _FakeProfileCache implements StudentProfileCache {
  final Map<String, StudentProfile> profiles = {};

  @override
  Future<StudentProfile?> get(String userId) async => profiles[userId];

  @override
  Future<void> put(StudentProfile profile) async {
    profiles[profile.userId] = profile;
  }

  @override
  Future<void> remove(String userId) async {
    profiles.remove(userId);
  }
}

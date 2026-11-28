import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';

abstract interface class StudentProfileRepository {
  Future<StudentProfile?> getForUser(String userId);

  Future<bool> exists(String userId);

  Future<void> create(StudentProfile profile);

  Future<void> update(StudentProfile profile);

  Future<void> delete(String userId);
}

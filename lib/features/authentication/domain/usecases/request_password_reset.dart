import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';

class RequestPasswordReset {
  const RequestPasswordReset(this._repository);

  final AuthenticationRepository _repository;

  Future<void> call(String email) => _repository.sendPasswordReset(email);
}

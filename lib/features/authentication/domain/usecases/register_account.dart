import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';

class RegisterAccount {
  const RegisterAccount(this._repository);

  final AuthenticationRepository _repository;

  Future<AuthenticatedUser> call({
    required String fullName,
    required String email,
    required String password,
  }) => _repository.register(
    fullName: fullName,
    email: email,
    password: password,
  );
}

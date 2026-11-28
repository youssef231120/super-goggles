import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthenticationRepository _repository;

  Future<AuthenticatedUser> call({
    required String email,
    required String password,
  }) => _repository.signIn(email: email, password: password);
}

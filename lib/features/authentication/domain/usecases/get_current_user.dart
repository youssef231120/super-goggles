import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';

class GetCurrentUser {
  const GetCurrentUser(this._repository);

  final AuthenticationRepository _repository;

  Future<AuthenticatedUser?> call() => _repository.currentUser();

  Stream<AuthenticatedUser?> authStateChanges() =>
      _repository.authStateChanges();
}

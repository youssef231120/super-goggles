import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';

abstract interface class AuthenticationDataSource {
  Stream<AuthenticatedUser?> authStateChanges();

  Future<AuthenticatedUser?> currentUser();

  Future<AuthenticatedUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

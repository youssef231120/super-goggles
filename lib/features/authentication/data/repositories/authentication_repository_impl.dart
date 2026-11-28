import 'package:smart_student_planner/features/authentication/data/datasources/authentication_data_source.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';

class AuthenticationRepositoryImpl implements AuthenticationRepository {
  const AuthenticationRepositoryImpl(this._dataSource);

  final AuthenticationDataSource _dataSource;

  @override
  Stream<AuthenticatedUser?> authStateChanges() =>
      _dataSource.authStateChanges();

  @override
  Future<AuthenticatedUser?> currentUser() => _dataSource.currentUser();

  @override
  Future<AuthenticatedUser> signIn({
    required String email,
    required String password,
  }) => _dataSource.signIn(email: email, password: password);

  @override
  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String password,
  }) => _dataSource.register(
    fullName: fullName,
    email: email,
    password: password,
  );

  @override
  Future<void> sendPasswordReset(String email) =>
      _dataSource.sendPasswordReset(email);

  @override
  Future<void> signOut() => _dataSource.signOut();
}

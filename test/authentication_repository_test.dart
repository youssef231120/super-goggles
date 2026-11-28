import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/authentication_data_source.dart';
import 'package:smart_student_planner/features/authentication/data/repositories/authentication_repository_impl.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';

void main() {
  test('delegates authentication operations and auth state stream', () async {
    final source = _FakeAuthenticationDataSource();
    final repository = AuthenticationRepositoryImpl(source);

    expect(await repository.currentUser(), _user);
    expect(
      await repository.signIn(email: _user.email, password: 'secure123'),
      _user,
    );
    expect(
      await repository.register(
        fullName: _user.fullName,
        email: _user.email,
        password: 'secure123',
      ),
      _user,
    );
    await repository.sendPasswordReset(_user.email);
    await repository.signOut();
    await expectLater(repository.authStateChanges(), emits(_user));
    expect(source.resetEmail, _user.email);
    expect(source.signOutCalled, isTrue);
  });
}

const _user = AuthenticatedUser(
  userId: 'firebase-uid',
  email: 'student@example.com',
  fullName: 'Alex Morgan',
);

class _FakeAuthenticationDataSource implements AuthenticationDataSource {
  String? resetEmail;
  bool signOutCalled = false;

  @override
  Stream<AuthenticatedUser?> authStateChanges() => Stream.value(_user);

  @override
  Future<AuthenticatedUser?> currentUser() async => _user;

  @override
  Future<AuthenticatedUser> signIn({
    required String email,
    required String password,
  }) async => _user;

  @override
  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async => _user;

  @override
  Future<void> sendPasswordReset(String email) async {
    resetEmail = email;
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }
}

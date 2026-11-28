import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/firebase_authentication_data_source.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authentication_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/get_current_user.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/register_account.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/request_password_reset.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/sign_in.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/sign_out.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_cubit.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_state.dart';

void main() {
  group('AuthenticationCubit', () {
    late _FakeAuthenticationRepository repository;
    late AuthenticationCubit cubit;

    setUp(() {
      repository = _FakeAuthenticationRepository();
      cubit = AuthenticationCubit(
        getCurrentUser: GetCurrentUser(repository),
        signIn: SignIn(repository),
        registerAccount: RegisterAccount(repository),
        requestPasswordReset: RequestPasswordReset(repository),
        signOut: SignOut(repository),
      );
    });

    tearDown(() async {
      await cubit.close();
      await repository.close();
    });

    test('validates login and reports authenticated/logout states', () async {
      await cubit.logIn(email: '', password: '');
      expect(
        cubit.state,
        const AuthenticationError(
          validationError: AuthenticationValidationError.emailRequired,
        ),
      );

      await cubit.logIn(email: 'student@example.com', password: 'pass1234');
      expect(cubit.state, const AuthenticationAuthenticated(_user));

      await cubit.logOut();
      expect(cubit.state, isA<AuthenticationUnauthenticated>());
      expect(repository.signOutCount, 1);
    });

    test('validates registration and sends password reset', () async {
      await cubit.register(
        fullName: '',
        email: 'bad',
        password: 'x',
        confirmation: 'y',
      );
      expect(
        cubit.state,
        const AuthenticationError(
          validationError: AuthenticationValidationError.nameRequired,
        ),
      );

      await cubit.register(
        fullName: 'Alex Morgan',
        email: 'student@example.com',
        password: 'secure123',
        confirmation: 'secure123',
      );
      expect(cubit.state, const AuthenticationAuthenticated(_user));

      await cubit.sendPasswordReset('student@example.com');
      expect(cubit.state, isA<PasswordResetSent>());
      expect(repository.passwordResetCount, 1);
    });

    test('tracks Firebase auth stream changes', () async {
      repository.emitUser(_user);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, const AuthenticationAuthenticated(_user));

      repository.emitUser(null);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, isA<AuthenticationUnauthenticated>());
    });
  });

  group('Firebase Authentication error mapping', () {
    test('maps expected Firebase errors to domain failure codes', () {
      expect(
        _mapCode('wrong-password'),
        AuthenticationFailureCode.invalidCredentials,
      );
      expect(
        _mapCode('email-already-in-use'),
        AuthenticationFailureCode.emailAlreadyInUse,
      );
      expect(_mapCode('weak-password'), AuthenticationFailureCode.weakPassword);
      expect(
        _mapCode('network-request-failed'),
        AuthenticationFailureCode.network,
      );
      expect(
        _mapCode('too-many-requests'),
        AuthenticationFailureCode.tooManyRequests,
      );
      expect(
        _mapCode('operation-not-allowed'),
        AuthenticationFailureCode.configurationRequired,
      );
      expect(
        FirebaseAuthenticationDataSource.mapFirebaseAuthException(
          FirebaseAuthException(
            code: 'unknown',
            message:
                'An internal error has occurred. [ CONFIGURATION_NOT_FOUND ]',
          ),
        ),
        const AuthenticationFailure(
          AuthenticationFailureCode.configurationRequired,
        ),
      );
      expect(
        _mapCode('invalid-api-key'),
        AuthenticationFailureCode.configurationRequired,
      );
      expect(
        _mapCode('app-not-authorized'),
        AuthenticationFailureCode.configurationRequired,
      );
      expect(
        _mapCode('invalid-user-token'),
        AuthenticationFailureCode.sessionExpired,
      );
    });
  });
}

AuthenticationFailureCode _mapCode(String code) =>
    FirebaseAuthenticationDataSource.mapFirebaseAuthException(
      FirebaseAuthException(code: code),
    ).code;

const _user = AuthenticatedUser(
  userId: 'firebase-uid',
  email: 'student@example.com',
  fullName: 'Alex Morgan',
);

class _FakeAuthenticationRepository implements AuthenticationRepository {
  final _authChanges = StreamController<AuthenticatedUser?>.broadcast();
  int passwordResetCount = 0;
  int signOutCount = 0;
  AuthenticatedUser? user;

  @override
  Stream<AuthenticatedUser?> authStateChanges() => _authChanges.stream;

  @override
  Future<AuthenticatedUser?> currentUser() async => user;

  @override
  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    user = _user;
    _authChanges.add(user);
    return _user;
  }

  @override
  Future<AuthenticatedUser> signIn({
    required String email,
    required String password,
  }) async {
    user = _user;
    _authChanges.add(user);
    return _user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    passwordResetCount++;
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    user = null;
    _authChanges.add(null);
  }

  void emitUser(AuthenticatedUser? user) {
    this.user = user;
    _authChanges.add(user);
  }

  Future<void> close() => _authChanges.close();
}

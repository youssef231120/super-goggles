import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:smart_student_planner/features/authentication/data/datasources/authentication_data_source.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authentication_failure.dart';

class FirebaseAuthenticationDataSource implements AuthenticationDataSource {
  const FirebaseAuthenticationDataSource(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthenticatedUser?> authStateChanges() => _auth
      .authStateChanges()
      .map(_mapUser)
      .transform(
        StreamTransformer<AuthenticatedUser?, AuthenticatedUser?>.fromHandlers(
          handleError: (error, stackTrace, sink) {
            sink.addError(_mapFirebaseError(error), stackTrace);
          },
        ),
      );

  @override
  Future<AuthenticatedUser?> currentUser() async => _mapUser(_auth.currentUser);

  @override
  Future<AuthenticatedUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user == null) {
        throw const AuthenticationFailure(
          AuthenticationFailureCode.invalidCredentials,
        );
      }
      return _toAuthenticatedUser(user);
    } on FirebaseAuthException catch (error) {
      _logFirebaseAuthError('sign-in', error);
      throw mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      _logFirebaseError('sign-in', error);
      throw _mapFirebaseError(error);
    }
  }

  @override
  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user == null) {
        throw const AuthenticationFailure(AuthenticationFailureCode.unknown);
      }
      return AuthenticatedUser(
        userId: user.uid,
        email: user.email ?? email,
        fullName: fullName,
      );
    } on FirebaseAuthException catch (error) {
      _logFirebaseAuthError('registration', error);
      throw mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      _logFirebaseError('registration', error);
      throw _mapFirebaseError(error);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      _logFirebaseAuthError('password-reset', error);
      throw mapFirebaseAuthException(error);
    } on FirebaseException catch (error) {
      _logFirebaseError('password-reset', error);
      throw _mapFirebaseError(error);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on FirebaseException catch (error) {
      _logFirebaseError('sign-out', error);
      throw _mapFirebaseError(error);
    }
  }

  static AuthenticatedUser? _mapUser(User? user) =>
      user == null ? null : _toAuthenticatedUser(user);

  static AuthenticatedUser _toAuthenticatedUser(User user) => AuthenticatedUser(
    userId: user.uid,
    email: user.email ?? '',
    fullName: user.displayName ?? '',
  );

  static AuthenticationFailure mapFirebaseAuthException(
    FirebaseAuthException error,
  ) {
    if (error.message?.contains('CONFIGURATION_NOT_FOUND') ?? false) {
      return const AuthenticationFailure(
        AuthenticationFailureCode.configurationRequired,
      );
    }

    final code = switch (error.code) {
      'invalid-email' => AuthenticationFailureCode.emailInvalid,
      'email-already-in-use' => AuthenticationFailureCode.emailAlreadyInUse,
      'weak-password' => AuthenticationFailureCode.weakPassword,
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' ||
      'user-disabled' => AuthenticationFailureCode.invalidCredentials,
      'user-token-expired' ||
      'invalid-user-token' => AuthenticationFailureCode.sessionExpired,
      'too-many-requests' => AuthenticationFailureCode.tooManyRequests,
      'network-request-failed' => AuthenticationFailureCode.network,
      'operation-not-allowed' ||
      'configuration-not-found' ||
      'invalid-api-key' ||
      'app-not-authorized' ||
      'project-not-found' ||
      'missing-client-identifier' =>
        AuthenticationFailureCode.configurationRequired,
      _ => AuthenticationFailureCode.unknown,
    };
    return AuthenticationFailure(code);
  }

  static AuthenticationFailure _mapFirebaseError(Object error) {
    if (error is FirebaseException) {
      return AuthenticationFailure(switch (error.code) {
        'network-request-failed' ||
        'unavailable' => AuthenticationFailureCode.network,
        'operation-not-allowed' || 'configuration-not-found' =>
          AuthenticationFailureCode.configurationRequired,
        _ => AuthenticationFailureCode.unknown,
      });
    }
    return const AuthenticationFailure(AuthenticationFailureCode.unknown);
  }

  static void _logFirebaseAuthError(
    String operation,
    FirebaseAuthException error,
  ) {
    debugPrint(
      'Firebase Authentication $operation failed: '
      'code=${error.code}, message=${error.message}',
    );
  }

  static void _logFirebaseError(String operation, FirebaseException error) {
    debugPrint(
      'Firebase $operation failed: code=${error.code}, message=${error.message}',
    );
  }
}

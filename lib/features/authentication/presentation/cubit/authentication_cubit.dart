import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authentication_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/get_current_user.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/register_account.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/request_password_reset.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/sign_in.dart';
import 'package:smart_student_planner/features/authentication/domain/usecases/sign_out.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_state.dart';

class AuthenticationCubit extends Cubit<AuthenticationState> {
  AuthenticationCubit({
    required this.getCurrentUser,
    required this.signIn,
    required this.registerAccount,
    required this.requestPasswordReset,
    required this.signOut,
  }) : super(const AuthenticationInitial()) {
    _authSubscription = getCurrentUser.authStateChanges().listen(
      _onAuthStateChanged,
      onError: _onAuthStateError,
    );
  }

  final GetCurrentUser getCurrentUser;
  final SignIn signIn;
  final RegisterAccount registerAccount;
  final RequestPasswordReset requestPasswordReset;
  final SignOut signOut;
  late final StreamSubscription<AuthenticatedUser?> _authSubscription;

  void _onAuthStateChanged(AuthenticatedUser? user) {
    if (isClosed || state is AuthenticationLoading) return;
    emit(
      user == null
          ? const AuthenticationUnauthenticated()
          : AuthenticationAuthenticated(user),
    );
  }

  void _onAuthStateError(Object error) {
    if (isClosed || state is AuthenticationLoading) return;
    final failure = error is AuthenticationFailure
        ? error
        : const AuthenticationFailure(AuthenticationFailureCode.unknown);
    emit(AuthenticationError(failureCode: failure.code));
  }

  Future<void> restoreSession() async {
    if (state is AuthenticationLoading) return;
    emit(const AuthenticationLoading());
    try {
      final user = await getCurrentUser();
      emit(
        user == null
            ? const AuthenticationUnauthenticated()
            : AuthenticationAuthenticated(user),
      );
    } on AuthenticationFailure catch (failure) {
      emit(AuthenticationError(failureCode: failure.code));
    }
  }

  void clearStatus() {
    if (state is AuthenticationLoading) return;
    emit(const AuthenticationInitial());
  }

  Future<void> logIn({required String email, required String password}) async {
    if (state is AuthenticationLoading) return;
    final validationError = _validateCredentials(email, password);
    if (validationError != null) {
      emit(AuthenticationError(validationError: validationError));
      return;
    }

    emit(const AuthenticationLoading());
    try {
      final user = await signIn(email: email.trim(), password: password);
      emit(AuthenticationAuthenticated(user));
    } on AuthenticationFailure catch (failure) {
      emit(AuthenticationError(failureCode: failure.code));
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    required String confirmation,
  }) async {
    if (state is AuthenticationLoading) return;
    final validationError = _validateRegistration(
      fullName: fullName,
      email: email,
      password: password,
      confirmation: confirmation,
    );
    if (validationError != null) {
      emit(AuthenticationError(validationError: validationError));
      return;
    }

    emit(const AuthenticationLoading());
    try {
      final user = await registerAccount(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
      );
      emit(AuthenticationAuthenticated(user));
    } on AuthenticationFailure catch (failure) {
      emit(AuthenticationError(failureCode: failure.code));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (state is AuthenticationLoading) return;
    final validationError = _validateEmail(email);
    if (validationError != null) {
      emit(AuthenticationError(validationError: validationError));
      return;
    }

    emit(const AuthenticationLoading());
    try {
      await requestPasswordReset(email.trim());
      emit(const PasswordResetSent());
    } on AuthenticationFailure catch (failure) {
      emit(AuthenticationError(failureCode: failure.code));
    }
  }

  Future<void> logOut() async {
    if (state is AuthenticationLoading) return;
    emit(const AuthenticationLoading());
    try {
      await signOut();
      emit(const AuthenticationUnauthenticated());
    } on AuthenticationFailure catch (failure) {
      emit(AuthenticationError(failureCode: failure.code));
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    return super.close();
  }

  static AuthenticationValidationError? _validateCredentials(
    String email,
    String password,
  ) {
    final emailError = _validateEmail(email);
    if (emailError != null) return emailError;
    if (password.isEmpty) {
      return AuthenticationValidationError.passwordRequired;
    }
    return null;
  }

  static AuthenticationValidationError? _validateRegistration({
    required String fullName,
    required String email,
    required String password,
    required String confirmation,
  }) {
    if (fullName.trim().isEmpty) {
      return AuthenticationValidationError.nameRequired;
    }

    final credentialsError = _validateCredentials(email, password);
    if (credentialsError != null) return credentialsError;
    if (password.length < 8) {
      return AuthenticationValidationError.passwordTooShort;
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(password)) {
      return AuthenticationValidationError.passwordNeedsLetter;
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return AuthenticationValidationError.passwordNeedsNumber;
    }
    if (confirmation.isEmpty) {
      return AuthenticationValidationError.passwordConfirmationRequired;
    }
    if (password != confirmation) {
      return AuthenticationValidationError.passwordMismatch;
    }
    return null;
  }

  static AuthenticationValidationError? _validateEmail(String email) {
    if (email.trim().isEmpty) {
      return AuthenticationValidationError.emailRequired;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim())) {
      return AuthenticationValidationError.emailInvalid;
    }
    return null;
  }
}

import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authentication_failure.dart';

sealed class AuthenticationState extends Equatable {
  const AuthenticationState();
}

final class AuthenticationInitial extends AuthenticationState {
  const AuthenticationInitial();

  @override
  List<Object?> get props => [];
}

final class AuthenticationLoading extends AuthenticationState {
  const AuthenticationLoading();

  @override
  List<Object?> get props => [];
}

final class AuthenticationUnauthenticated extends AuthenticationState {
  const AuthenticationUnauthenticated();

  @override
  List<Object?> get props => [];
}

final class AuthenticationAuthenticated extends AuthenticationState {
  const AuthenticationAuthenticated(this.user);

  final AuthenticatedUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthenticationError extends AuthenticationState {
  const AuthenticationError({this.failureCode, this.validationError})
    : assert(failureCode != null || validationError != null);

  final AuthenticationFailureCode? failureCode;
  final AuthenticationValidationError? validationError;

  @override
  List<Object?> get props => [failureCode, validationError];
}

final class PasswordResetSent extends AuthenticationState {
  const PasswordResetSent();

  @override
  List<Object?> get props => [];
}

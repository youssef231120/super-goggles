import 'package:equatable/equatable.dart';

enum AuthenticationFailureCode {
  configurationRequired,
  emailInvalid,
  invalidCredentials,
  sessionExpired,
  emailAlreadyInUse,
  weakPassword,
  tooManyRequests,
  network,
  unknown,
}

class AuthenticationFailure extends Equatable implements Exception {
  const AuthenticationFailure(this.code);

  final AuthenticationFailureCode code;

  @override
  List<Object?> get props => [code];
}

enum AuthenticationValidationError {
  nameRequired,
  emailRequired,
  emailInvalid,
  passwordRequired,
  passwordTooShort,
  passwordNeedsNumber,
  passwordNeedsLetter,
  passwordConfirmationRequired,
  passwordMismatch,
}

import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authentication_failure.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_state.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

String? authenticationErrorMessage(
  AppLocalizations l10n,
  AuthenticationState state,
) {
  if (state is! AuthenticationError) return null;

  final validationError = state.validationError;
  if (validationError != null) {
    return switch (validationError) {
      AuthenticationValidationError.nameRequired => l10n.validationNameRequired,
      AuthenticationValidationError.emailRequired =>
        l10n.validationEmailRequired,
      AuthenticationValidationError.emailInvalid => l10n.validationEmailInvalid,
      AuthenticationValidationError.passwordRequired =>
        l10n.validationPasswordRequired,
      AuthenticationValidationError.passwordTooShort =>
        l10n.validationPasswordTooShort,
      AuthenticationValidationError.passwordNeedsLetter =>
        l10n.validationPasswordNeedsLetter,
      AuthenticationValidationError.passwordNeedsNumber =>
        l10n.validationPasswordNeedsNumber,
      AuthenticationValidationError.passwordConfirmationRequired =>
        l10n.validationConfirmationRequired,
      AuthenticationValidationError.passwordMismatch =>
        l10n.validationPasswordMismatch,
    };
  }

  return switch (state.failureCode) {
    AuthenticationFailureCode.configurationRequired =>
      l10n.authFirebaseNotConfigured,
    AuthenticationFailureCode.invalidCredentials => l10n.authInvalidCredentials,
    AuthenticationFailureCode.sessionExpired => l10n.authSessionExpired,
    AuthenticationFailureCode.emailInvalid => l10n.validationEmailInvalid,
    AuthenticationFailureCode.emailAlreadyInUse => l10n.authEmailAlreadyInUse,
    AuthenticationFailureCode.weakPassword => l10n.authWeakPassword,
    AuthenticationFailureCode.tooManyRequests => l10n.authTooManyRequests,
    AuthenticationFailureCode.network => l10n.authNetworkError,
    AuthenticationFailureCode.unknown || null => l10n.authUnknownError,
  };
}

class AuthenticationErrorText extends StatelessWidget {
  const AuthenticationErrorText({required this.state, super.key});

  final AuthenticationState state;

  @override
  Widget build(BuildContext context) {
    final message = authenticationErrorMessage(
      AppLocalizations.of(context)!,
      state,
    );
    if (message == null) return const SizedBox.shrink();

    final colors = context.appColors;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.error.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: colors.error.withValues(alpha: 0.28)),
        ),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.error, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_cubit.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_state.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/auth_page_frame.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/auth_text_field.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/authentication_button.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/authentication_error_text.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return BlocBuilder<AuthenticationCubit, AuthenticationState>(
      builder: (context, state) {
        final sent = state is PasswordResetSent;

        return AuthPageFrame(
          title: l10n.authForgotPasswordTitle,
          subtitle: l10n.authForgotPasswordSubtitle,
          onBack: widget.onBack,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _emailController,
                label: l10n.authEmail,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onFieldSubmitted: (_) => _send(context),
              ),
              const SizedBox(height: AppSpacing.md),
              if (sent)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    l10n.authResetSent,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                )
              else
                AuthenticationErrorText(state: state),
              const SizedBox(height: AppSpacing.md),
              AuthenticationButton(
                label: l10n.authSendResetAction,
                isLoading: state is AuthenticationLoading,
                onPressed: () => _send(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _send(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthenticationCubit>().sendPasswordReset(
      _emailController.text,
    );
  }
}

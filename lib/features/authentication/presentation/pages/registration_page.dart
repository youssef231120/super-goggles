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

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({required this.onLogin, super.key});

  final VoidCallback onLogin;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return BlocBuilder<AuthenticationCubit, AuthenticationState>(
      builder: (context, state) {
        return AuthPageFrame(
          title: l10n.authCreateAccount,
          subtitle: l10n.authRegisterSubtitle,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTextField(
                  controller: _nameController,
                  label: l10n.authFullName,
                  icon: Icons.person_outline_rounded,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _emailController,
                  label: l10n.authEmail,
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _passwordController,
                  label: l10n.authPassword,
                  icon: Icons.lock_outline_rounded,
                  textInputAction: TextInputAction.next,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  helperText: l10n.authPasswordHint,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  controller: _confirmationController,
                  label: l10n.authConfirmPassword,
                  icon: Icons.verified_user_outlined,
                  textInputAction: TextInputAction.done,
                  obscureText: true,
                  autofillHints: const [AutofillHints.newPassword],
                  onFieldSubmitted: (_) => _register(context),
                ),
                const SizedBox(height: AppSpacing.md),
                AuthenticationErrorText(state: state),
                const SizedBox(height: AppSpacing.md),
                AuthenticationButton(
                  label: l10n.authRegisterAction,
                  isLoading: state is AuthenticationLoading,
                  onPressed: () => _register(context),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.authAlreadyHaveAccount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.foregroundMuted,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onLogin,
                      child: Text(l10n.authLoginAction),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _register(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthenticationCubit>().register(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirmation: _confirmationController.text,
    );
  }
}

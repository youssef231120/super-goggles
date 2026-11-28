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

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.onCreateAccount,
    required this.onForgotPassword,
    super.key,
  });

  final VoidCallback onCreateAccount;
  final VoidCallback onForgotPassword;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return BlocBuilder<AuthenticationCubit, AuthenticationState>(
      builder: (context, state) {
        final isLoading = state is AuthenticationLoading;
        return AuthPageFrame(
          title: l10n.authWelcomeBack,
          subtitle: l10n.authLoginSubtitle,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  textInputAction: TextInputAction.done,
                  obscureText: true,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _login(context),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    onPressed: widget.onForgotPassword,
                    child: Text(l10n.authForgotPasswordAction),
                  ),
                ),
                AuthenticationErrorText(state: state),
                const SizedBox(height: AppSpacing.md),
                AuthenticationButton(
                  label: l10n.authLoginAction,
                  isLoading: isLoading,
                  onPressed: () => _login(context),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.authNoAccount,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.foregroundMuted,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onCreateAccount,
                      child: Text(l10n.authRegisterAction),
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

  void _login(BuildContext context) {
    FocusScope.of(context).unfocus();
    context.read<AuthenticationCubit>().logIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }
}

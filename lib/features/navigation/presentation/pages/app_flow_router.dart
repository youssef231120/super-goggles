import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/profile_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/student_profile_repository.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_cubit.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_state.dart';
import 'package:smart_student_planner/features/authentication/presentation/pages/forgot_password_page.dart';
import 'package:smart_student_planner/features/authentication/presentation/pages/login_page.dart';
import 'package:smart_student_planner/features/authentication/presentation/pages/registration_page.dart';
import 'package:smart_student_planner/features/authentication/presentation/pages/student_profile_setup_page.dart';
import 'package:smart_student_planner/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:smart_student_planner/features/navigation/presentation/pages/app_shell.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';
import 'package:smart_student_planner/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:smart_student_planner/features/settings/domain/settings_repository.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/language_cubit.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:smart_student_planner/features/splash/presentation/pages/splash_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

enum _AppFlowRoute {
  splash,
  onboarding,
  login,
  registration,
  forgotPassword,
  profileSetup,
  profileEdit,
  profileError,
  home,
}

class AppFlowRouter extends StatefulWidget {
  const AppFlowRouter({
    required this.settingsRepository,
    required this.profileRepository,
    required this.plannerRepository,
    required this.notesRepository,
    this.assistantRepository,
    this.flashcardsRepository,
    this.quizzesRepository,
    required this.notificationRepository,
    required this.notificationScheduler,
    required this.onboardingCompleted,
    super.key,
  });

  final SettingsRepository settingsRepository;
  final StudentProfileRepository profileRepository;
  final PlannerRepository plannerRepository;
  final NotesRepository notesRepository;
  final AssistantRepository? assistantRepository;
  final FlashcardsRepository? flashcardsRepository;
  final QuizzesRepository? quizzesRepository;
  final NotificationRepository notificationRepository;
  final LocalNotificationScheduler notificationScheduler;
  final bool onboardingCompleted;

  @override
  State<AppFlowRouter> createState() => _AppFlowRouterState();
}

class _AppFlowRouterState extends State<AppFlowRouter> {
  late bool _onboardingCompleted = widget.onboardingCompleted;
  _AppFlowRoute _route = _AppFlowRoute.splash;
  AuthenticatedUser? _user;
  StudentProfile? _profile;
  int _authTransition = 0;
  String? _profileLoadingUserId;
  ProfileFailureCode? _profileFailureCode;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthenticationCubit, AuthenticationState>(
      listener: _onAuthenticationChanged,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          fit: StackFit.expand,
          children: [
            for (final child in previousChildren) Positioned.fill(child: child),
            if (currentChild != null) Positioned.fill(child: currentChild),
          ],
        ),
        child: KeyedSubtree(key: ValueKey(_route), child: _pageForRoute()),
      ),
    );
  }

  Widget _pageForRoute() => switch (_route) {
    _AppFlowRoute.splash => SplashPage(
      onReady: () => context.read<AuthenticationCubit>().restoreSession(),
    ),
    _AppFlowRoute.onboarding => OnboardingPage(
      onComplete: () => _completeOnboarding(_AppFlowRoute.registration),
      onSkip: () => _completeOnboarding(_AppFlowRoute.login),
    ),
    _AppFlowRoute.login => LoginPage(
      onCreateAccount: () {
        context.read<AuthenticationCubit>().clearStatus();
        _changeRoute(_AppFlowRoute.registration);
      },
      onForgotPassword: () {
        context.read<AuthenticationCubit>().clearStatus();
        _changeRoute(_AppFlowRoute.forgotPassword);
      },
    ),
    _AppFlowRoute.registration => RegistrationPage(
      onLogin: () {
        context.read<AuthenticationCubit>().clearStatus();
        _changeRoute(_AppFlowRoute.login);
      },
    ),
    _AppFlowRoute.forgotPassword => ForgotPasswordPage(
      onBack: () {
        context.read<AuthenticationCubit>().clearStatus();
        _changeRoute(_AppFlowRoute.login);
      },
    ),
    _AppFlowRoute.profileSetup => StudentProfileSetupPage(
      user: _requiredUser,
      languageCode: context.watch<LanguageCubit>().state.languageCode,
      themeName: context.watch<ThemeCubit>().state.name,
      onSave: (profile) => _saveProfile(profile, isEditing: false),
    ),
    _AppFlowRoute.profileEdit => StudentProfileSetupPage(
      user: _requiredUser,
      initialProfile: _requiredProfile,
      languageCode: context.watch<LanguageCubit>().state.languageCode,
      themeName: context.watch<ThemeCubit>().state.name,
      onCancel: () => _setRoute(_AppFlowRoute.home),
      onSave: (profile) => _saveProfile(profile, isEditing: true),
    ),
    _AppFlowRoute.profileError => _ProfileLoadErrorPage(
      failureCode: _profileFailureCode ?? ProfileFailureCode.unknown,
      onRetry: _retryProfileLoad,
      onLogout: () => context.read<AuthenticationCubit>().logOut(),
    ),
    _AppFlowRoute.home => AppShell(
      userProfile: _requiredProfile,
      plannerRepository: widget.plannerRepository,
      notesRepository: widget.notesRepository,
      assistantRepository: widget.assistantRepository,
      flashcardsRepository: widget.flashcardsRepository,
      quizzesRepository: widget.quizzesRepository,
      notificationRepository: widget.notificationRepository,
      notificationScheduler: widget.notificationScheduler,
      onEditProfile: () => _setRoute(_AppFlowRoute.profileEdit),
      onSaveProfile: _saveProfileSettings,
      onLogout: () => context.read<AuthenticationCubit>().logOut(),
    ),
  };

  AuthenticatedUser get _requiredUser {
    assert(_user != null);
    return _user!;
  }

  StudentProfile get _requiredProfile {
    assert(_profile != null);
    return _profile!;
  }

  void _onAuthenticationChanged(
    BuildContext context,
    AuthenticationState state,
  ) {
    if (state is AuthenticationAuthenticated) {
      if (_user?.userId == state.user.userId &&
          _profileLoadingUserId == state.user.userId) {
        return;
      }
      if (_user?.userId == state.user.userId &&
          (_route == _AppFlowRoute.profileSetup ||
              _route == _AppFlowRoute.profileEdit ||
              _route == _AppFlowRoute.profileError ||
              _route == _AppFlowRoute.home)) {
        return;
      }
      _loadAuthenticatedProfile(state.user);
    } else if (state is AuthenticationUnauthenticated) {
      if (_route == _AppFlowRoute.profileSetup ||
          _route == _AppFlowRoute.profileEdit ||
          _route == _AppFlowRoute.profileError ||
          _route == _AppFlowRoute.home) {
        _user = null;
        _profile = null;
        ++_authTransition;
        _setRoute(_AppFlowRoute.login);
      } else if (_route == _AppFlowRoute.splash) {
        _setRoute(
          _onboardingCompleted ? _AppFlowRoute.login : _AppFlowRoute.onboarding,
        );
      }
    } else if (_route == _AppFlowRoute.splash && state is AuthenticationError) {
      _setRoute(
        _onboardingCompleted ? _AppFlowRoute.login : _AppFlowRoute.onboarding,
      );
    }
  }

  Future<void> _loadAuthenticatedProfile(AuthenticatedUser user) async {
    final transition = ++_authTransition;
    _user = user;
    _profileLoadingUserId = user.userId;
    try {
      final profile = await widget.profileRepository.getForUser(user.userId);
      if (!mounted || transition != _authTransition) return;
      _user = user;
      _profile = profile;
      _profileFailureCode = null;
      _setRoute(
        profile == null ? _AppFlowRoute.profileSetup : _AppFlowRoute.home,
      );
    } on ProfileFailure catch (failure) {
      if (!mounted || transition != _authTransition) return;
      _user = user;
      if (_route == _AppFlowRoute.profileError) {
        setState(() => _profileFailureCode = failure.code);
      } else {
        _profileFailureCode = failure.code;
        _setRoute(_AppFlowRoute.profileError);
      }
    } finally {
      if (_profileLoadingUserId == user.userId) {
        _profileLoadingUserId = null;
      }
    }
  }

  Future<void> _completeOnboarding(_AppFlowRoute nextRoute) async {
    await widget.settingsRepository.saveOnboardingCompleted(true);
    if (!mounted) return;
    _onboardingCompleted = true;
    _setRoute(nextRoute);
  }

  Future<void> _saveProfile(
    StudentProfile profile, {
    required bool isEditing,
  }) async {
    if (isEditing) {
      await widget.profileRepository.update(profile);
    } else {
      await widget.profileRepository.create(profile);
    }
    if (!mounted) return;
    setState(() => _profile = profile);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.profileSaved)),
    );
    _setRoute(_AppFlowRoute.home);
  }

  Future<void> _saveProfileSettings(StudentProfile profile) async {
    await widget.profileRepository.update(profile);
    if (!mounted) return;
    setState(() => _profile = profile);
  }

  Future<void> _retryProfileLoad() async {
    final user = _user;
    if (user == null) {
      _setRoute(_AppFlowRoute.login);
      return;
    }
    await _loadAuthenticatedProfile(user);
  }

  void _changeRoute(_AppFlowRoute route) => _setRoute(route);

  void _setRoute(_AppFlowRoute route) {
    if (!mounted || route == _route) return;
    setState(() => _route = route);
  }
}

class _ProfileLoadErrorPage extends StatelessWidget {
  const _ProfileLoadErrorPage({
    required this.failureCode,
    required this.onRetry,
    required this.onLogout,
  });

  final ProfileFailureCode failureCode;
  final VoidCallback onRetry;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final message = switch (failureCode) {
      ProfileFailureCode.configurationRequired => l10n.firebaseNotConfigured,
      ProfileFailureCode.unauthenticated => l10n.authSessionExpired,
      ProfileFailureCode.permissionDenied => l10n.profilePermissionError,
      ProfileFailureCode.network => l10n.profileNetworkError,
      ProfileFailureCode.unknown => l10n.profileLoadError,
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cloud_off_outlined, size: 44, color: colors.error),
                  const SizedBox(height: 16),
                  Text(
                    l10n.profileLoadErrorTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: onRetry,
                    child: Text(l10n.retryAction),
                  ),
                  TextButton(
                    onPressed: onLogout,
                    child: Text(l10n.authLogoutAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

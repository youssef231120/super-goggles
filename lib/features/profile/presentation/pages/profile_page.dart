import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/app_page_header.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_cubit.dart';
import 'package:smart_student_planner/features/authentication/presentation/cubit/authentication_state.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/authentication_button.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/authentication_error_text.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/offline_profile_notice.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smart_student_planner/features/notifications/presentation/pages/notifications_page.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/language_cubit.dart';
import 'package:smart_student_planner/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    required this.profile,
    required this.onEdit,
    required this.onSave,
    required this.onLogout,
    super.key,
  });

  final StudentProfile profile;
  final VoidCallback onEdit;
  final Future<void> Function(StudentProfile profile) onSave;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPageHeader(
                title: l10n.profileHeading,
                subtitle: l10n.profileDescription,
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: AppSpacing.xl),
              _ProfileIdentity(
                name: profile.fullName,
                email: profile.email,
                editLabel: l10n.profileEditAction,
                onEdit: onEdit,
              ),
              if (profile.isFromOfflineCache) ...[
                const SizedBox(height: AppSpacing.md),
                const OfflineProfileNotice(),
              ],
              const SizedBox(height: AppSpacing.section),
              Text(
                l10n.appearance,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: colors.foreground),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.appearanceDescription,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.foregroundMuted),
              ),
              const SizedBox(height: AppSpacing.md),
              _AppearanceSettingsCard(
                l10n: l10n,
                profile: profile,
                onSave: onSave,
              ),
              const SizedBox(height: AppSpacing.md),
              _NotificationsEntryCard(colors: colors),
              const SizedBox(height: AppSpacing.section),
              BlocBuilder<AuthenticationCubit, AuthenticationState>(
                builder: (context, state) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthenticationErrorText(state: state),
                    const SizedBox(height: AppSpacing.sm),
                    AuthenticationButton(
                      label: l10n.authLogoutAction,
                      isLoading: state is AuthenticationLoading,
                      onPressed: onLogout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({
    required this.name,
    required this.email,
    required this.editLabel,
    required this.onEdit,
  });

  final String name;
  final String email;
  final String editLabel;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.card(colors),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [colors.heroStart, colors.heroEnd],
              ),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 30,
              color: colors.onHero,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.foregroundMuted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: editLabel,
            icon: Icon(Icons.edit_outlined, size: 20, color: colors.gold),
          ),
        ],
      ),
    );
  }
}

class _AppearanceSettingsCard extends StatefulWidget {
  const _AppearanceSettingsCard({
    required this.l10n,
    required this.profile,
    required this.onSave,
  });

  final AppLocalizations l10n;
  final StudentProfile profile;
  final Future<void> Function(StudentProfile profile) onSave;

  @override
  State<_AppearanceSettingsCard> createState() =>
      _AppearanceSettingsCardState();
}

class _AppearanceSettingsCardState extends State<_AppearanceSettingsCard> {
  bool _isSaving = false;
  bool? _saveSucceeded;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = widget.l10n;
    final themeMode = context.watch<ThemeCubit>().state;
    final languageCode = context.watch<LanguageCubit>().state.languageCode;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.card(colors),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.theme,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.foreground),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.settings_suggest_outlined, size: 18),
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_outlined, size: 18),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_outlined, size: 18),
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: _isSaving
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        _saveTheme(context, selection.first);
                      }
                    },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            l10n.language,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: colors.foreground),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
                ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
              ],
              selected: {languageCode},
              onSelectionChanged: _isSaving
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        _saveLanguage(context, selection.first);
                      }
                    },
            ),
          ),
          if (_isSaving) ...[
            const SizedBox(height: AppSpacing.md),
            const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ] else if (_saveSucceeded != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _saveSucceeded!
                  ? l10n.profileSettingsSaved
                  : l10n.profileSettingsCloudError,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: _saveSucceeded! ? colors.success : colors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _saveLanguage(BuildContext context, String languageCode) async {
    setState(() {
      _isSaving = true;
      _saveSucceeded = null;
    });
    try {
      await context.read<LanguageCubit>().setLanguage(languageCode);
      await widget.onSave(_updatedProfile(language: languageCode));
      if (mounted) setState(() => _saveSucceeded = true);
    } on Exception {
      if (mounted) setState(() => _saveSucceeded = false);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _saveTheme(BuildContext context, ThemeMode mode) async {
    setState(() {
      _isSaving = true;
      _saveSucceeded = null;
    });
    try {
      await context.read<ThemeCubit>().setThemeMode(mode);
      await widget.onSave(_updatedProfile(theme: mode.name));
      if (mounted) setState(() => _saveSucceeded = true);
    } on Exception {
      if (mounted) setState(() => _saveSucceeded = false);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  StudentProfile _updatedProfile({String? language, String? theme}) =>
      StudentProfile(
        userId: widget.profile.userId,
        fullName: widget.profile.fullName,
        email: widget.profile.email,
        profileImage: widget.profile.profileImage,
        university: widget.profile.university,
        department: widget.profile.department,
        academicYear: widget.profile.academicYear,
        preferredStudyTime: widget.profile.preferredStudyTime,
        studyGoals: widget.profile.studyGoals,
        language: language ?? widget.profile.language,
        theme: theme ?? widget.profile.theme,
      );
}

class _NotificationsEntryCard extends StatelessWidget {
  const _NotificationsEntryCard({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unreadCount = context.select<NotificationCubit, int>(
      (cubit) => cubit.state.unreadCount,
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.card(colors),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: const ValueKey('profile-notifications-entry'),
          leading: Icon(
            Icons.notifications_none_rounded,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(l10n.notificationsTitle),
          subtitle: Text(l10n.notificationsProfileSubtitle),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (unreadCount > 0)
                Container(
                  margin: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    '$unreadCount',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          onTap: () {
            final notificationCubit = context.read<NotificationCubit>();
            final plannerCubit = context.read<PlannerCubit>();
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider.value(value: notificationCubit),
                    BlocProvider.value(value: plannerCubit),
                  ],
                  child: const NotificationsPage(
                    initialTab: NotificationsTab.settings,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/offline_profile_notice.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class StudentProfileSetupPage extends StatefulWidget {
  const StudentProfileSetupPage({
    required this.user,
    required this.languageCode,
    required this.themeName,
    required this.onSave,
    this.initialProfile,
    this.onCancel,
    super.key,
  });

  final AuthenticatedUser user;
  final String languageCode;
  final String themeName;
  final Future<void> Function(StudentProfile profile) onSave;
  final StudentProfile? initialProfile;
  final VoidCallback? onCancel;

  @override
  State<StudentProfileSetupPage> createState() =>
      _StudentProfileSetupPageState();
}

class _StudentProfileSetupPageState extends State<StudentProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(
    text: widget.initialProfile?.fullName ?? widget.user.fullName,
  );
  late final _universityController = TextEditingController(
    text: widget.initialProfile?.university ?? '',
  );
  late final _departmentController = TextEditingController(
    text: widget.initialProfile?.department ?? '',
  );
  late String? _academicYear = widget.initialProfile?.academicYear;
  late PreferredStudyTime? _studyTime =
      widget.initialProfile?.preferredStudyTime;
  late final Set<String> _studyGoals = {...?widget.initialProfile?.studyGoals};
  bool _isSaving = false;
  bool _hasError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _universityController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final isEditing = widget.initialProfile != null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _ProfileProgress(colors: colors),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            isEditing
                                ? l10n.profileEditTitle
                                : l10n.profileSetupTitle,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: colors.foreground),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            isEditing
                                ? l10n.profileEditSubtitle
                                : l10n.profileSetupSubtitle,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.foregroundMuted),
                          ),
                          if (widget.initialProfile?.isFromOfflineCache ??
                              false) ...[
                            const SizedBox(height: AppSpacing.md),
                            const OfflineProfileNotice(),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          TextFormField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? l10n.validationNameRequired
                                : null,
                            decoration: _decoration(
                              context,
                              label: l10n.authFullName,
                              icon: Icons.person_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _universityController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: _decoration(
                              context,
                              label: l10n.profileUniversity,
                              icon: Icons.account_balance_outlined,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _departmentController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            decoration: _decoration(
                              context,
                              label: l10n.profileDepartment,
                              icon: Icons.menu_book_outlined,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.profileAcademicYear,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colors.foreground),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          DropdownButtonFormField<String>(
                            initialValue: _academicYear,
                            isExpanded: true,
                            decoration: _decoration(
                              context,
                              label: l10n.profileAcademicYearHint,
                              icon: Icons.school_outlined,
                            ),
                            items: [
                              DropdownMenuItem(
                                value: '1',
                                child: Text(l10n.profileYear1),
                              ),
                              DropdownMenuItem(
                                value: '2',
                                child: Text(l10n.profileYear2),
                              ),
                              DropdownMenuItem(
                                value: '3',
                                child: Text(l10n.profileYear3),
                              ),
                              DropdownMenuItem(
                                value: '4',
                                child: Text(l10n.profileYear4),
                              ),
                              DropdownMenuItem(
                                value: '5+',
                                child: Text(l10n.profileYear5Plus),
                              ),
                            ],
                            onChanged: (value) =>
                                setState(() => _academicYear = value),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.profileStudyTime,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colors.foreground),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              _studyTimeChip(
                                label: l10n.profileStudyTimeMorning,
                                value: PreferredStudyTime.morning,
                              ),
                              _studyTimeChip(
                                label: l10n.profileStudyTimeAfternoon,
                                value: PreferredStudyTime.afternoon,
                              ),
                              _studyTimeChip(
                                label: l10n.profileStudyTimeEvening,
                                value: PreferredStudyTime.evening,
                              ),
                              _studyTimeChip(
                                label: l10n.profileStudyTimeFlexible,
                                value: PreferredStudyTime.flexible,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.profileStudyGoals,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: colors.foreground),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              _goalChip(
                                l10n.profileGoalImproveGrades,
                                StudyGoal.improveGrades,
                              ),
                              _goalChip(
                                l10n.profileGoalOrganizeAssignments,
                                StudyGoal.organizeAssignments,
                              ),
                              _goalChip(
                                l10n.profileGoalPrepareForExams,
                                StudyGoal.prepareForExams,
                              ),
                              _goalChip(
                                l10n.profileGoalBuildStudyHabits,
                                StudyGoal.buildStudyHabits,
                              ),
                              _goalChip(
                                l10n.profileGoalManageUniversitySchedule,
                                StudyGoal.manageUniversitySchedule,
                              ),
                            ],
                          ),
                          if (_hasError) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.profileSaveError,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.error),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          FilledButton(
                            onPressed: _isSaving ? null : () => _save(),
                            style: FilledButton.styleFrom(
                              backgroundColor: colors.heroStart,
                              foregroundColor: colors.onHero,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    isEditing
                                        ? l10n.profileSaveChanges
                                        : l10n.profileFinish,
                                  ),
                          ),
                          if (isEditing && widget.onCancel != null)
                            TextButton(
                              onPressed: _isSaving ? null : widget.onCancel,
                              child: Text(l10n.authGoBack),
                            )
                          else ...[
                            const SizedBox(height: AppSpacing.xs),
                            TextButton(
                              onPressed: _isSaving
                                  ? null
                                  : () => _save(skip: true),
                              child: Text(l10n.profileSkip),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _studyTimeChip({
    required String label,
    required PreferredStudyTime value,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: _studyTime == value,
      onSelected: (selected) =>
          setState(() => _studyTime = selected ? value : null),
    );
  }

  Widget _goalChip(String label, String value) {
    return FilterChip(
      label: Text(label),
      selected: _studyGoals.contains(value),
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _studyGoals.add(value);
          } else {
            _studyGoals.remove(value);
          }
        });
      },
    );
  }

  InputDecoration _decoration(
    BuildContext context, {
    required String label,
    required IconData icon,
  }) {
    final colors = context.appColors;
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 20),
      filled: true,
      fillColor: colors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: colors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(color: colors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
      ),
    );
  }

  Future<void> _save({bool skip = false}) async {
    FocusScope.of(context).unfocus();
    if (!skip && !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSaving = true;
      _hasError = false;
    });

    final profile = StudentProfile(
      userId: widget.user.userId,
      fullName: skip ? widget.user.fullName : _nameController.text.trim(),
      email: widget.user.email,
      university: skip ? null : _optionalValue(_universityController.text),
      department: skip ? null : _optionalValue(_departmentController.text),
      academicYear: skip ? null : _academicYear,
      preferredStudyTime: skip ? null : _studyTime,
      studyGoals: skip ? const [] : _studyGoals.toList(growable: false),
      language: widget.languageCode,
      theme: widget.themeName,
    );

    try {
      await widget.onSave(profile);
    } on Exception {
      if (mounted) {
        setState(() {
          _isSaving = false;
          _hasError = true;
        });
      }
    }
  }

  String? _optionalValue(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class _ProfileProgress extends StatelessWidget {
  const _ProfileProgress({required this.colors});

  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primarySoft,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(
            Icons.school_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: 1,
              minHeight: 5,
              color: colors.sage,
              backgroundColor: colors.surfaceMuted,
            ),
          ),
        ),
      ],
    );
  }
}

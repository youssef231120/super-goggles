import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/offline_profile_notice.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/app_header.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/progress_card.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/quick_action_card.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/section_header.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smart_student_planner/features/notifications/presentation/pages/notifications_page.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/planner_collection_page.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/subjects_page.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/tasks_page.dart';
import 'package:smart_student_planner/features/placeholders/presentation/pages/notes_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class HomePage extends StatelessWidget {
  const HomePage({required this.onNavigate, required this.profile, super.key});

  final ValueChanged<int> onNavigate;
  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final quickActions = [
      (
        label: l10n.quickTasks,
        icon: Icons.checklist_rounded,
        tint: colors.success,
        destination: 1,
      ),
      (
        label: l10n.quickCalendar,
        icon: Icons.calendar_month_rounded,
        tint: colors.gold,
        destination: 2,
      ),
      (
        label: l10n.quickFocus,
        icon: Icons.center_focus_strong_rounded,
        tint: colors.gold,
        destination: 3,
      ),
    ];

    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        final now = DateUtils.dateOnly(DateTime.now());
        final allTasks = state.items
            .where((item) => item.kind == PlannerKind.task)
            .toList(growable: false);
        final completedTasks = allTasks
            .where((item) => item.isCompleted)
            .length;
        final focusTasks = _selectFocusTasks(allTasks);
        final hasPlannerData =
            state.status == PlannerLoadStatus.success || state.items.isNotEmpty;
        final todayTasks = state.items
            .where(
              (item) =>
                  item.kind == PlannerKind.task &&
                  DateUtils.isSameDay(item.dateTime, now),
            )
            .toList(growable: false);
        final upcomingLectures = _upcoming(state.items, PlannerKind.lecture);
        final pendingAssignments =
            state.items
                .where(
                  (item) =>
                      item.kind == PlannerKind.assignment &&
                      item.status != 'submitted' &&
                      item.status != 'completed',
                )
                .toList(growable: false)
              ..sort(_compareByDate);
        final upcomingDeadlines = pendingAssignments
            .where(
              (item) =>
                  item.dateTime != null &&
                  !item.dateTime!.isBefore(DateTime.now()),
            )
            .toList(growable: false);
        final locale = Localizations.localeOf(context).toLanguageTag();
        final unreadNotifications = context.select<NotificationCubit, int>(
          (cubit) => cubit.state.unreadCount,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppHeader(
                        profile: profile,
                        unreadNotificationsCount: unreadNotifications,
                        onNotificationsTap: () => _openNotifications(context),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        DateFormat.yMMMMEEEEd(locale).format(DateTime.now()),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.foregroundMuted),
                      ),
                      if (profile.isFromOfflineCache) ...[
                        const SizedBox(height: AppSpacing.md),
                        const OfflineProfileNotice(),
                      ],
                      if (state.status == PlannerLoadStatus.failure) ...[
                        const SizedBox(height: AppSpacing.md),
                        _PlannerStatusMessage(
                          message: l10n.plannerLoadError,
                          actionLabel: l10n.retryAction,
                          onAction: context.read<PlannerCubit>().watch,
                        ),
                      ],
                      if (state.status == PlannerLoadStatus.loading &&
                          state.items.isEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        const LinearProgressIndicator(),
                      ] else ...[
                        if (hasPlannerData) ...[
                          const SizedBox(height: AppSpacing.lg),
                          ProgressCard(
                            completed: completedTasks,
                            total: allTasks.length,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            key: const ValueKey('home-quick-add'),
                            onPressed: () => _showQuickAdd(context),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(l10n.quickAdd),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.section),
                        SectionHeader(title: l10n.quickActions),
                        const SizedBox(height: AppSpacing.md),
                        GridView.builder(
                          itemCount: 4,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: constraints.maxWidth < 370
                                    ? 1
                                    : 2,
                                crossAxisSpacing: AppSpacing.sm,
                                mainAxisSpacing: AppSpacing.sm,
                                mainAxisExtent: 68,
                              ),
                          itemBuilder: (context, index) {
                            if (index == 3) {
                              return QuickActionCard(
                                key: const ValueKey('quick-notes'),
                                label: l10n.quickNotes,
                                icon: Icons.edit_note_rounded,
                                tint: colors.sage,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const NotesPage(),
                                  ),
                                ),
                              );
                            }
                            final action = quickActions[index];
                            return QuickActionCard(
                              label: action.label,
                              icon: action.icon,
                              tint: action.tint,
                              onTap: () => onNavigate(action.destination),
                            );
                          },
                        ),
                        if (hasPlannerData) ...[
                          const SizedBox(height: AppSpacing.section),
                          SectionHeader(
                            title: l10n.quickFocus,
                            actionLabel: l10n.seeAll,
                            onAction: () => onNavigate(1),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          if (focusTasks.isEmpty)
                            _emptySection(
                              icon: Icons.center_focus_strong_rounded,
                              title: l10n.tasksEmptyTitle,
                              description: l10n.tasksEmptyBody,
                              actionLabel: l10n.taskAdd,
                              onAction: () => _showQuickAdd(
                                context,
                                initialKind: PlannerKind.task,
                              ),
                            )
                          else
                            for (final task in focusTasks)
                              _DashboardTask(
                                item: task,
                                locale: locale,
                                onToggle: () => _toggleTask(context, task),
                              ),
                        ],
                        const SizedBox(height: AppSpacing.section),
                        SectionHeader(
                          title: l10n.todayTasks,
                          actionLabel: l10n.seeAll,
                          onAction: () => onNavigate(1),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (todayTasks.isEmpty)
                          _emptySection(
                            icon: Icons.checklist_rounded,
                            title: l10n.tasksEmptyTitle,
                            description: l10n.dashboardTodayTasksEmpty,
                            actionLabel: l10n.taskAdd,
                            onAction: () => _showQuickAdd(
                              context,
                              initialKind: PlannerKind.task,
                            ),
                          )
                        else
                          for (final task in todayTasks)
                            _DashboardTask(
                              item: task,
                              locale: locale,
                              onToggle: () => _toggleTask(context, task),
                            ),
                        const SizedBox(height: AppSpacing.section),
                        SectionHeader(title: l10n.upcomingLectures),
                        const SizedBox(height: AppSpacing.sm),
                        if (upcomingLectures.isEmpty)
                          _emptySection(
                            icon: Icons.school_outlined,
                            title: l10n.lecturesEmptyTitle,
                            description: l10n.lecturesEmptyBody,
                            actionLabel: l10n.lectureAdd,
                            onAction: () => _showQuickAdd(
                              context,
                              initialKind: PlannerKind.lecture,
                            ),
                          )
                        else
                          for (final lecture in upcomingLectures)
                            _DashboardRecord(
                              item: lecture,
                              locale: locale,
                              kindLabel: l10n.lecturesTitle,
                            ),
                        const SizedBox(height: AppSpacing.section),
                        SectionHeader(title: l10n.pendingAssignments),
                        const SizedBox(height: AppSpacing.sm),
                        if (pendingAssignments.isEmpty)
                          _emptySection(
                            icon: Icons.assignment_outlined,
                            title: l10n.assignmentsEmptyTitle,
                            description: l10n.assignmentsEmptyBody,
                            actionLabel: l10n.assignmentAdd,
                            onAction: () => _showQuickAdd(
                              context,
                              initialKind: PlannerKind.assignment,
                            ),
                          )
                        else
                          for (final assignment in pendingAssignments.take(3))
                            _DashboardRecord(
                              item: assignment,
                              locale: locale,
                              kindLabel: l10n.assignmentsTitle,
                            ),
                        const SizedBox(height: AppSpacing.section),
                        SectionHeader(title: l10n.upcomingDeadlines),
                        const SizedBox(height: AppSpacing.sm),
                        if (upcomingDeadlines.isEmpty)
                          _emptySection(
                            icon: Icons.event_busy_outlined,
                            title: l10n.deadlinesEmptyTitle,
                            description: l10n.deadlinesEmptyBody,
                            actionLabel: l10n.assignmentAdd,
                            onAction: () => _showQuickAdd(
                              context,
                              initialKind: PlannerKind.assignment,
                            ),
                          )
                        else
                          for (final assignment in upcomingDeadlines.take(3))
                            _DashboardRecord(
                              item: assignment,
                              locale: locale,
                              kindLabel: l10n.assignmentDeadline,
                            ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showQuickAdd(
    BuildContext context, {
    PlannerKind? initialKind,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final kind =
        initialKind ??
        await showModalBottomSheet<PlannerKind>(
          context: context,
          showDragHandle: true,
          builder: (sheetContext) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                _QuickAddOption(
                  kind: PlannerKind.task,
                  label: l10n.taskAdd,
                  icon: Icons.checklist_rounded,
                ),
                _QuickAddOption(
                  kind: PlannerKind.lecture,
                  label: l10n.lectureAdd,
                  icon: Icons.school_outlined,
                ),
                _QuickAddOption(
                  kind: PlannerKind.assignment,
                  label: l10n.assignmentAdd,
                  icon: Icons.assignment_outlined,
                ),
                _QuickAddOption(
                  kind: PlannerKind.appointment,
                  label: l10n.appointmentAdd,
                  icon: Icons.event_outlined,
                ),
                _QuickAddOption(
                  kind: PlannerKind.studyMaterial,
                  label: l10n.materialUpload,
                  icon: Icons.folder_open_outlined,
                ),
                _QuickAddOption(
                  kind: PlannerKind.subject,
                  label: l10n.subjectAdd,
                  icon: Icons.menu_book_rounded,
                ),
              ],
            ),
          ),
        );
    if (kind == null || !context.mounted) return;
    final cubit = context.read<PlannerCubit>();
    final page = switch (kind) {
      PlannerKind.task => Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: BlocProvider.value(
            value: cubit,
            child: const TasksPage(openEditorOnStart: true),
          ),
        ),
      ),
      PlannerKind.subject => BlocProvider.value(
        value: cubit,
        child: const SubjectsPage(),
      ),
      _ => BlocProvider.value(
        value: cubit,
        child: PlannerCollectionPage(kind: kind, openEditorOnStart: true),
      ),
    };
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _openNotifications(BuildContext context) async {
    final notificationCubit = context.read<NotificationCubit>();
    final plannerCubit = context.read<PlannerCubit>();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: notificationCubit),
            BlocProvider.value(value: plannerCubit),
          ],
          child: const NotificationsPage(),
        ),
      ),
    );
  }

  Widget _emptySection({
    required IconData icon,
    required String title,
    required String description,
    required String actionLabel,
    required VoidCallback onAction,
  }) => EmptyState(
    icon: icon,
    title: title,
    description: description,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  Future<void> _toggleTask(BuildContext context, PlannerItem task) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<PlannerCubit>().save(
        task.copyWith(status: task.isCompleted ? 'open' : 'completed'),
      );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.plannerSaveError)));
      }
    }
  }
}

class _QuickAddOption extends StatelessWidget {
  const _QuickAddOption({
    required this.kind,
    required this.label,
    required this.icon,
  });

  final PlannerKind kind;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    onTap: () => Navigator.pop(context, kind),
  );
}

class _DashboardTask extends StatelessWidget {
  const _DashboardTask({
    required this.item,
    required this.locale,
    required this.onToggle,
  });

  final PlannerItem item;
  final String locale;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final date = item.dateTime;
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: item.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          item.title,
          style: item.isCompleted
              ? const TextStyle(decoration: TextDecoration.lineThrough)
              : null,
        ),
        subtitle: Text(
          [
            if (item.subjectName?.isNotEmpty ?? false) item.subjectName!,
            if (date != null) DateFormat.jm(locale).format(date),
          ].join(' • '),
        ),
        onTap: onToggle,
      ),
    );
  }
}

class _DashboardRecord extends StatelessWidget {
  const _DashboardRecord({
    required this.item,
    required this.locale,
    required this.kindLabel,
  });

  final PlannerItem item;
  final String locale;
  final String kindLabel;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: Icon(
        item.kind == PlannerKind.lecture
            ? Icons.school_outlined
            : Icons.assignment_outlined,
      ),
      title: Text(item.title),
      subtitle: Text(
        [
          kindLabel,
          if (item.dateTime != null)
            DateFormat.yMMMd(locale).add_jm().format(item.dateTime!),
          if (item.subjectName?.isNotEmpty ?? false) item.subjectName!,
        ].join(' • '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}

class _PlannerStatusMessage extends StatelessWidget {
  const _PlannerStatusMessage({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(message),
      trailing: TextButton(onPressed: onAction, child: Text(actionLabel)),
    ),
  );
}

List<PlannerItem> _upcoming(List<PlannerItem> items, PlannerKind kind) {
  final now = DateTime.now();
  final upcoming =
      items
          .where(
            (item) =>
                item.kind == kind &&
                item.dateTime != null &&
                !item.dateTime!.isBefore(now),
          )
          .toList(growable: false)
        ..sort(_compareByDate);
  return upcoming.take(3).toList(growable: false);
}

List<PlannerItem> _selectFocusTasks(List<PlannerItem> tasks) {
  final focusTasks = tasks.where((task) => !task.isCompleted).toList();
  focusTasks.sort((left, right) {
    final priorityOrder = right.priority.index.compareTo(left.priority.index);
    if (priorityOrder != 0) return priorityOrder;
    final leftDate = left.dateTime ?? DateTime.utc(9999);
    final rightDate = right.dateTime ?? DateTime.utc(9999);
    return leftDate.compareTo(rightDate);
  });
  return focusTasks.take(3).toList(growable: false);
}

int _compareByDate(PlannerItem left, PlannerItem right) {
  final leftDate = left.dateTime ?? DateTime.utc(9999);
  final rightDate = right.dateTime ?? DateTime.utc(9999);
  return leftDate.compareTo(rightDate);
}

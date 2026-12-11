import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/offline_profile_notice.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/app_header.dart';
import 'package:smart_student_planner/features/home/presentation/home_dashboard_logic.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/home_entrance.dart';
import 'package:smart_student_planner/features/home/presentation/widgets/home_week_strip.dart';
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
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:smart_student_planner/features/notes/presentation/pages/notes_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    required this.onNavigate,
    required this.profile,
    this.onOpenAssistant,
    this.onOpenLearningHub,
    super.key,
  });

  final ValueChanged<int> onNavigate;
  final StudentProfile profile;
  final VoidCallback? onOpenAssistant;
  final VoidCallback? onOpenLearningHub;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _now;
  late DateTime _selectedDay;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _selectedDay = DateUtils.dateOnly(_now);
    _clock = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        final today = DateUtils.dateOnly(_now);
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
                  DateUtils.isSameDay(item.dateTime, today),
            )
            .toList(growable: false);
        final completedTodayTasks = todayTasks
            .where((item) => item.isCompleted)
            .length;
        final nextUpItem = homeNextUpItem(state.items, _now);
        final overdueTasks = homeOverdueTasks(state.items, _now);
        final weekDays = homeWeekDays(_selectedDay);
        final activityDays = homeActivityDays(state.items);
        final agendaItems = homeAgendaItemsForDay(state.items, _selectedDay);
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
              (item) => item.dateTime != null && !item.dateTime!.isBefore(_now),
            )
            .toList(growable: false);
        final agendaItemIds = agendaItems.map((item) => item.id).toSet();
        final upcomingDeadlineIds = upcomingDeadlines
            .map((item) => item.id)
            .toSet();
        final visibleFocusTasks = focusTasks
            .where((item) => !agendaItemIds.contains(item.id))
            .toList(growable: false);
        final visibleTodayTasks = todayTasks
            .where((item) => !agendaItemIds.contains(item.id))
            .toList(growable: false);
        final visibleUpcomingLectures = upcomingLectures
            .where((item) => !agendaItemIds.contains(item.id))
            .toList(growable: false);
        final visiblePendingAssignments = pendingAssignments
            .where(
              (item) =>
                  !agendaItemIds.contains(item.id) &&
                  !upcomingDeadlineIds.contains(item.id),
            )
            .toList(growable: false);
        final visibleUpcomingDeadlines = upcomingDeadlines
            .where((item) => !agendaItemIds.contains(item.id))
            .toList(growable: false);
        final locale = Localizations.localeOf(context).toLanguageTag();
        final unreadNotifications = context.select<NotificationCubit, int>(
          (cubit) => cubit.state.unreadCount,
        );
        final quickActions =
            <
              ({
                String key,
                String label,
                IconData icon,
                Color tint,
                VoidCallback onTap,
              })
            >[
              (
                key: 'quick-tasks',
                label: l10n.quickTasks,
                icon: Icons.checklist_rounded,
                tint: colors.success,
                onTap: () => widget.onNavigate(1),
              ),
              (
                key: 'quick-calendar',
                label: l10n.quickCalendar,
                icon: Icons.calendar_month_rounded,
                tint: colors.gold,
                onTap: () => widget.onNavigate(2),
              ),
              (
                key: 'quick-focus',
                label: l10n.quickFocus,
                icon: Icons.center_focus_strong_rounded,
                tint: colors.gold,
                onTap: () => widget.onNavigate(3),
              ),
              (
                key: 'quick-notes',
                label: l10n.quickNotes,
                icon: Icons.edit_note_rounded,
                tint: colors.sage,
                onTap: () => _openNotes(context),
              ),
              if (widget.onOpenAssistant case final openAssistant?)
                (
                  key: 'quick-assistant',
                  label: l10n.quickAssistant,
                  icon: Icons.auto_awesome_rounded,
                  tint: colors.gold,
                  onTap: openAssistant,
                ),
              if (widget.onOpenLearningHub case final openLearningHub?)
                (
                  key: 'quick-learning',
                  label: l10n.quickLearning,
                  icon: Icons.style_rounded,
                  tint: colors.sage,
                  onTap: openLearningHub,
                ),
            ];

        return LayoutBuilder(
          builder: (context, constraints) {
            return RefreshIndicator(
              onRefresh: context.read<PlannerCubit>().refresh,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                        HomeEntrance(
                          index: 0,
                          child: AppHeader(
                            profile: widget.profile,
                            now: _now,
                            completedTodayTasks: completedTodayTasks,
                            totalTodayTasks: todayTasks.length,
                            nextUpItem: nextUpItem,
                            unreadNotificationsCount: unreadNotifications,
                            onNotificationsTap: () =>
                                _openNotifications(context),
                          ),
                        ),
                        if (widget.profile.isFromOfflineCache) ...[
                          const SizedBox(height: AppSpacing.md),
                          const OfflineProfileNotice(),
                        ],
                        if (overdueTasks.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          HomeEntrance(
                            index: 1,
                            child: _OverdueTasksBanner(
                              count: overdueTasks.length,
                              onTap: () => widget.onNavigate(1),
                            ),
                          ),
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
                          if (hasPlannerData &&
                              (focusTasks.isEmpty ||
                                  visibleFocusTasks.isNotEmpty)) ...[
                            const SizedBox(height: AppSpacing.lg),
                            HomeEntrance(
                              index: 2,
                              child: ProgressCard(
                                completed: completedTasks,
                                total: allTasks.length,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          HomeEntrance(
                            index: 3,
                            child: SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                key: const ValueKey('home-quick-add'),
                                onPressed: () => _showQuickAdd(context),
                                icon: const Icon(Icons.add_rounded),
                                label: Text(l10n.quickAdd),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.section),
                          HomeEntrance(
                            index: 4,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SectionHeader(title: l10n.quickActions),
                                const SizedBox(height: AppSpacing.md),
                                GridView.builder(
                                  itemCount: quickActions.length,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount:
                                            constraints.maxWidth < 370 ? 1 : 2,
                                        crossAxisSpacing: AppSpacing.sm,
                                        mainAxisSpacing: AppSpacing.sm,
                                        mainAxisExtent: 76,
                                      ),
                                  itemBuilder: (context, index) {
                                    final action = quickActions[index];
                                    return HomeEntrance(
                                      index: index,
                                      child: QuickActionCard(
                                        key: ValueKey(action.key),
                                        label: action.label,
                                        icon: action.icon,
                                        tint: action.tint,
                                        onTap: action.onTap,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.section),
                          HomeEntrance(
                            index: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SectionHeader(title: l10n.calendarWeek),
                                const SizedBox(height: AppSpacing.sm),
                                HomeWeekStrip(
                                  days: weekDays,
                                  selectedDay: _selectedDay,
                                  activityDays: activityDays,
                                  onDaySelected: (day) => setState(
                                    () =>
                                        _selectedDay = DateUtils.dateOnly(day),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.lg),
                                SectionHeader(title: l10n.homeAgenda),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  DateFormat.yMMMMEEEEd(locale)
                                      .format(_selectedDay),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.foregroundMuted),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                if (agendaItems.isEmpty)
                                  _emptySection(
                                    icon: Icons.event_available_outlined,
                                    title: l10n.calendarNoEvents,
                                    description: l10n.calendarNoEventsBody,
                                    actionLabel: l10n.quickAdd,
                                    onAction: () => _showQuickAdd(context),
                                  )
                                else
                                  for (final item in agendaItems)
                                    if (item.kind == PlannerKind.task)
                                      _DashboardTask(
                                        key: ValueKey('home-agenda-${item.id}'),
                                        item: item,
                                        locale: locale,
                                        now: _now,
                                        onToggle: () =>
                                            _toggleTask(context, item),
                                        onSwipeComplete: () =>
                                            _markTaskComplete(context, item),
                                      )
                                    else
                                      _DashboardRecord(
                                        item: item,
                                        locale: locale,
                                        kindLabel: _kindLabel(l10n, item.kind),
                                      ),
                              ],
                            ),
                          ),
                        ],
                        if (hasPlannerData) ...[
                          const SizedBox(height: AppSpacing.section),
                          SectionHeader(
                            title: l10n.quickFocus,
                            actionLabel: l10n.seeAll,
                            onAction: () => widget.onNavigate(1),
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
                            for (final task in visibleFocusTasks)
                              _DashboardTask(
                                key: ValueKey('home-focus-${task.id}'),
                                item: task,
                                locale: locale,
                                now: _now,
                                onToggle: () => _toggleTask(context, task),
                                onSwipeComplete: () =>
                                    _markTaskComplete(context, task),
                              ),
                        ],
                        if (todayTasks.isEmpty ||
                            visibleTodayTasks.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.section),
                          SectionHeader(
                            title: l10n.todayTasks,
                            actionLabel: l10n.seeAll,
                            onAction: () => widget.onNavigate(1),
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
                            for (final task in visibleTodayTasks)
                              _DashboardTask(
                                key: ValueKey('home-today-${task.id}'),
                                item: task,
                                locale: locale,
                                now: _now,
                                onToggle: () => _toggleTask(context, task),
                                onSwipeComplete: () =>
                                    _markTaskComplete(context, task),
                              ),
                        ],
                        if (upcomingLectures.isEmpty ||
                            visibleUpcomingLectures.isNotEmpty) ...[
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
                            for (final lecture in visibleUpcomingLectures)
                              _DashboardRecord(
                                item: lecture,
                                locale: locale,
                                kindLabel: l10n.lecturesTitle,
                              ),
                        ],
                        if (pendingAssignments.isEmpty ||
                            visiblePendingAssignments.isNotEmpty) ...[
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
                            for (final assignment
                                in visiblePendingAssignments.take(3))
                              _DashboardRecord(
                                item: assignment,
                                locale: locale,
                                kindLabel: l10n.assignmentsTitle,
                              ),
                        ],
                        if (upcomingDeadlines.isEmpty ||
                            visibleUpcomingDeadlines.isNotEmpty) ...[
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
                            for (final assignment
                                in visibleUpcomingDeadlines.take(3))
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

  void _openNotes(BuildContext context) {
    final notesCubit = context.read<NotesCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: notesCubit, child: const NotesPage()),
      ),
    );
  }

  String _kindLabel(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
    PlannerKind.lecture => l10n.lecturesTitle,
    PlannerKind.assignment => l10n.assignmentsTitle,
    PlannerKind.appointment => l10n.appointmentsTitle,
    PlannerKind.task => l10n.todayTasks,
    PlannerKind.subject => l10n.subjectsTitle,
    PlannerKind.studyMaterial => l10n.materialsTitle,
  };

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

  Future<void> _markTaskComplete(BuildContext context, PlannerItem task) async {
    if (task.isCompleted) return;
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PlannerCubit>();
    try {
      await cubit.save(task.copyWith(status: 'completed'));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.homeTaskCompleted),
            action: SnackBarAction(
              label: l10n.undoAction,
              onPressed: () => unawaited(_undoTaskCompletion(context, task)),
            ),
          ),
        );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.plannerSaveError)));
      }
    }
  }

  Future<void> _undoTaskCompletion(
    BuildContext context,
    PlannerItem task,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<PlannerCubit>().save(
        task.copyWith(status: task.status),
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
    super.key,
    required this.item,
    required this.locale,
    required this.now,
    required this.onToggle,
    required this.onSwipeComplete,
  });

  final PlannerItem item;
  final String locale;
  final DateTime now;
  final VoidCallback onToggle;
  final Future<void> Function() onSwipeComplete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final date = item.dateTime;
    final priorityColor = switch (item.priority) {
      PlannerPriority.high => colors.error,
      PlannerPriority.medium => colors.gold,
      PlannerPriority.low => colors.sage,
    };
    final urgency = homeDeadlineUrgency(date, now);
    final urgencyLabel = switch (urgency) {
      HomeDeadlineUrgency.overdue => l10n.homeDueOverdue,
      HomeDeadlineUrgency.today => l10n.homeDueToday,
      HomeDeadlineUrgency.tomorrow => l10n.homeDueTomorrow,
      HomeDeadlineUrgency.later => l10n.homeDueInDays(
        homeDaysUntil(date!, now),
      ),
      null => null,
    };

    return Dismissible(
      key: ValueKey('home-task-${item.id}'),
      direction: item.isCompleted
          ? DismissDirection.none
          : DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await onSwipeComplete();
        return false;
      },
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
        decoration: BoxDecoration(
          color: colors.success,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(Icons.check_rounded, color: colors.onHero),
      ),
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: Checkbox(
                value: item.isCompleted,
                onChanged: (_) => onToggle(),
              ),
              title: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: item.isCompleted
                    ? Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: colors.foregroundMuted,
                      )
                    : null,
              ),
              subtitle: Text(
                [
                  if (item.subjectName?.isNotEmpty ?? false) item.subjectName!,
                  if (date != null) DateFormat.jm(locale).format(date),
                ].join(' • '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: onToggle,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                children: [
                  _TaskBadge(
                    label: switch (item.priority) {
                      PlannerPriority.high => l10n.priorityHigh,
                      PlannerPriority.medium => l10n.priorityMedium,
                      PlannerPriority.low => l10n.priorityLow,
                    },
                    color: priorityColor,
                  ),
                  if (urgencyLabel != null)
                    _TaskBadge(
                      label: urgencyLabel,
                      color: switch (urgency) {
                        HomeDeadlineUrgency.overdue ||
                        HomeDeadlineUrgency.today => colors.error,
                        HomeDeadlineUrgency.tomorrow => colors.gold,
                        HomeDeadlineUrgency.later => colors.sage,
                        null => colors.foregroundMuted,
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskBadge extends StatelessWidget {
  const _TaskBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: colors.isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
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
      leading: Icon(switch (item.kind) {
        PlannerKind.lecture => Icons.school_outlined,
        PlannerKind.assignment => Icons.assignment_outlined,
        PlannerKind.appointment => Icons.event_outlined,
        PlannerKind.task => Icons.checklist_rounded,
        PlannerKind.subject => Icons.menu_book_outlined,
        PlannerKind.studyMaterial => Icons.folder_open_outlined,
      }),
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

class _OverdueTasksBanner extends StatelessWidget {
  const _OverdueTasksBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final message = count == 1
        ? l10n.homeOverdueTask
        : l10n.homeOverdueTasks(count);
    return Material(
      key: const ValueKey('home-overdue-banner'),
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: colors.error),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: colors.error),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colors.error),
            ],
          ),
        ),
      ),
    );
  }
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

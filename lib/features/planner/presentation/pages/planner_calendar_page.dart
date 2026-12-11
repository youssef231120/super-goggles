import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/app_page_header.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/planner_collection_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

enum _CalendarMode { month, week, day }

class PlannerCalendarPage extends StatefulWidget {
  const PlannerCalendarPage({super.key});

  @override
  State<PlannerCalendarPage> createState() => _PlannerCalendarPageState();
}

class _PlannerCalendarPageState extends State<PlannerCalendarPage> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  _CalendarMode _mode = _CalendarMode.month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        if (state.status == PlannerLoadStatus.loading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == PlannerLoadStatus.failure && state.items.isEmpty) {
          return _CalendarError(onRetry: context.read<PlannerCubit>().watch);
        }

        final events = state.items
            .where(
              (item) =>
                  item.dateTime != null &&
                  DateUtils.isSameDay(item.dateTime, _selectedDate) &&
                  item.kind != PlannerKind.subject &&
                  item.kind != PlannerKind.studyMaterial,
            )
            .toList(growable: false);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: l10n.navCalendar,
                    icon: Icons.calendar_month_rounded,
                    action: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => setState(
                            () => _selectedDate = DateUtils.dateOnly(
                              DateTime.now(),
                            ),
                          ),
                          child: Text(l10n.calendarToday),
                        ),
                        IconButton(
                          tooltip: l10n.calendarAddAppointment,
                          onPressed: () =>
                              _openCollection(context, PlannerKind.appointment),
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ],
                    ),
                  ),
                  if (state.status == PlannerLoadStatus.failure) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.plannerLoadError),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  SegmentedButton<_CalendarMode>(
                    segments: [
                      ButtonSegment(
                        value: _CalendarMode.month,
                        label: Text(l10n.calendarMonth),
                        icon: const Icon(Icons.calendar_month_rounded),
                      ),
                      ButtonSegment(
                        value: _CalendarMode.week,
                        label: Text(l10n.calendarWeek),
                        icon: const Icon(Icons.view_week_rounded),
                      ),
                      ButtonSegment(
                        value: _CalendarMode.day,
                        label: Text(l10n.calendarDay),
                        icon: const Icon(Icons.today_rounded),
                      ),
                    ],
                    selected: {_mode},
                    onSelectionChanged: (selection) =>
                        setState(() => _mode = selection.first),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: colors.outline),
                      boxShadow: AppShadows.card(colors),
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: KeyedSubtree(
                        key: ValueKey(_mode),
                        child: switch (_mode) {
                          _CalendarMode.month => CalendarDatePicker(
                            initialDate: _selectedDate,
                            firstDate: DateTime(DateTime.now().year - 5),
                            lastDate: DateTime(DateTime.now().year + 10),
                            onDateChanged: (date) => setState(
                              () => _selectedDate = DateUtils.dateOnly(date),
                            ),
                          ),
                          _CalendarMode.week => _WeekSelector(
                            selectedDate: _selectedDate,
                            locale: locale,
                            onSelected: (date) =>
                                setState(() => _selectedDate = date),
                          ),
                          _CalendarMode.day => _DaySelector(
                            selectedDate: _selectedDate,
                            locale: locale,
                            onSelected: (date) =>
                                setState(() => _selectedDate = date),
                          ),
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    DateFormat.yMMMMd(locale).format(_selectedDate),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  if (events.isEmpty)
                    EmptyState(
                      icon: Icons.event_available_rounded,
                      title: l10n.calendarNoEvents,
                      description: l10n.calendarNoEventsBody,
                      actionLabel: l10n.calendarAddAppointment,
                      onAction: () =>
                          _openCollection(context, PlannerKind.appointment),
                    )
                  else
                    for (final event in events) ...[
                      _CalendarEventCard(
                        item: event,
                        locale: locale,
                        onManage: () => _openCollection(context, event.kind),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _openCollection(BuildContext context, PlannerKind kind) {
    final cubit = context.read<PlannerCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: PlannerCollectionPage(kind: kind),
        ),
      ),
    );
  }
}

class _WeekSelector extends StatelessWidget {
  const _WeekSelector({
    required this.selectedDate,
    required this.locale,
    required this.onSelected,
  });

  final DateTime selectedDate;
  final String locale;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final weekStart = DateUtils.dateOnly(
      selectedDate.subtract(Duration(days: selectedDate.weekday - 1)),
    );
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(7, (index) {
          final date = weekStart.add(Duration(days: index));
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: ChoiceChip(
              label: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(DateFormat.E(locale).format(date)),
                  Text(DateFormat.d(locale).format(date)),
                ],
              ),
              selected: DateUtils.isSameDay(date, selectedDate),
              onSelected: (_) => onSelected(date),
            ),
          );
        }),
      ),
    );
  }
}

class _DaySelector extends StatelessWidget {
  const _DaySelector({
    required this.selectedDate,
    required this.locale,
    required this.onSelected,
  });

  final DateTime selectedDate;
  final String locale;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        IconButton(
          tooltip: l10n.calendarPreviousDay,
          onPressed: () =>
              onSelected(selectedDate.subtract(const Duration(days: 1))),
          icon: const Icon(Icons.chevron_left_rounded),
        ),
        Expanded(
          child: Center(
            child: Text(DateFormat.yMMMMd(locale).format(selectedDate)),
          ),
        ),
        IconButton(
          tooltip: l10n.calendarNextDay,
          onPressed: () =>
              onSelected(selectedDate.add(const Duration(days: 1))),
          icon: const Icon(Icons.chevron_right_rounded),
        ),
      ],
    );
  }
}

class _CalendarEventCard extends StatelessWidget {
  const _CalendarEventCard({
    required this.item,
    required this.locale,
    required this.onManage,
  });

  final PlannerItem item;
  final String locale;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final date = item.dateTime!;
    final primary = Theme.of(context).colorScheme.primary;
    final details = [
      _eventKindLabel(l10n, item.kind),
      if (item.location?.isNotEmpty ?? false) item.location!,
      if (item.subjectName?.isNotEmpty ?? false) item.subjectName!,
    ].join(' • ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onManage,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 56,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(_eventIcon(item.kind), color: primary, size: 21),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.foreground),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      details,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.foregroundMuted),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 14, color: primary),
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          DateFormat.jm(locale).format(date),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.viewAction,
                onPressed: onManage,
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarError extends StatelessWidget {
  const _CalendarError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.plannerLoadError),
          TextButton(onPressed: onRetry, child: Text(l10n.retryAction)),
        ],
      ),
    );
  }
}

IconData _eventIcon(PlannerKind kind) => switch (kind) {
  PlannerKind.task => Icons.checklist_rounded,
  PlannerKind.lecture => Icons.school_outlined,
  PlannerKind.assignment => Icons.assignment_outlined,
  PlannerKind.appointment => Icons.event_outlined,
  PlannerKind.subject => Icons.menu_book_rounded,
  PlannerKind.studyMaterial => Icons.folder_open_outlined,
};

String _eventKindLabel(AppLocalizations l10n, PlannerKind kind) =>
    switch (kind) {
      PlannerKind.task => l10n.navTasks,
      PlannerKind.lecture => l10n.lecturesTitle,
      PlannerKind.assignment => l10n.assignmentsTitle,
      PlannerKind.appointment => l10n.appointmentsTitle,
      PlannerKind.subject => l10n.subjectsTitle,
      PlannerKind.studyMaterial => l10n.materialsTitle,
    };

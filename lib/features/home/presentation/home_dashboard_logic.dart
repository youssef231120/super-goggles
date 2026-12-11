import 'package:flutter/material.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';

enum HomeDeadlineUrgency { overdue, today, tomorrow, later }

int homeDaysUntil(DateTime dueAt, DateTime today) {
  final dueDay = DateUtils.dateOnly(dueAt);
  final todayDay = DateUtils.dateOnly(today);
  return DateTime.utc(dueDay.year, dueDay.month, dueDay.day)
      .difference(DateTime.utc(todayDay.year, todayDay.month, todayDay.day))
      .inDays;
}

DateTime homeWeekStart(DateTime date) {
  final day = DateUtils.dateOnly(date);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

List<DateTime> homeWeekDays(DateTime date) {
  final start = homeWeekStart(date);
  return List<DateTime>.generate(
    DateTime.daysPerWeek,
    (index) => start.add(Duration(days: index)),
    growable: false,
  );
}

Set<DateTime> homeActivityDays(List<PlannerItem> items) => {
  for (final item in items)
    if (_isAgendaKind(item.kind) && item.dateTime != null)
      DateUtils.dateOnly(item.dateTime!),
};

List<PlannerItem> homeAgendaItemsForDay(List<PlannerItem> items, DateTime day) {
  final matching = items
      .where(
        (item) =>
            _isAgendaKind(item.kind) &&
            item.dateTime != null &&
            DateUtils.isSameDay(item.dateTime, day),
      )
      .toList(growable: false);
  return matching..sort(_compareByDateTime);
}

List<PlannerItem> homeOverdueTasks(List<PlannerItem> items, DateTime now) =>
    items
        .where(
          (item) =>
              item.kind == PlannerKind.task &&
              !item.isCompleted &&
              item.dateTime != null &&
              item.dateTime!.isBefore(now),
        )
        .toList(growable: false)
      ..sort(_compareByDateTime);

PlannerItem? homeNextUpItem(List<PlannerItem> items, DateTime now) {
  final upcoming =
      items
          .where(
            (item) =>
                _isAgendaKind(item.kind) &&
                !(item.kind == PlannerKind.task && item.isCompleted) &&
                !(item.kind == PlannerKind.assignment && item.isCompleted) &&
                item.dateTime != null &&
                item.dateTime!.isAfter(now),
          )
          .toList(growable: false)
        ..sort(_compareByDateTime);
  return upcoming.isEmpty ? null : upcoming.first;
}

HomeDeadlineUrgency? homeDeadlineUrgency(DateTime? dueAt, DateTime now) {
  if (dueAt == null) return null;
  if (dueAt.isBefore(now)) return HomeDeadlineUrgency.overdue;

  final today = DateUtils.dateOnly(now);
  final dueDay = DateUtils.dateOnly(dueAt);
  if (DateUtils.isSameDay(dueDay, today)) return HomeDeadlineUrgency.today;

  final daysUntilDue = homeDaysUntil(dueDay, today);
  return daysUntilDue == 1
      ? HomeDeadlineUrgency.tomorrow
      : HomeDeadlineUrgency.later;
}

bool _isAgendaKind(PlannerKind kind) => switch (kind) {
  PlannerKind.task ||
  PlannerKind.lecture ||
  PlannerKind.assignment ||
  PlannerKind.appointment => true,
  PlannerKind.subject || PlannerKind.studyMaterial => false,
};

int _compareByDateTime(PlannerItem first, PlannerItem second) =>
    first.dateTime!.compareTo(second.dateTime!);

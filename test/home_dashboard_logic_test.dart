import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/home/presentation/home_dashboard_logic.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';

void main() {
  final now = DateTime(2026, 12, 11, 12);

  PlannerItem item(
    String id,
    PlannerKind kind, {
    DateTime? dateTime,
    String status = 'planned',
  }) => PlannerItem(
    id: id,
    userId: 'user',
    kind: kind,
    title: id,
    dateTime: dateTime,
    status: status,
  );

  test('home week starts on Monday and contains seven consecutive dates', () {
    final days = homeWeekDays(DateTime(2026, 12, 11));

    expect(days, hasLength(7));
    expect(days.first, DateTime(2026, 12, 7));
    expect(days.last, DateTime(2026, 12, 13));
  });

  test('agenda filters supported dated items and sorts by event time', () {
    final items = [
      item('later', PlannerKind.lecture, dateTime: DateTime(2026, 12, 11, 15)),
      item('subject', PlannerKind.subject, dateTime: DateTime(2026, 12, 11, 8)),
      item(
        'appointment',
        PlannerKind.appointment,
        dateTime: DateTime(2026, 12, 11, 10),
      ),
      item('undated', PlannerKind.task),
      item('earlier', PlannerKind.task, dateTime: DateTime(2026, 12, 11, 9)),
      item(
        'other-day',
        PlannerKind.assignment,
        dateTime: DateTime(2026, 12, 12, 9),
      ),
    ];

    expect(
      homeAgendaItemsForDay(
        items,
        DateTime(2026, 12, 11),
      ).map((value) => value.id),
      ['earlier', 'appointment', 'later'],
    );
  });

  test('activity markers use only dated agenda items', () {
    final items = [
      item('task', PlannerKind.task, dateTime: DateTime(2026, 12, 11, 9)),
      item('subject', PlannerKind.subject, dateTime: DateTime(2026, 12, 11)),
      item(
        'appointment',
        PlannerKind.appointment,
        dateTime: DateTime(2026, 12, 12),
      ),
    ];

    expect(homeActivityDays(items), {
      DateTime(2026, 12, 11),
      DateTime(2026, 12, 12),
    });
  });

  test('overdue list contains only incomplete tasks before now', () {
    final items = [
      item(
        'overdue',
        PlannerKind.task,
        dateTime: now.subtract(const Duration(minutes: 1)),
      ),
      item(
        'completed',
        PlannerKind.task,
        dateTime: now.subtract(const Duration(days: 1)),
        status: 'completed',
      ),
      item(
        'assignment',
        PlannerKind.assignment,
        dateTime: now.subtract(const Duration(days: 1)),
      ),
      item(
        'future',
        PlannerKind.task,
        dateTime: now.add(const Duration(days: 1)),
      ),
    ];

    expect(homeOverdueTasks(items, now).map((value) => value.id), ['overdue']);
  });

  test('next up is the earliest future incomplete agenda item', () {
    final items = [
      item(
        'later',
        PlannerKind.appointment,
        dateTime: now.add(const Duration(hours: 2)),
      ),
      item(
        'earlier',
        PlannerKind.assignment,
        dateTime: now.add(const Duration(minutes: 10)),
      ),
      item(
        'completed',
        PlannerKind.task,
        dateTime: now.add(const Duration(minutes: 1)),
        status: 'completed',
      ),
      item(
        'past',
        PlannerKind.lecture,
        dateTime: now.subtract(const Duration(minutes: 1)),
      ),
    ];

    expect(homeNextUpItem(items, now)?.id, 'earlier');
  });

  test(
    'deadline urgency distinguishes overdue, today, tomorrow, and later',
    () {
      expect(
        homeDeadlineUrgency(now.subtract(const Duration(minutes: 1)), now),
        HomeDeadlineUrgency.overdue,
      );
      expect(
        homeDeadlineUrgency(DateTime(2026, 12, 11, 18), now),
        HomeDeadlineUrgency.today,
      );
      expect(
        homeDeadlineUrgency(DateTime(2026, 12, 12, 9), now),
        HomeDeadlineUrgency.tomorrow,
      );
      expect(
        homeDeadlineUrgency(DateTime(2026, 12, 14), now),
        HomeDeadlineUrgency.later,
      );
      expect(homeDeadlineUrgency(null, now), isNull);
    },
  );
}

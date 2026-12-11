import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authenticated_user.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/authentication_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/profile_failure.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/authentication_repository.dart';
import 'package:smart_student_planner/features/authentication/domain/repositories/student_profile_repository.dart';
import 'package:smart_student_planner/features/notes/domain/entities/notes_failure.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_permission_status.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/settings/domain/settings_repository.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';
import 'package:smart_student_planner/main.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  testWidgets('home shows truthful empty states without demo data', (
    tester,
  ) async {
    await _pumpApp(tester, _MemorySettingsRepository());

    expect(find.textContaining('Alex Morgan'), findsOneWidget);
    expect(find.text('Task overview'), findsOneWidget);
    expect(find.text('0 of 0'), findsOneWidget);
    expect(find.text("Today's tasks"), findsOneWidget);
    expect(
      find.text('Tasks due today will appear here as you add them.'),
      findsOneWidget,
    );
    expect(find.text('Review cell biology'), findsNothing);
    expect(find.byKey(const ValueKey('home-quick-add')), findsOneWidget);
  });

  testWidgets('home task summary and focus update after task CRUD', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );

    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Undated study task',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-0')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('home-task-total'))).data,
      '1',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-task-completed')))
          .data,
      '0 of 1',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-task-remaining')))
          .data,
      '1',
    );
    await tester.ensureVisible(find.text('Undated study task'));
    expect(find.text('Undated study task'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-0')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('home-task-total'))).data,
      '1',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-task-completed')))
          .data,
      '1 of 1',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-task-remaining')))
          .data,
      '0',
    );
    expect(find.text('Undated study task'), findsNothing);
  });

  testWidgets('home dashboard shows actual tasks, lectures, and deadlines', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    final today = DateUtils.dateOnly(DateTime.now());
    planner.items.addAll([
      PlannerItem(
        id: 'done-today',
        userId: 'test-user',
        kind: PlannerKind.task,
        title: 'Review lab notes',
        status: 'completed',
        dateTime: today.add(const Duration(hours: 9)),
      ),
      PlannerItem(
        id: 'open-today',
        userId: 'test-user',
        kind: PlannerKind.task,
        title: 'Prepare lab questions',
        dateTime: today.add(const Duration(hours: 11)),
      ),
      PlannerItem(
        id: 'next-lecture',
        userId: 'test-user',
        kind: PlannerKind.lecture,
        title: 'Physics lecture',
        dateTime: today.add(const Duration(days: 1, hours: 10)),
      ),
      PlannerItem(
        id: 'assignment-deadline',
        userId: 'test-user',
        kind: PlannerKind.assignment,
        title: 'Submit essay',
        dateTime: today.add(const Duration(days: 2)),
      ),
    ]);
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );

    expect(find.text('1/2'), findsOneWidget);
    expect(find.text('Review lab notes'), findsOneWidget);
    expect(find.text('Prepare lab questions'), findsWidgets);
    expect(find.text('Physics lecture'), findsNWidgets(2));
    expect(find.text('Submit essay'), findsWidgets);
    expect(find.text('4 of 6'), findsNothing);
  });

  testWidgets('home week selection filters the agenda to that day', (
    tester,
  ) async {
    final tomorrow = DateUtils.dateOnly(DateTime.now())
        .add(const Duration(days: 1));
    final planner = _TestPlannerRepository()
      ..items.add(
        PlannerItem(
          id: 'tomorrow-task',
          userId: 'test-user',
          kind: PlannerKind.task,
          title: 'Tomorrow study session',
          dateTime: tomorrow.add(const Duration(hours: 10)),
        ),
      );
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );

    final agendaTask = find.byKey(const ValueKey('home-agenda-tomorrow-task'));
    expect(agendaTask, findsNothing);

    final weekDay = find.byKey(
      ValueKey(
        'home-week-day-${tomorrow.year}-${tomorrow.month}-${tomorrow.day}',
      ),
    );
    await tester.ensureVisible(weekDay);
    await tester.pumpAndSettle();
    await tester.tap(weekDay);
    await tester.pumpAndSettle();

    expect(agendaTask, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overdue banner appears only when a task is overdue', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    expect(find.byKey(const ValueKey('home-overdue-banner')), findsNothing);

    final yesterday = DateUtils.dateOnly(DateTime.now())
        .subtract(const Duration(days: 1));
    await planner.save(
      PlannerItem(
        id: 'overdue-task',
        userId: 'test-user',
        kind: PlannerKind.task,
        title: 'Overdue study task',
        dateTime: yesterday.add(const Duration(hours: 10)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('home-overdue-banner')), findsOneWidget);
    final overdueText = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('home-overdue-banner')),
        matching: find.byType(Text),
      ),
    );
    expect(overdueText.data, contains('1'));
  });

  testWidgets('Quick Add opens the selected creation flow', (tester) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );

    await tester.tap(find.byKey(const ValueKey('home-quick-add')));
    await tester.pumpAndSettle();
    expect(find.text('Add task'), findsWidgets);
    expect(find.text('Add lecture'), findsWidgets);
    expect(find.text('Add assignment'), findsWidgets);
    expect(find.text('Add appointment'), findsOneWidget);
    expect(find.text('Upload material'), findsOneWidget);
    expect(find.text('Add subject'), findsOneWidget);

    await tester.tap(find.text('Add lecture').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Organic chemistry lecture',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      planner.items
          .singleWhere((item) => item.kind == PlannerKind.lecture)
          .title,
      'Organic chemistry lecture',
    );
  });

  testWidgets('Quick Add task saves and updates the Home dashboard', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );

    await tester.tap(find.byKey(const ValueKey('home-quick-add')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Quick-added study task',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(planner.items.single.title, 'Quick-added study task');

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('home-task-total'))).data,
      '1',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-task-remaining')))
          .data,
      '1',
    );
  });

  testWidgets('bottom navigation and notes entry open real pages', (
    tester,
  ) async {
    await _pumpApp(tester, _MemorySettingsRepository());

    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    expect(find.text('No tasks yet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('focus-remaining-time')), findsOneWidget);
    expect(find.byKey(const ValueKey('focus-start-button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-0')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('quick-notes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('quick-notes')));
    await tester.pumpAndSettle();
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('A space for your thoughts'), findsOneWidget);
    expect(find.text('Add note'), findsOneWidget);
  });

  testWidgets('tasks can be created, completed, edited, and deleted', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add task').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Lab report');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Lab report'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(planner.items.single.isCompleted, isTrue);

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Final lab report',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Final lab report'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(planner.items, isEmpty);
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('tasks can be sorted by due date and priority', (tester) async {
    final planner = _TestPlannerRepository();
    final now = DateTime.now();
    planner.items.addAll([
      PlannerItem(
        id: 'later-high',
        userId: 'test-user',
        kind: PlannerKind.task,
        title: 'Zebra high priority',
        priority: PlannerPriority.high,
        dateTime: now.add(const Duration(days: 2)),
      ),
      PlannerItem(
        id: 'sooner-low',
        userId: 'test-user',
        kind: PlannerKind.task,
        title: 'Apple low priority',
        priority: PlannerPriority.low,
        dateTime: now.add(const Duration(days: 1)),
      ),
    ]);

    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();

    final highTask = find.byKey(const ValueKey('task-card-later-high'));
    final lowTask = find.byKey(const ValueKey('task-card-sooner-low'));
    expect(
      tester.getTopLeft(lowTask).dy,
      lessThan(tester.getTopLeft(highTask).dy),
    );

    await tester.tap(find.byKey(const ValueKey('tasks-sort-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Priority').last);
    await tester.pumpAndSettle();

    expect(
      tester.getTopLeft(highTask).dy,
      lessThan(tester.getTopLeft(lowTask).dy),
    );

    await tester.tap(find.byKey(const ValueKey('tasks-sort-dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Task title').last);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(lowTask).dy,
      lessThan(tester.getTopLeft(highTask).dy),
    );
  });

  testWidgets('task and subject layouts fit a small Arabic dark screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final planner = _TestPlannerRepository();
    planner.items.addAll([
      PlannerItem(
        id: 'arabic-subject',
        userId: 'test-user',
        kind: PlannerKind.subject,
        title: 'علوم الأحياء',
      ),
      PlannerItem(
        id: 'arabic-task',
        userId: 'test-user',
        kind: PlannerKind.task,
        title: 'مراجعة المحاضرة',
        subjectId: 'arabic-subject',
      ),
    ]);

    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      initialThemeMode: ThemeMode.dark,
      initialLocale: const Locale('ar'),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.menu_book_rounded).first);
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('subjects can be created, edited, linked, and safely deleted', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await tester.pumpAndSettle();
    expect(find.text('No subjects yet'), findsOneWidget);

    await tester.tap(find.text('Add subject'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Chemistry');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Chemistry'), findsOneWidget);
    final subject = planner.items.singleWhere(
      (item) => item.kind == PlannerKind.subject,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add task').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Lab preparation');
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chemistry').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final task = planner.items.singleWhere(
      (item) => item.kind == PlannerKind.task,
    );
    expect(task.subjectId, subject.id);
    expect(task.subjectName, 'Chemistry');

    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Organic chemistry',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      planner.items
          .singleWhere((item) => item.kind == PlannerKind.subject)
          .title,
      'Organic chemistry',
    );

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(
      planner.items.where((item) => item.kind == PlannerKind.subject),
      isEmpty,
    );
    expect(
      planner.items.where((item) => item.kind == PlannerKind.task),
      hasLength(1),
    );
  });

  testWidgets('lectures can be created, edited, and deleted', (tester) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More planner tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lectures'));
    await tester.pumpAndSettle();
    expect(find.text('No lectures yet'), findsOneWidget);

    await tester.tap(find.text('Add lecture').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Physics seminar');
    await tester.enterText(find.byType(TextFormField).at(2), 'Dr. Farah');
    await tester.enterText(find.byType(TextFormField).at(3), 'Room 12');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Physics seminar'), findsOneWidget);
    expect(
      planner.items
          .singleWhere((item) => item.kind == PlannerKind.lecture)
          .lecturer,
      'Dr. Farah',
    );

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Physics lecture');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Physics lecture'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(
      planner.items.where((item) => item.kind == PlannerKind.lecture),
      isEmpty,
    );
  });

  testWidgets('assignments support priorities, status updates, and deletion', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More planner tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assignments'));
    await tester.pumpAndSettle();
    expect(find.text('No assignments yet'), findsOneWidget);

    await tester.tap(find.text('Add assignment').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Research summary',
    );
    await tester.tap(find.byType(DropdownButtonFormField<PlannerPriority>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submitted').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Research summary'), findsOneWidget);
    var assignment = planner.items.singleWhere(
      (item) => item.kind == PlannerKind.assignment,
    );
    expect(assignment.priority, PlannerPriority.high);
    expect(assignment.status, 'submitted');

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Final research summary',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    assignment = planner.items.singleWhere(
      (item) => item.kind == PlannerKind.assignment,
    );
    expect(assignment.title, 'Final research summary');
    expect(assignment.status, 'submitted');

    await tester.tap(find.byIcon(Icons.more_vert).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(
      planner.items.where((item) => item.kind == PlannerKind.assignment),
      isEmpty,
    );
  });

  testWidgets('study materials are searchable and require an upload', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    planner.items.add(
      const PlannerItem(
        id: 'existing-material',
        userId: 'test-user',
        kind: PlannerKind.studyMaterial,
        title: 'Microscopy notes',
        attachments: [
          PlannerAttachment(
            name: 'cell-notes.pdf',
            storagePath: 'users/test-user/study_materials/item/cell-notes.pdf',
            downloadUrl: 'https://example.test/cell-notes.pdf',
            size: 128,
            contentType: 'application/pdf',
          ),
        ],
      ),
    );
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );
    await tester.tap(find.byKey(const ValueKey('navigation-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More planner tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Study materials'));
    await tester.pumpAndSettle();
    expect(find.text('Microscopy notes'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('study-material-search')),
      'biology',
    );
    await tester.pumpAndSettle();
    expect(find.text('No study materials match your search.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('study-material-search')),
      'microscopy',
    );
    await tester.pumpAndSettle();
    expect(find.text('Microscopy notes'), findsOneWidget);

    await tester.tap(find.text('Upload material').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'New notes');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Select at least one file before saving study material.'),
      findsOneWidget,
    );
  });

  testWidgets('calendar switches views and shows scheduled user events', (
    tester,
  ) async {
    final planner = _TestPlannerRepository();
    planner.items.add(
      PlannerItem(
        id: 'calendar-appointment',
        userId: 'test-user',
        kind: PlannerKind.appointment,
        title: 'Advisor meeting',
        dateTime: DateUtils.dateOnly(DateTime.now())
            .add(const Duration(hours: 13)),
        location: 'Student center',
      ),
    );
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      plannerRepository: planner,
    );

    await tester.tap(find.byKey(const ValueKey('navigation-2')));
    await tester.pumpAndSettle();
    expect(find.text('Advisor meeting'), findsOneWidget);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(find.text('Advisor meeting'), findsOneWidget);
    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.text('Advisor meeting'), findsOneWidget);

    await tester.tap(find.byTooltip('Add appointment'));
    await tester.pumpAndSettle();
    expect(find.text('Appointments'), findsOneWidget);
    expect(find.text('Advisor meeting'), findsOneWidget);

    await tester.tap(find.text('Add appointment').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Study group');
    await tester.enterText(find.byType(TextFormField).at(2), 'Library');
    await tester.ensureVisible(find.byTooltip('Appointment date and time'));
    await tester.tap(find.byTooltip('Appointment date and time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final created = planner.items.singleWhere(
      (item) => item.title == 'Study group',
    );
    expect(created.kind, PlannerKind.appointment);
    expect(created.location, 'Library');
    expect(created.dateTime, isNotNull);
  });

  testWidgets('language and theme switch immediately and are persisted', (
    tester,
  ) async {
    final repository = _MemorySettingsRepository();
    final profiles = _TestStudentProfileRepository();
    await _pumpApp(tester, repository, profileRepository: profiles);

    await tester.tap(find.byKey(const ValueKey('navigation-4')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Arabic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Arabic'));
    await tester.pumpAndSettle();

    expect(find.text('المظهر'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('اللغة'))),
      TextDirection.rtl,
    );
    expect(repository.savedLocale, const Locale('ar'));
    expect(profiles.savedProfile?.language, 'ar');

    await tester.ensureVisible(find.text('داكن'));
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('اللغة'))).brightness,
      Brightness.dark,
    );
    expect(repository.savedThemeMode, ThemeMode.dark);
    expect(profiles.savedProfile?.theme, 'dark');

    await tester.ensureVisible(find.text('فاتح'));
    await tester.tap(find.text('فاتح'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('اللغة'))).brightness,
      Brightness.light,
    );

    await tester.ensureVisible(find.text('النظام'));
    await tester.tap(find.text('النظام'));
    await tester.pumpAndSettle();
    expect(repository.savedThemeMode, ThemeMode.system);

    await tester.ensureVisible(find.text('English'));
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.text('Language'))),
      TextDirection.ltr,
    );
    expect(repository.savedLocale, const Locale('en'));
  });

  testWidgets('system theme follows device brightness changes', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      initialThemeMode: ThemeMode.system,
    );
    expect(
      Theme.of(tester.element(find.textContaining('Alex Morgan'))).brightness,
      Brightness.dark,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.textContaining('Alex Morgan'))).brightness,
      Brightness.light,
    );
  });

  testWidgets('home and profile fit a small Arabic dark-mode screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      initialThemeMode: ThemeMode.dark,
      initialLocale: const Locale('ar'),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('navigation-4')));
    await tester.pumpAndSettle();
    expect(find.text('المظهر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding changes language and completes into registration', (
    tester,
  ) async {
    final settings = _MemorySettingsRepository();
    await _pumpApp(
      tester,
      settings,
      onboardingCompleted: false,
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
      ),
    );

    expect(find.text('Organize Your Student Life'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('نظّم حياتك الدراسية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('العربية'))),
      TextDirection.rtl,
    );
    expect(settings.savedLocale, const Locale('ar'));

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    expect(find.text('أهلًا بعودتك'), findsOneWidget);
    expect(settings.onboardingCompleted, isTrue);
  });

  testWidgets('onboarding next, back, and get started navigate correctly', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final settings = _MemorySettingsRepository();
    await _pumpApp(
      tester,
      settings,
      onboardingCompleted: false,
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
      ),
    );

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Plan Your Study Smarter'), findsOneWidget);
    expect(find.bySemanticsLabel('Page 2 of 4'), findsOneWidget);
    semantics.dispose();

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Organize Your Student Life'), findsOneWidget);

    for (var page = 1; page < 4; page++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Everything In One Place'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(settings.onboardingCompleted, isTrue);
  });

  testWidgets('login validation is localized and does not leave the page', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      onboardingCompleted: true,
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('registration and password reset show validation errors', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      onboardingCompleted: true,
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
      ),
    );

    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your full name.'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset your password'), findsOneWidget);
    await tester.tap(find.text('Send reset link'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Reset your password'), findsOneWidget);
  });

  testWidgets('login stays usable on a small screen with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      onboardingCompleted: true,
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
      ),
    );
    await tester.showKeyboard(find.byType(TextFormField).first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('student profile can be skipped and personalizes home', (
    tester,
  ) async {
    final profileRepository = _EmptyStudentProfileRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      onboardingCompleted: true,
      profileRepository: profileRepository,
    );

    expect(find.text('Set Up Your Student Profile'), findsOneWidget);
    await tester.ensureVisible(find.text('Skip for now'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Alex Morgan'), findsOneWidget);
    expect(profileRepository.savedProfile?.fullName, 'Alex Morgan');
    expect(profileRepository.savedProfile?.university, isNull);
    expect(profileRepository.savedProfile?.studyGoals, isEmpty);
  });

  testWidgets('profile can be edited and cloud logout returns to login', (
    tester,
  ) async {
    final profiles = _TestStudentProfileRepository();
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      profileRepository: profiles,
    );

    await tester.tap(find.byKey(const ValueKey('navigation-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();
    expect(find.text('Edit your student profile'), findsOneWidget);

    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(profiles.savedProfile?.fullName, 'Alex Morgan');
    expect(find.textContaining('Alex Morgan'), findsOneWidget);
    expect(find.text('Your profile is ready. Welcome in.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-4')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Firebase setup failure is localized and does not fake login', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      onboardingCompleted: true,
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
        authenticationFailure: const AuthenticationFailure(
          AuthenticationFailureCode.configurationRequired,
        ),
      ),
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secure123');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Email and password sign-in isn't enabled for this Firebase project. Enable it in Firebase Console under Authentication > Sign-in method.",
      ),
      findsOneWidget,
    );
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Firebase setup failure is localized in Arabic RTL', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      onboardingCompleted: true,
      initialLocale: const Locale('ar'),
      authenticationRepository: _TestAuthenticationRepository(
        authenticated: false,
        authenticationFailure: const AuthenticationFailure(
          AuthenticationFailureCode.configurationRequired,
        ),
      ),
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secure123');
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'تسجيل الدخول بالبريد الإلكتروني وكلمة المرور غير مفعّل لهذا المشروع. فعّله من Firebase Console ضمن Authentication ثم Sign-in method.',
      ),
      findsOneWidget,
    );
    expect(
      Directionality.of(tester.element(find.text('أهلًا بعودتك'))),
      TextDirection.rtl,
    );
  });

  testWidgets('profile read failures show retry state rather than setup', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      profileRepository: _FailingStudentProfileRepository(),
    );

    expect(
      find.text('Your profile is temporarily unavailable'),
      findsOneWidget,
    );
    expect(
      find.text(
        "Your profile couldn't be reached. Check your connection and try again.",
      ),
      findsOneWidget,
    );
    expect(find.text('Set Up Your Student Profile'), findsNothing);
  });

  testWidgets('offline cached profile is clearly identified', (tester) async {
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      profileRepository: _OfflineCachedStudentProfileRepository(),
    );

    expect(
      find.text(
        'Offline: showing your last synced profile. Changes will need an internet connection to sync.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'notifications history supports unread badge, read state, and empty/error states',
    (tester) async {
      final notifications = _TestNotificationRepository();
      notifications.history.add(
        AppNotification(
          id: 'taskDeadline_t1',
          userId: 'test-user',
          itemId: 't1',
          type: NotificationType.taskDeadline,
          title: 'Task due soon: Lab report',
          body: 'Biology',
          eventDateTime: DateTime.now().add(const Duration(minutes: 30)),
          scheduledFor: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      );
      await _pumpApp(
        tester,
        _MemorySettingsRepository(),
        notificationRepository: notifications,
      );

      expect(find.text('1'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('home-notifications-button')));
      await tester.pumpAndSettle();
      expect(find.text('Task due soon: Lab report'), findsOneWidget);
      expect(find.text('1 unread'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('notifications-mark-all-read')),
      );
      await tester.pumpAndSettle();
      expect(notifications.history.single.isRead, isTrue);
      expect(find.text('1 unread'), findsNothing);

      await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('No notifications yet'), findsOneWidget);
    },
  );

  testWidgets('notification settings persist toggles and custom timing', (
    tester,
  ) async {
    final notifications = _TestNotificationRepository();
    final scheduler = _TestNotificationScheduler(
      permissionStatus: const NotificationPermissionStatus(
        notificationsGranted: false,
        exactAlarmsGranted: false,
      ),
    );
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      notificationRepository: notifications,
      notificationScheduler: scheduler,
    );

    await tester.tap(find.byKey(const ValueKey('navigation-4')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('profile-notifications-entry')),
    );
    await tester.tap(find.byKey(const ValueKey('profile-notifications-entry')));
    await tester.pumpAndSettle();

    expect(find.text('Reminder types'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('notification-toggle-taskDeadline')),
    );
    await tester.pumpAndSettle();
    expect(notifications.settings.taskRemindersEnabled, isFalse);

    await tester.tap(
      find.byKey(const ValueKey('notification-timing-upcomingLecture')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom timing').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '45');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(notifications.settings.lectureReminderMinutes, 45);
  });

  testWidgets('notifications fit a small Arabic dark-mode screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      initialThemeMode: ThemeMode.dark,
      initialLocale: const Locale('ar'),
    );
    await tester.tap(find.byKey(const ValueKey('home-notifications-button')));
    await tester.pumpAndSettle();
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'PlannerCollectionPage renders AppBar and back navigation works',
    (tester) async {
      await _pumpApp(tester, _MemorySettingsRepository());

      await tester.tap(find.byKey(const ValueKey('navigation-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More planner tools'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lectures'));
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Lectures'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('No tasks yet'), findsOneWidget);
    },
  );

  testWidgets(
    'Focus page runs countdown, pauses, resumes, resets, and fits Arabic dark mode',
    (tester) async {
      await _pumpApp(tester, _MemorySettingsRepository());

      await tester.tap(find.byKey(const ValueKey('navigation-3')));
      await tester.pumpAndSettle();

      expect(find.text('25:00'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('focus-preset-15')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('focus-preset-15')));
      await tester.pumpAndSettle();
      expect(find.text('15:00'), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('focus-start-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('focus-start-button')));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('14:58'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('focus-pause-button')));
      await tester.pump();
      expect(find.byKey(const ValueKey('focus-resume-button')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('focus-resume-button')));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('14:57'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('focus-reset-button')));
      await tester.pump();
      expect(find.text('15:00'), findsOneWidget);
      expect(find.byKey(const ValueKey('focus-start-button')), findsOneWidget);
    },
  );

  testWidgets('focus fits a small Arabic dark-mode screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _pumpApp(
      tester,
      _MemorySettingsRepository(),
      initialThemeMode: ThemeMode.dark,
      initialLocale: const Locale('ar'),
    );
    await tester.tap(find.byKey(const ValueKey('navigation-3')));
    await tester.pumpAndSettle();
    expect(find.text('التركيز'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Notes page supports validation, CRUD, search, and error/retry state',
    (tester) async {
      final notes = _TestNotesRepository();
      await _pumpApp(
        tester,
        _MemorySettingsRepository(),
        notesRepository: notes,
      );

      await tester.ensureVisible(find.byKey(const ValueKey('quick-notes')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('quick-notes')));
      await tester.pumpAndSettle();

      expect(find.text('A space for your thoughts'), findsOneWidget);

      await tester.tap(find.text('Add note').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('note-save-button')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a note title.'), findsOneWidget);
      expect(find.text('Enter note content.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        'Algorithms summary',
      );
      await tester.enterText(
        find.byKey(const ValueKey('note-content-field')),
        'Merge sort is O(n log n).',
      );
      await tester.tap(find.byKey(const ValueKey('note-save-button')));
      await tester.pumpAndSettle();
      expect(find.text('Algorithms summary'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('notes-search-field')),
        'chemistry',
      );
      await tester.pumpAndSettle();
      expect(find.text('No notes match your search.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('notes-search-field')),
        'Algorithms',
      );
      await tester.pumpAndSettle();
      expect(find.text('Algorithms summary'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('note-title-field')),
        'Algorithms & Complexity',
      );
      await tester.tap(find.byKey(const ValueKey('note-save-button')));
      await tester.pumpAndSettle();
      expect(find.text('Algorithms & Complexity'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.more_vert).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(find.text('A space for your thoughts'), findsOneWidget);

      notes.emitError(const NotesFailure(NotesFailureCode.network));
      await tester.pumpAndSettle();
      expect(
        find.text(
          "Couldn't load your notes. Check your connection and try again.",
        ),
        findsOneWidget,
      );
    },
  );
}

Future<void> _pumpApp(
  WidgetTester tester,
  SettingsRepository repository, {
  ThemeMode initialThemeMode = ThemeMode.system,
  Locale initialLocale = const Locale('en'),
  bool onboardingCompleted = true,
  AuthenticationRepository? authenticationRepository,
  StudentProfileRepository? profileRepository,
  PlannerRepository? plannerRepository,
  NotesRepository? notesRepository,
  NotificationRepository? notificationRepository,
  LocalNotificationScheduler? notificationScheduler,
}) async {
  await tester.pumpWidget(
    SmartStudentPlannerApp(
      settingsRepository: repository,
      initialThemeMode: initialThemeMode,
      initialLocale: initialLocale,
      onboardingCompleted: onboardingCompleted,
      authenticationRepository:
          authenticationRepository ?? _TestAuthenticationRepository(),
      profileRepository: profileRepository ?? _TestStudentProfileRepository(),
      plannerRepository: plannerRepository ?? _TestPlannerRepository(),
      notesRepository: notesRepository ?? _TestNotesRepository(),
      notificationRepository:
          notificationRepository ?? _TestNotificationRepository(),
      notificationScheduler:
          notificationScheduler ?? _TestNotificationScheduler(),
    ),
  );
  await tester.pumpAndSettle();
}

class _TestPlannerRepository implements PlannerRepository {
  int _nextId = 0;
  final List<PlannerItem> items = [];
  final _changes = StreamController<List<PlannerItem>>.broadcast(sync: true);

  @override
  String newId(String userId, PlannerKind kind) =>
      'test-${kind.name}-${_nextId++}';

  @override
  Stream<List<PlannerItem>> watchItems(String userId) =>
      Stream.multi((controller) {
        controller.add(List.unmodifiable(items));
        final subscription = _changes.stream.listen(
          controller.add,
          onError: controller.addError,
        );
        controller.onCancel = subscription.cancel;
      });

  @override
  Future<void> save(PlannerItem item) async {
    items.removeWhere((value) => value.id == item.id);
    items.add(item);
    _changes.add(List.unmodifiable(items));
  }

  @override
  Future<void> delete(PlannerItem item) async {
    items.removeWhere((value) => value.id == item.id);
    _changes.add(List.unmodifiable(items));
  }

  @override
  Future<void> deleteAttachment({
    required String userId,
    required PlannerAttachment attachment,
  }) async {}

  @override
  Future<PlannerAttachment> uploadAttachment({
    required String userId,
    required PlannerKind kind,
    required String itemId,
    required PlatformFile file,
    void Function(double progress)? onProgress,
  }) => throw UnsupportedError('Uploads are not used in widget tests.');
}

class _MemorySettingsRepository implements SettingsRepository {
  ThemeMode? savedThemeMode;
  Locale? savedLocale;
  bool? onboardingCompleted;

  @override
  Future<AppSettings> loadSettings() async => const AppSettings(
    themeMode: ThemeMode.system,
    locale: Locale('en'),
    onboardingCompleted: true,
  );

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    savedThemeMode = mode;
  }

  @override
  Future<void> saveLocale(Locale locale) async {
    savedLocale = locale;
  }

  @override
  Future<void> saveOnboardingCompleted(bool completed) async {
    onboardingCompleted = completed;
  }
}

class _TestAuthenticationRepository implements AuthenticationRepository {
  _TestAuthenticationRepository({
    this.authenticated = true,
    this.authenticationFailure,
  });

  final bool authenticated;
  final AuthenticationFailure? authenticationFailure;
  static const _user = AuthenticatedUser(
    userId: 'test-user',
    email: 'student@example.com',
    fullName: 'Alex Morgan',
  );

  @override
  Stream<AuthenticatedUser?> authStateChanges() =>
      Stream<AuthenticatedUser?>.value(authenticated ? _user : null);

  @override
  Future<AuthenticatedUser?> currentUser() async =>
      authenticated ? _user : null;

  @override
  Future<AuthenticatedUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async => _user;

  @override
  Future<AuthenticatedUser> signIn({
    required String email,
    required String password,
  }) async {
    final failure = authenticationFailure;
    if (failure != null) throw failure;
    return _user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {}

  @override
  Future<void> signOut() async {}
}

class _TestStudentProfileRepository implements StudentProfileRepository {
  StudentProfile? savedProfile;

  @override
  Future<StudentProfile?> getForUser(String userId) async =>
      savedProfile ??
      StudentProfile(
        userId: userId,
        fullName: 'Alex Morgan',
        email: 'student@example.com',
        language: 'en',
        theme: 'system',
      );

  @override
  Future<bool> exists(String userId) async => true;

  @override
  Future<void> create(StudentProfile profile) async {
    savedProfile = profile;
  }

  @override
  Future<void> update(StudentProfile profile) async {
    savedProfile = profile;
  }

  @override
  Future<void> delete(String userId) async {}
}

class _FailingStudentProfileRepository implements StudentProfileRepository {
  @override
  Future<StudentProfile?> getForUser(String userId) =>
      Future<StudentProfile?>.error(
        const ProfileFailure(ProfileFailureCode.network),
      );

  @override
  Future<bool> exists(String userId) async => false;

  @override
  Future<void> create(StudentProfile profile) async {}

  @override
  Future<void> update(StudentProfile profile) async {}

  @override
  Future<void> delete(String userId) async {}
}

class _OfflineCachedStudentProfileRepository
    implements StudentProfileRepository {
  @override
  Future<StudentProfile?> getForUser(String userId) async => StudentProfile(
    userId: userId,
    fullName: 'Alex Morgan',
    email: 'student@example.com',
    isFromOfflineCache: true,
    language: 'en',
    theme: 'system',
  );

  @override
  Future<bool> exists(String userId) async => true;

  @override
  Future<void> create(StudentProfile profile) async {}

  @override
  Future<void> update(StudentProfile profile) async {}

  @override
  Future<void> delete(String userId) async {}
}

class _EmptyStudentProfileRepository implements StudentProfileRepository {
  StudentProfile? savedProfile;

  @override
  Future<StudentProfile?> getForUser(String userId) async => null;

  @override
  Future<bool> exists(String userId) async => savedProfile != null;

  @override
  Future<void> create(StudentProfile profile) async {
    savedProfile = profile;
  }

  @override
  Future<void> update(StudentProfile profile) async {
    savedProfile = profile;
  }

  @override
  Future<void> delete(String userId) async {
    savedProfile = null;
  }
}

class _TestNotificationRepository implements NotificationRepository {
  NotificationSettings settings = const NotificationSettings(
    userId: 'test-user',
  );
  final List<AppNotification> history = [];
  final _settingsController = StreamController<NotificationSettings>.broadcast(
    sync: true,
  );
  final _historyController = StreamController<List<AppNotification>>.broadcast(
    sync: true,
  );

  @override
  Stream<NotificationSettings> watchSettings(String userId) => Stream.multi((
    c,
  ) {
    c.add(settings);
    final sub = _settingsController.stream.listen(c.add, onError: c.addError);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> saveSettings(NotificationSettings next) async {
    settings = next;
    _settingsController.add(settings);
  }

  @override
  Stream<List<AppNotification>> watchHistory(String userId) => Stream.multi((
    c,
  ) {
    c.add(List.unmodifiable(history));
    final sub = _historyController.stream.listen(c.add, onError: c.addError);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> upsertNotification(AppNotification notification) async {
    history.removeWhere((item) => item.id == notification.id);
    history.insert(0, notification);
    _historyController.add(List.unmodifiable(history));
  }

  @override
  Future<void> markAsRead({
    required String userId,
    required String notificationId,
  }) async {
    final index = history.indexWhere((item) => item.id == notificationId);
    if (index != -1) {
      history[index] = history[index].copyWith(isRead: true);
      _historyController.add(List.unmodifiable(history));
    }
  }

  @override
  Future<void> markAllAsRead(String userId) async {
    for (var i = 0; i < history.length; i++) {
      history[i] = history[i].copyWith(isRead: true);
    }
    _historyController.add(List.unmodifiable(history));
  }

  @override
  Future<void> deleteNotification({
    required String userId,
    required String notificationId,
  }) async {
    history.removeWhere((item) => item.id == notificationId);
    _historyController.add(List.unmodifiable(history));
  }
}

class _TestNotificationScheduler implements LocalNotificationScheduler {
  _TestNotificationScheduler({
    this.permissionStatus = const NotificationPermissionStatus(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    ),
  });

  NotificationPermissionStatus permissionStatus;
  final Map<int, DateTime> scheduled = {};

  @override
  Future<void> initialize({
    void Function(String? payload)? onNotificationTap,
  }) async {}

  @override
  Future<NotificationPermissionStatus> getPermissionStatus() async =>
      permissionStatus;

  @override
  Future<NotificationPermissionStatus> requestPermissions() async {
    permissionStatus = const NotificationPermissionStatus(
      notificationsGranted: true,
      exactAlarmsGranted: true,
    );
    return permissionStatus;
  }

  @override
  Future<bool> requestExactAlarmsPermission() async => true;

  @override
  Future<bool> openSystemSettings() async => true;

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required NotificationType type,
    String? payload,
  }) async {
    scheduled[id] = scheduledAt;
  }

  @override
  Future<void> showNow({
    required int id,
    required String title,
    required String body,
    required NotificationType type,
    String? payload,
  }) async {}

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.clear();
  }

  @override
  Future<List<int>> pendingIds() async => scheduled.keys.toList();
}

class _TestNotesRepository implements NotesRepository {
  int _nextId = 0;
  final List<StudyNote> notes = [];
  final _changes = StreamController<List<StudyNote>>.broadcast(sync: true);

  @override
  String newId(String userId) => 'test-note-${_nextId++}';

  @override
  Stream<List<StudyNote>> watchNotes(String userId) => Stream.multi((c) {
    c.add(List.unmodifiable(notes));
    final sub = _changes.stream.listen(c.add, onError: c.addError);
    c.onCancel = sub.cancel;
  });

  @override
  Future<void> saveNote(StudyNote note) async {
    notes.removeWhere((item) => item.id == note.id);
    notes.insert(0, note.copyWith(updatedAt: DateTime.now()));
    _changes.add(List.unmodifiable(notes));
  }

  @override
  Future<void> deleteNote({
    required String userId,
    required String noteId,
  }) async {
    notes.removeWhere((item) => item.id == noteId);
    _changes.add(List.unmodifiable(notes));
  }

  void emitError(Object error) {
    _changes.addError(error);
  }
}

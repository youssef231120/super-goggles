import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

/// Builds localized notification copy for reminder scheduling and UI labels.
abstract final class ReminderCopy {
  static ({String title, String body}) forItem({
    required AppLocalizations l10n,
    required String localeTag,
    required NotificationType type,
    required PlannerItem item,
  }) {
    final title = switch (type) {
      NotificationType.taskDeadline => l10n.notificationsTaskReminderTitle(
        item.title,
      ),
      NotificationType.assignmentDeadline =>
        l10n.notificationsAssignmentReminderTitle(item.title),
      NotificationType.upcomingLecture =>
        l10n.notificationsLectureReminderTitle(item.title),
    };
    final date = item.dateTime;
    final formattedTime = date == null
        ? ''
        : DateFormat.yMMMd(localeTag).add_jm().format(date);
    final parts = <String>[
      if (item.subjectName?.isNotEmpty ?? false) item.subjectName!,
      if (formattedTime.isNotEmpty)
        l10n.notificationsReminderTimeBody(formattedTime),
      if (item.location?.isNotEmpty ?? false) item.location!,
    ];
    return (title: title, body: parts.join(' • '));
  }

  static String formatLeadTime(AppLocalizations l10n, int minutes) {
    if (minutes % 1440 == 0) {
      return l10n.notificationsTimingDays(minutes ~/ 1440);
    }
    if (minutes % 60 == 0) {
      return l10n.notificationsTimingHours(minutes ~/ 60);
    }
    return l10n.notificationsTimingMinutes(minutes);
  }

  static String typeLabel(AppLocalizations l10n, NotificationType type) =>
      switch (type) {
        NotificationType.taskDeadline => l10n.notificationsTaskReminders,
        NotificationType.assignmentDeadline =>
          l10n.notificationsAssignmentReminders,
        NotificationType.upcomingLecture => l10n.notificationsLectureReminders,
      };

  static IconData typeIcon(NotificationType type) => switch (type) {
    NotificationType.taskDeadline => Icons.checklist_rounded,
    NotificationType.assignmentDeadline => Icons.assignment_outlined,
    NotificationType.upcomingLecture => Icons.school_outlined,
  };
}

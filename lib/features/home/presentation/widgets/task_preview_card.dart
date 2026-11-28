import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

enum TaskPriority { high, medium, low }

class TaskPreviewCard extends StatelessWidget {
  const TaskPreviewCard({
    required this.title,
    required this.subject,
    required this.time,
    required this.priority,
    required this.priorityLevel,
    required this.statusLabel,
    required this.isComplete,
    super.key,
  });

  final String title;
  final String subject;
  final String time;
  final String priority;
  final TaskPriority priorityLevel;
  final String statusLabel;
  final bool isComplete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final priorityColor = isComplete
        ? colors.success
        : priorityLevel == TaskPriority.high
        ? Theme.of(context).colorScheme.error
        : priorityLevel == TaskPriority.medium
        ? colors.gold
        : colors.sage;

    return Semantics(
      label: AppLocalizations.of(context)!
          .taskAccessibilityLabel(title, subject, time, statusLabel),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: colors.outline),
          boxShadow: AppShadows.card(colors),
        ),
        child: Row(
          children: [
            Icon(
              isComplete
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 23,
              color: isComplete ? colors.success : colors.foregroundMuted,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: colors.foreground,
                      decoration: isComplete
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: colors.foregroundMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          subject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.foregroundMuted),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.outline,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: priorityColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xxs),
                      Text(
                        priority,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.foregroundMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              time,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.foregroundMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

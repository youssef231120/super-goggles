import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';

class HomeWeekStrip extends StatelessWidget {
  const HomeWeekStrip({
    required this.days,
    required this.selectedDay,
    required this.activityDays,
    required this.onDaySelected,
    super.key,
  });

  final List<DateTime> days;
  final DateTime selectedDay;
  final Set<DateTime> activityDays;
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final colors = context.appColors;
    final numberFormat = NumberFormat.decimalPattern(locale);

    return Row(
      children: [
        for (final day in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.xxs),
              child: Semantics(
                button: true,
                selected: DateUtils.isSameDay(day, selectedDay),
                label: DateFormat.yMMMMEEEEd(locale).format(day),
                child: Material(
                  color: DateUtils.isSameDay(day, selectedDay)
                      ? colors.primarySoft
                      : colors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: InkWell(
                    key: ValueKey(
                      'home-week-day-${day.year}-${day.month}-${day.day}',
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    onTap: () => onDaySelected(day),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 66),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(
                          color: DateUtils.isSameDay(day, selectedDay)
                              ? Theme.of(context).colorScheme.primary
                              : colors.outline,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            DateFormat.E(locale).format(day),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: colors.foregroundMuted),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            numberFormat.format(day.day),
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: colors.foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color:
                                  activityDays.contains(DateUtils.dateOnly(day))
                                  ? colors.success
                                  : colors.surface.withValues(alpha: 0),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

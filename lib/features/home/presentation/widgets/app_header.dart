import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    required this.profile,
    required this.now,
    required this.completedTodayTasks,
    required this.totalTodayTasks,
    required this.nextUpItem,
    this.unreadNotificationsCount = 0,
    this.onNotificationsTap,
    super.key,
  });

  final StudentProfile profile;
  final DateTime now;
  final int completedTodayTasks;
  final int totalTodayTasks;
  final PlannerItem? nextUpItem;
  final int unreadNotificationsCount;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final greeting = switch (now.hour) {
      < 12 => l10n.homeGreetingMorning(profile.fullName),
      < 18 => l10n.homeGreetingAfternoon(profile.fullName),
      _ => l10n.homeGreetingEvening(profile.fullName),
    };
    final progress = totalTodayTasks == 0
        ? 0.0
        : completedTodayTasks / totalTodayTasks;
    final numberFormat = NumberFormat.decimalPattern(locale);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [colors.surface, colors.primarySoft],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.heroStart,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _initials(profile.fullName),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onHero,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.motivation,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.foregroundMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              _NotificationsButton(
                count: unreadNotificationsCount,
                onTap: onNotificationsTap,
                label: l10n.notificationsLabel,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(height: 1, color: colors.outline),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 15,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  DateFormat.yMMMMEEEEd(locale).format(now),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.foregroundMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedProgress, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: animatedProgress,
                        strokeWidth: 5,
                        backgroundColor: colors.heroMuted.withValues(
                          alpha: 0.3,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(colors.gold),
                      ),
                      Center(
                        child: Text(
                          '${numberFormat.format(completedTodayTasks)}/'
                          '${numberFormat.format(totalTodayTasks)}',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.foreground,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeTodayProgressLabel,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.foregroundMuted),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.homeNextUp,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: colors.foregroundMuted),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      nextUpItem?.title ?? l10n.homeNoUpcoming,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (nextUpItem?.dateTime case final nextTime?) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        l10n.homeStartsIn(
                          _formatCountdown(nextTime.difference(now), locale),
                        ),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.foregroundMuted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatCountdown(Duration remaining, String locale) {
    final minutes = remaining.inMinutes.clamp(0, 9999);
    final formatter = NumberFormat('00', locale);
    return '${formatter.format(minutes ~/ 60)}:'
        '${formatter.format(minutes % 60)}';
  }
}

class _NotificationsButton extends StatelessWidget {
  const _NotificationsButton({
    required this.count,
    required this.onTap,
    required this.label,
  });

  final int count;
  final VoidCallback? onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      button: onTap != null,
      label: label,
      child: InkWell(
        key: const ValueKey('home-notifications-button'),
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: colors.outline),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                size: 21,
                color: colors.foreground,
              ),
            ),
            if (count > 0)
              PositionedDirectional(
                top: -2,
                end: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onError,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _initials(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  if (parts.first.isEmpty) return '?';
  return parts.length == 1
      ? parts.first.substring(0, 1).toUpperCase()
      : '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
            .toUpperCase();
}

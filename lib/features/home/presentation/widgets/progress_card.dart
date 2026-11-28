import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({required this.completed, required this.total, super.key});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final progress = total == 0 ? 0.0 : completed / total;
    final numberFormat = NumberFormat.decimalPattern(locale);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [colors.heroStart, colors.heroEnd],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card(colors),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -58,
              top: -70,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.onHero.withValues(alpha: 0.06),
                    width: 28,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.taskOverviewTitle,
                              style: textTheme.titleMedium?.copyWith(
                                color: colors.onHero,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              l10n.taskOverviewSubtitle,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.heroMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      _ProgressRing(
                        progress: progress,
                        value: NumberFormat.percentPattern(locale)
                            .format(progress),
                        foreground: colors.onHero,
                        track: colors.onHero.withValues(alpha: 0.2),
                        progressColor: colors.gold,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    height: 1,
                    color: colors.onHero.withValues(alpha: 0.14),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _ProgressStat(
                          label: l10n.tasksTotal,
                          value: numberFormat.format(total),
                          valueKey: const ValueKey('home-task-total'),
                          icon: Icons.checklist_rounded,
                          foreground: colors.onHero,
                          muted: colors.heroMuted,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 38,
                        color: colors.onHero.withValues(alpha: 0.14),
                      ),
                      Expanded(
                        child: _ProgressStat(
                          label: l10n.tasksCompleted,
                          value: l10n.tasksCompletedCount(
                            numberFormat.format(completed),
                            numberFormat.format(total),
                          ),
                          valueKey: const ValueKey('home-task-completed'),
                          icon: Icons.task_alt_rounded,
                          foreground: colors.onHero,
                          muted: colors.heroMuted,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 38,
                        color: colors.onHero.withValues(alpha: 0.14),
                      ),
                      Expanded(
                        child: _ProgressStat(
                          label: l10n.tasksRemaining,
                          value: numberFormat.format(total - completed),
                          valueKey: const ValueKey('home-task-remaining'),
                          icon: Icons.schedule_rounded,
                          foreground: colors.onHero,
                          muted: colors.heroMuted,
                        ),
                      ),
                    ],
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

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.progress,
    required this.value,
    required this.foreground,
    required this.track,
    required this.progressColor,
  });

  final double progress;
  final String value;
  final Color foreground;
  final Color track;
  final Color progressColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Stack(
          fit: StackFit.expand,
          children: [
            CircularProgressIndicator(
              value: value,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              backgroundColor: track,
              color: progressColor,
            ),
            Center(
              child: Text(
                this.value,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.icon,
    required this.foreground,
    required this.muted,
  });

  final String label;
  final String value;
  final Key valueKey;
  final IconData icon;
  final Color foreground;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: muted),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: muted),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                key: valueKey,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

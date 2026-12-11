import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/focus/domain/entities/focus_timer_config.dart';
import 'package:smart_student_planner/features/focus/presentation/cubit/focus_state.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class FocusTimerCard extends StatelessWidget {
  const FocusTimerCard({
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onReset,
    super.key,
  });

  final FocusState state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final statusLabel = switch (state.status) {
      FocusTimerStatus.initial => l10n.focusStatusReady,
      FocusTimerStatus.running => l10n.focusStatusRunning,
      FocusTimerStatus.paused => l10n.focusStatusPaused,
      FocusTimerStatus.completed => l10n.focusStatusCompleted,
    };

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
              end: -54,
              top: -66,
              child: Container(
                width: 184,
                height: 184,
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs + 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.onHero.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          statusLabel,
                          key: const ValueKey('focus-status-label'),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.onHero,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      if (state.activeTaskTitle != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.checklist_rounded,
                              size: 16,
                              color: colors.gold,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 200),
                              child: Text(
                                state.activeTaskTitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.heroMuted),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: SizedBox(
                      width: 196,
                      height: 196,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              end: state.isInitial ? 0 : state.progress,
                            ),
                            duration: const Duration(milliseconds: 360),
                            curve: Curves.easeOutCubic,
                            builder: (context, progress, _) =>
                                CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 10,
                                  strokeCap: StrokeCap.round,
                                  backgroundColor: colors.onHero.withValues(
                                    alpha: 0.16,
                                  ),
                                  color: colors.gold,
                                ),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Text(
                                    _formatClock(state.remainingSeconds),
                                    key: const ValueKey('focus-remaining-time'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontSize: 40,
                                          fontWeight: FontWeight.w700,
                                          color: colors.onHero,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  l10n.focusDurationMinutes(
                                    state.selectedMinutes,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.heroMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _TimerControls(
                    state: state,
                    colors: colors,
                    l10n: l10n,
                    onStart: onStart,
                    onPause: onPause,
                    onResume: onResume,
                    onReset: onReset,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = safe ~/ 60;
    final seconds = safe % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

class _TimerControls extends StatelessWidget {
  const _TimerControls({
    required this.state,
    required this.colors,
    required this.l10n,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onReset,
  });

  final FocusState state;
  final AppColors colors;
  final AppLocalizations l10n;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final primaryButtonStyle = FilledButton.styleFrom(
      backgroundColor: colors.gold,
      foregroundColor: colors.heroStart,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );
    final secondaryButtonStyle = OutlinedButton.styleFrom(
      foregroundColor: colors.onHero,
      side: BorderSide(color: colors.onHero.withValues(alpha: 0.35)),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (state.isInitial)
          FilledButton.icon(
            key: const ValueKey('focus-start-button'),
            style: primaryButtonStyle,
            onPressed: onStart,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.focusStart),
          )
        else if (state.isRunning) ...[
          FilledButton.icon(
            key: const ValueKey('focus-pause-button'),
            style: primaryButtonStyle,
            onPressed: onPause,
            icon: const Icon(Icons.pause_rounded),
            label: Text(l10n.focusPause),
          ),
          OutlinedButton.icon(
            key: const ValueKey('focus-reset-button'),
            style: secondaryButtonStyle,
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.focusReset),
          ),
        ] else if (state.isPaused) ...[
          FilledButton.icon(
            key: const ValueKey('focus-resume-button'),
            style: primaryButtonStyle,
            onPressed: onResume,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.focusResume),
          ),
          OutlinedButton.icon(
            key: const ValueKey('focus-reset-button'),
            style: secondaryButtonStyle,
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.focusReset),
          ),
        ] else ...[
          FilledButton.icon(
            key: const ValueKey('focus-start-button'),
            style: primaryButtonStyle,
            onPressed: onStart,
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.focusStartAnother),
          ),
          OutlinedButton.icon(
            key: const ValueKey('focus-reset-button'),
            style: secondaryButtonStyle,
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.focusReset),
          ),
        ],
      ],
    );
  }
}

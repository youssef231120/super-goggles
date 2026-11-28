import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({required this.page, super.key});

  final int page;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;

    return Center(
      child: Container(
        width: width > 620 ? 400 : double.infinity,
        constraints: const BoxConstraints(maxWidth: 420),
        height: 260,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [colors.heroStart, colors.heroEnd],
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: AppShadows.card(colors),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            alignment: Alignment.center,
            children: [
              PositionedDirectional(
                end: -58,
                top: -78,
                child: _Halo(color: colors.onHero.withValues(alpha: 0.06)),
              ),
              PositionedDirectional(
                start: -72,
                bottom: -96,
                child: _Halo(color: colors.gold.withValues(alpha: 0.1)),
              ),
              switch (page) {
                0 => _OrganizerIllustration(l10n: l10n, colors: colors),
                1 => _ScheduleIllustration(l10n: l10n, colors: colors),
                2 => _AssistantIllustration(l10n: l10n, colors: colors),
                _ => _TogetherIllustration(l10n: l10n, colors: colors),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      height: 210,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 30),
      ),
    );
  }
}

class _OrganizerIllustration extends StatelessWidget {
  const _OrganizerIllustration({required this.l10n, required this.colors});

  final AppLocalizations l10n;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final cards = [
      (l10n.onboardingVisualTasks, Icons.check_circle_outline_rounded),
      (l10n.onboardingVisualLectures, Icons.menu_book_rounded),
      (l10n.onboardingVisualExams, Icons.event_note_rounded),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 88,
          height: 112,
          decoration: BoxDecoration(
            color: colors.gold,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 43,
            color: colors.heroStart,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var index = 0; index < cards.length; index++) ...[
              _IllustrationPill(
                label: cards[index].$1,
                icon: cards[index].$2,
                colors: colors,
              ),
              if (index != cards.length - 1)
                const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      ],
    );
  }
}

class _ScheduleIllustration extends StatelessWidget {
  const _ScheduleIllustration({required this.l10n, required this.colors});

  final AppLocalizations l10n;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 254,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onboardingVisualSchedule,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.foreground,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final item in [
            (l10n.onboardingVisualStudy, 0.82, colors.sage),
            (l10n.onboardingVisualFocus, 0.56, colors.gold),
            (l10n.onboardingVisualSmartPlan, 0.68, colors.success),
          ]) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.$1,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.foregroundMuted,
                    ),
                  ),
                ),
                Icon(Icons.circle_rounded, size: 8, color: item.$3),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: item.$2,
                minHeight: 6,
                color: item.$3,
                backgroundColor: colors.surfaceMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _AssistantIllustration extends StatelessWidget {
  const _AssistantIllustration({required this.l10n, required this.colors});

  final AppLocalizations l10n;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.gold,
            boxShadow: [
              BoxShadow(
                color: colors.gold.withValues(alpha: 0.22),
                blurRadius: 28,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Icon(
            Icons.auto_awesome_rounded,
            size: 44,
            color: colors.heroStart,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            _IllustrationPill(
              label: l10n.onboardingVisualFocus,
              icon: Icons.center_focus_strong_rounded,
              colors: colors,
            ),
            _IllustrationPill(
              label: l10n.onboardingVisualSmartPlan,
              icon: Icons.auto_awesome_rounded,
              colors: colors,
            ),
          ],
        ),
      ],
    );
  }
}

class _TogetherIllustration extends StatelessWidget {
  const _TogetherIllustration({required this.l10n, required this.colors});

  final AppLocalizations l10n;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _CalendarTile(
          label: l10n.onboardingVisualAcademic,
          icon: Icons.school_rounded,
          color: colors.sage,
          colors: colors,
        ),
        const SizedBox(width: AppSpacing.sm),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.gold,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Icon(Icons.add_rounded, color: colors.heroStart, size: 25),
        ),
        const SizedBox(width: AppSpacing.sm),
        _CalendarTile(
          label: l10n.onboardingVisualPersonal,
          icon: Icons.spa_rounded,
          color: colors.gold,
          colors: colors,
        ),
      ],
    );
  }
}

class _CalendarTile extends StatelessWidget {
  const _CalendarTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.colors,
  });

  final String label;
  final IconData icon;
  final Color color;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 132,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, color: colors.heroStart, size: 28),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationPill extends StatelessWidget {
  const _IllustrationPill({
    required this.label,
    required this.icon,
    required this.colors,
  });

  final String label;
  final IconData icon;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 180),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.sm,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.onHero.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.onHero.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: colors.gold),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onHero,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

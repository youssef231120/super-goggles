import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    required this.profile,
    this.unreadNotificationsCount = 0,
    this.onNotificationsTap,
    super.key,
  });

  final StudentProfile profile;
  final int unreadNotificationsCount;
  final VoidCallback? onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.greetingWithName(profile.fullName),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.foregroundMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.motivation,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.foregroundMuted),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          children: [
            Semantics(
              button: onNotificationsTap != null,
              label: l10n.notificationsLabel,
              child: InkWell(
                key: const ValueKey('home-notifications-button'),
                onTap: onNotificationsTap,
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
                    if (unreadNotificationsCount > 0)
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
                            unreadNotificationsCount > 99
                                ? '99+'
                                : '$unreadNotificationsCount',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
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
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline_rounded,
                size: 23,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

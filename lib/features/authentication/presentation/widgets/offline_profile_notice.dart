import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class OfflineProfileNotice extends StatelessWidget {
  const OfflineProfileNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: colors.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.cloud_off_outlined, color: colors.foregroundMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.profileOfflineCached,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}

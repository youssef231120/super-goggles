import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';

class FeaturePlaceholderPage extends StatelessWidget {
  const FeaturePlaceholderPage({
    required this.title,
    required this.messageTitle,
    required this.description,
    required this.icon,
    required this.backToHomeLabel,
    required this.onGoHome,
    super.key,
  });

  final String title;
  final String messageTitle;
  final String description;
  final IconData icon;
  final String backToHomeLabel;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: colors.foreground),
              ),
              const SizedBox(height: AppSpacing.xl),
              EmptyState(
                icon: icon,
                title: messageTitle,
                description: description,
                actionLabel: backToHomeLabel,
                onAction: onGoHome,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

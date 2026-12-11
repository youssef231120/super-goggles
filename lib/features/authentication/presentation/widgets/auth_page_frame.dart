import 'package:flutter/material.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/authentication/presentation/widgets/authentication_brand.dart';

class AuthPageFrame extends StatelessWidget {
  const AuthPageFrame({
    required this.title,
    required this.subtitle,
    required this.child,
    this.onBack,
    super.key,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 700;
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - AppSpacing.xxl,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              if (onBack != null)
                                IconButton(
                                  onPressed: onBack,
                                  tooltip: MaterialLocalizations.of(context)
                                      .backButtonTooltip,
                                  icon: const BackButtonIcon(),
                                ),
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: const AuthenticationBrand(),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: isCompact ? AppSpacing.xs : AppSpacing.lg,
                          ),
                          Container(
                            padding: EdgeInsets.all(
                              isCompact ? AppSpacing.md : AppSpacing.xl,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: [colors.heroStart, colors.heroEnd],
                              ),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              boxShadow: AppShadows.card(colors),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 42,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: colors.gold,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: isCompact
                                      ? AppSpacing.xs
                                      : AppSpacing.md,
                                ),
                                Text(
                                  title,
                                  textAlign: TextAlign.start,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: colors.onHero,
                                        fontSize: isCompact ? 22 : 26,
                                      ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  subtitle,
                                  textAlign: TextAlign.start,
                                  style:
                                      (isCompact
                                              ? Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                              : Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium)
                                          ?.copyWith(color: colors.heroMuted),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: isCompact ? AppSpacing.sm : AppSpacing.md,
                          ),
                          Container(
                            padding: EdgeInsets.all(
                              isCompact ? AppSpacing.sm : AppSpacing.lg,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: colors.outline),
                              boxShadow: AppShadows.card(colors),
                            ),
                            child: child,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

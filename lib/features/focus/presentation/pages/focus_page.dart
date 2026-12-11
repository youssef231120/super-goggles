import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/app_page_header.dart';
import 'package:smart_student_planner/features/focus/domain/entities/focus_timer_config.dart';
import 'package:smart_student_planner/features/focus/presentation/cubit/focus_cubit.dart';
import 'package:smart_student_planner/features/focus/presentation/cubit/focus_state.dart';
import 'package:smart_student_planner/features/focus/presentation/widgets/focus_timer_card.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class FocusPage extends StatelessWidget {
  const FocusPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return BlocBuilder<FocusCubit, FocusState>(
      builder: (context, state) {
        final openTasks = context.select<PlannerCubit, List<PlannerItem>>(
          (cubit) => cubit.state.items
              .where(
                (item) => item.kind == PlannerKind.task && !item.isCompleted,
              )
              .toList(growable: false),
        );
        final canChangeDuration = state.isInitial || state.isCompleted;

        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPageHeader(
                    title: l10n.navFocus,
                    subtitle: l10n.focusSubtitle,
                    icon: Icons.center_focus_strong_rounded,
                    action: state.completedSessions > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primarySoft,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                              border: Border.all(color: colors.outline),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 16,
                                  color: colors.success,
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Text(
                                  l10n.focusSessionsCompleted(
                                    state.completedSessions,
                                  ),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.foreground,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  FocusTimerCard(
                    state: state,
                    onStart: () => context.read<FocusCubit>().start(),
                    onPause: () => context.read<FocusCubit>().pause(),
                    onResume: () => context.read<FocusCubit>().resume(),
                    onReset: () => context.read<FocusCubit>().reset(),
                  ),
                  if (state.isCompleted) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      key: const ValueKey('focus-completed-banner'),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: colors.primarySoft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: colors.success.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.celebration_rounded,
                            color: colors.success,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.focusCompletedTitle,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(color: colors.foreground),
                                ),
                                const SizedBox(height: AppSpacing.xxs),
                                Text(
                                  l10n.focusCompletedBody,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.foregroundMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  _SectionCard(
                    colors: colors,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.focusDurationTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.foreground),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final minutes in FocusPresets.durationMinutes)
                              ChoiceChip(
                                key: ValueKey('focus-preset-$minutes'),
                                label: Text(l10n.focusDurationMinutes(minutes)),
                                selected: state.selectedMinutes == minutes,
                                onSelected: canChangeDuration
                                    ? (_) => context
                                          .read<FocusCubit>()
                                          .selectDuration(minutes)
                                    : null,
                              ),
                            ActionChip(
                              key: const ValueKey('focus-custom-duration'),
                              avatar: const Icon(Icons.tune_rounded, size: 16),
                              label: Text(l10n.focusCustomDuration),
                              onPressed: canChangeDuration
                                  ? () => _pickCustomDuration(
                                      context,
                                      state.selectedMinutes,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                        if (!canChangeDuration) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.focusResetToChangeDuration,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.foregroundMuted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SectionCard(
                    colors: colors,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.focusTaskLabel,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: colors.foreground),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        if (openTasks.isEmpty)
                          Text(
                            l10n.focusNoTasksHint,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.foregroundMuted),
                          )
                        else
                          DropdownButtonFormField<String>(
                            initialValue:
                                openTasks.any(
                                  (task) => task.title == state.activeTaskTitle,
                                )
                                ? state.activeTaskTitle
                                : '',
                            isExpanded: true,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: colors.surfaceRaised,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                                borderSide: BorderSide(color: colors.outline),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                                borderSide: BorderSide(color: colors.outline),
                              ),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: '',
                                child: Text(l10n.focusNoTaskSelected),
                              ),
                              ...openTasks.map(
                                (task) => DropdownMenuItem(
                                  value: task.title,
                                  child: Text(
                                    task.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (value) =>
                                context.read<FocusCubit>().selectTask(value),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickCustomDuration(
    BuildContext context,
    int currentMinutes,
  ) async {
    final cubit = context.read<FocusCubit>();
    final chosen = await showDialog<int>(
      context: context,
      builder: (_) => _CustomFocusMinutesDialog(initialMinutes: currentMinutes),
    );
    if (chosen != null && context.mounted) {
      cubit.selectDuration(chosen);
    }
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.colors, required this.child});

  final AppColors colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.card(colors),
      ),
      child: child,
    );
  }
}

class _CustomFocusMinutesDialog extends StatefulWidget {
  const _CustomFocusMinutesDialog({required this.initialMinutes});

  final int initialMinutes;

  @override
  State<_CustomFocusMinutesDialog> createState() =>
      _CustomFocusMinutesDialogState();
}

class _CustomFocusMinutesDialogState extends State<_CustomFocusMinutesDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: '${widget.initialMinutes}',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.focusCustomDuration),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: l10n.focusCustomMinutesLabel),
          validator: (value) {
            final parsed = int.tryParse(value?.trim() ?? '');
            if (parsed == null ||
                parsed < FocusPresets.minCustomMinutes ||
                parsed > FocusPresets.maxCustomMinutes) {
              return l10n.focusCustomMinutesInvalid;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.pop(context, int.parse(_controller.text.trim()));
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

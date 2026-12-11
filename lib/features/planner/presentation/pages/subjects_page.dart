import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.subjectsTitle)),
      body: BlocBuilder<PlannerCubit, PlannerState>(
        builder: (context, state) {
          if (state.status == PlannerLoadStatus.loading &&
              state.items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final subjects = state.items
              .where((item) => item.kind == PlannerKind.subject)
              .toList(growable: false);
          if (state.status == PlannerLoadStatus.failure &&
              state.items.isEmpty) {
            return _SubjectsError(onRetry: context.read<PlannerCubit>().watch);
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: subjects.isEmpty
                  ? SingleChildScrollView(
                      child: EmptyState(
                        icon: Icons.menu_book_rounded,
                        title: l10n.subjectsEmptyTitle,
                        description: l10n.subjectsEmptyBody,
                        actionLabel: l10n.subjectAdd,
                        onAction: () => _editSubject(context),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      children: [
                        for (final subject in subjects)
                          Builder(
                            builder: (context) {
                              final relatedItems = state.items
                                  .where(
                                    (item) =>
                                        item.subjectId == subject.id &&
                                        item.kind != PlannerKind.subject,
                                  )
                                  .toList(growable: false);
                              final relatedTasks = relatedItems
                                  .where(
                                    (item) =>
                                        item.kind == PlannerKind.task ||
                                        item.kind == PlannerKind.assignment,
                                  )
                                  .toList(growable: false);
                              final completedTasks = relatedTasks
                                  .where((item) => item.isCompleted)
                                  .length;
                              final subjectColor = Color(
                                subject.colorValue ?? 0xff173d32,
                              );

                              return Card(
                                clipBehavior: Clip.antiAlias,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                    AppSpacing.sm,
                                    AppSpacing.xs,
                                    AppSpacing.xs,
                                    AppSpacing.xs,
                                  ),
                                  child: ListTile(
                                    isThreeLine: relatedTasks.isNotEmpty,
                                    leading: Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: subjectColor.withValues(
                                          alpha: 0.14,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.sm,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.menu_book_rounded,
                                        color: subjectColor,
                                      ),
                                    ),
                                    title: Text(
                                      subject.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppSpacing.xxs,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.subjectRelatedCount(
                                              relatedItems.length,
                                            ),
                                          ),
                                          if (relatedTasks.isNotEmpty) ...[
                                            const SizedBox(
                                              height: AppSpacing.xs,
                                            ),
                                            Semantics(
                                              label: l10n.tasksCompleted,
                                              value: l10n.tasksCompletedCount(
                                                '$completedTasks',
                                                '${relatedTasks.length}',
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      AppRadius.pill,
                                                    ),
                                                child: LinearProgressIndicator(
                                                  value:
                                                      completedTasks /
                                                      relatedTasks.length,
                                                  minHeight: 5,
                                                  color: subjectColor,
                                                  backgroundColor: context
                                                      .appColors
                                                      .surfaceMuted,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.xxs,
                                            ),
                                            Text(
                                              '${l10n.tasksCompleted}: '
                                              '${l10n.tasksCompletedCount('$completedTasks', '${relatedTasks.length}')}',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    trailing: PopupMenuButton<String>(
                                      tooltip: l10n.editAction,
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _editSubject(context, subject);
                                        } else if (value == 'delete') {
                                          _deleteSubject(context, subject);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Text(l10n.editAction),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Text(l10n.deleteAction),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
            ),
          );
        },
      ),
      floatingActionButton: BlocBuilder<PlannerCubit, PlannerState>(
        builder: (context, state) {
          if (state.items.any((item) => item.kind == PlannerKind.subject)) {
            return FloatingActionButton.extended(
              onPressed: () => _editSubject(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.subjectAdd),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Future<void> _editSubject(
    BuildContext context, [
    PlannerItem? existing,
  ]) async {
    final cubit = context.read<PlannerCubit>();
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<_SubjectFormResult>(
      context: context,
      builder: (_) => _SubjectEditor(existing: existing),
    );
    if (result == null || !context.mounted) return;
    final subject =
        (existing ??
                PlannerItem(
                  id: cubit.repository.newId(cubit.userId, PlannerKind.subject),
                  userId: cubit.userId,
                  kind: PlannerKind.subject,
                  title: '',
                ))
            .copyWith(title: result.name, colorValue: result.colorValue);
    try {
      await cubit.save(subject);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.plannerSaveError)));
      }
    }
  }

  Future<void> _deleteSubject(BuildContext context, PlannerItem subject) async {
    final cubit = context.read<PlannerCubit>();
    final l10n = AppLocalizations.of(context)!;
    final relatedCount = cubit.items
        .where((item) => item.subjectId == subject.id)
        .length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.plannerDeleteTitle),
        content: Text(
          relatedCount == 0
              ? l10n.plannerDeleteConfirm
              : l10n.subjectDeleteRelated(relatedCount),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await cubit.delete(subject);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.plannerDeleteError)));
      }
    }
  }
}

class _SubjectEditor extends StatefulWidget {
  const _SubjectEditor({this.existing});

  final PlannerItem? existing;

  @override
  State<_SubjectEditor> createState() => _SubjectEditorState();
}

class _SubjectEditorState extends State<_SubjectEditor> {
  static const _colors = [
    0xff173d32,
    0xff8bae91,
    0xffd6b56d,
    0xff5b7c99,
    0xff9a6a72,
    0xff8b7651,
  ];

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.title);
  late int _colorValue = widget.existing?.colorValue ?? _colors.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.existing == null ? l10n.subjectAdd : l10n.subjectEdit),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.subjectName),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.validationNameRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(l10n.subjectColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final colorValue in _colors)
                  Semantics(
                    button: true,
                    selected: _colorValue == colorValue,
                    label: l10n.subjectColor,
                    child: InkWell(
                      onTap: () => setState(() => _colorValue = colorValue),
                      customBorder: const CircleBorder(),
                      child: CircleAvatar(
                        backgroundColor: Color(colorValue),
                        child: _colorValue == colorValue
                            ? const Icon(Icons.check, color: Colors.white)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ],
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
            Navigator.pop(
              context,
              _SubjectFormResult(_name.text.trim(), _colorValue),
            );
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

class _SubjectFormResult {
  const _SubjectFormResult(this.name, this.colorValue);

  final String name;
  final int colorValue;
}

class _SubjectsError extends StatelessWidget {
  const _SubjectsError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.plannerLoadError),
          TextButton(onPressed: onRetry, child: Text(l10n.retryAction)),
        ],
      ),
    );
  }
}

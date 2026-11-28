import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/subjects_page.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/planner_collection_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({this.openEditorOnStart = false, super.key});

  final bool openEditorOnStart;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _searchController = TextEditingController();
  String _statusFilter = 'all';
  PlannerPriority? _priorityFilter;

  @override
  void initState() {
    super.initState();
    if (widget.openEditorOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _editTask(context);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return BlocBuilder<PlannerCubit, PlannerState>(
      builder: (context, state) {
        final tasks = state.items
            .where((item) => item.kind == PlannerKind.task)
            .where((item) => _matches(item, _searchController.text))
            .where(
              (item) => _statusFilter == 'all' || item.status == _statusFilter,
            )
            .where(
              (item) =>
                  _priorityFilter == null || item.priority == _priorityFilter,
            )
            .toList(growable: false);
        final allTasks = state.items
            .where((item) => item.kind == PlannerKind.task)
            .toList(growable: false);

        if (state.status == PlannerLoadStatus.loading && state.items.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.navTasks,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(color: colors.foreground),
                        ),
                      ),
                      PopupMenuButton<PlannerKind>(
                        tooltip: l10n.plannerCollections,
                        onSelected: (kind) => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider.value(
                              value: context.read<PlannerCubit>(),
                              child: PlannerCollectionPage(kind: kind),
                            ),
                          ),
                        ),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: PlannerKind.lecture,
                            child: Text(l10n.lecturesTitle),
                          ),
                          PopupMenuItem(
                            value: PlannerKind.assignment,
                            child: Text(l10n.assignmentsTitle),
                          ),
                          PopupMenuItem(
                            value: PlannerKind.studyMaterial,
                            child: Text(l10n.materialsTitle),
                          ),
                        ],
                        icon: const Icon(Icons.more_horiz_rounded),
                      ),
                      IconButton(
                        tooltip: l10n.subjectsTitle,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => BlocProvider.value(
                              value: context.read<PlannerCubit>(),
                              child: const SubjectsPage(),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.menu_book_rounded),
                      ),
                      FilledButton.icon(
                        onPressed: () => _editTask(context),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.taskAdd),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l10n.plannerSearch,
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      DropdownButton<String>(
                        value: _statusFilter,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(
                            value: 'all',
                            child: Text(l10n.taskFilterAll),
                          ),
                          DropdownMenuItem(
                            value: 'open',
                            child: Text(l10n.taskFilterOpen),
                          ),
                          DropdownMenuItem(
                            value: 'completed',
                            child: Text(l10n.taskFilterCompleted),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _statusFilter = value ?? 'all'),
                      ),
                      DropdownButton<PlannerPriority?>(
                        value: _priorityFilter,
                        underline: const SizedBox.shrink(),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(l10n.taskFilterPriority),
                          ),
                          ...PlannerPriority.values.map(
                            (priority) => DropdownMenuItem(
                              value: priority,
                              child: Text(_priorityLabel(l10n, priority)),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _priorityFilter = value),
                      ),
                    ],
                  ),
                  if (state.status == PlannerLoadStatus.failure &&
                      state.errorCode != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _PlannerError(
                      message: l10n.plannerLoadError,
                      onRetry: context.read<PlannerCubit>().watch,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Expanded(
                    child: allTasks.isEmpty
                        ? SingleChildScrollView(
                            child: EmptyState(
                              icon: Icons.checklist_rounded,
                              title: l10n.tasksEmptyTitle,
                              description: l10n.tasksEmptyBody,
                              actionLabel: l10n.taskAdd,
                              onAction: () => _editTask(context),
                            ),
                          )
                        : tasks.isEmpty
                        ? Center(child: Text(l10n.plannerNoResults))
                        : ListView.separated(
                            itemCount: tasks.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) => _TaskCard(
                              item: tasks[index],
                              onToggle: () =>
                                  _toggleTask(context, tasks[index]),
                              onEdit: () => _editTask(context, tasks[index]),
                              onDelete: () =>
                                  _deleteTask(context, tasks[index]),
                            ),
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

  bool _matches(PlannerItem item, String query) {
    final value = query.trim().toLowerCase();
    return value.isEmpty ||
        item.title.toLowerCase().contains(value) ||
        item.description.toLowerCase().contains(value) ||
        (item.subjectName?.toLowerCase().contains(value) ?? false);
  }

  Future<void> _editTask(BuildContext context, [PlannerItem? existing]) async {
    final cubit = context.read<PlannerCubit>();
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<_TaskFormResult>(
      context: context,
      builder: (_) => _TaskEditor(
        existing: existing,
        subjects: cubit.items
            .where((item) => item.kind == PlannerKind.subject)
            .toList(growable: false),
      ),
    );
    if (result == null || !context.mounted) return;
    final item =
        (existing ??
                PlannerItem(
                  id: cubit.repository.newId(cubit.userId, PlannerKind.task),
                  userId: cubit.userId,
                  kind: PlannerKind.task,
                  title: '',
                ))
            .copyWith(
              title: result.title,
              description: result.description,
              subjectId: result.subjectId,
              clearSubjectId: result.subjectId == null,
              subjectName: result.subjectName,
              clearSubjectName: result.subjectName == null,
              dateTime: result.dateTime,
              clearDateTime: result.dateTime == null,
              priority: result.priority,
              status: result.completed ? 'completed' : 'open',
            );
    try {
      await cubit.save(item);
    } on Object {
      if (context.mounted) _showError(context, l10n.plannerSaveError);
    }
  }

  Future<void> _toggleTask(BuildContext context, PlannerItem task) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<PlannerCubit>().save(
        task.copyWith(status: task.isCompleted ? 'open' : 'completed'),
      );
    } on Object {
      if (context.mounted) _showError(context, l10n.plannerSaveError);
    }
  }

  Future<void> _deleteTask(BuildContext context, PlannerItem task) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.plannerDeleteTitle),
        content: Text(l10n.plannerDeleteConfirm),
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
      await context.read<PlannerCubit>().delete(task);
    } on Object {
      if (context.mounted) _showError(context, l10n.plannerDeleteError);
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final PlannerItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = item.dateTime;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Checkbox(value: item.isCompleted, onChanged: (_) => onToggle()),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      decoration: item.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (item.description.isNotEmpty)
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      Text(_priorityLabel(l10n, item.priority)),
                      if (date != null)
                        Text(
                          DateFormat.yMMMd(
                            Localizations.localeOf(context).toLanguageTag(),
                          ).add_jm().format(date),
                        ),
                      if (item.subjectName?.isNotEmpty ?? false)
                        Text(item.subjectName!),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') onEdit();
                if (value == 'delete') onDelete();
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                PopupMenuItem(value: 'delete', child: Text(l10n.deleteAction)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({this.existing, required this.subjects});

  final PlannerItem? existing;
  final List<PlannerItem> subjects;

  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late String _subjectId = widget.existing?.subjectId ?? '';
  late PlannerPriority _priority =
      widget.existing?.priority ?? PlannerPriority.medium;
  late DateTime? _dateTime = widget.existing?.dateTime;
  late bool _completed = widget.existing?.isCompleted ?? false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.existing == null ? l10n.taskAdd : l10n.taskEdit),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.taskTitle),
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.validationNameRequired
                    : null,
              ),
              TextFormField(
                controller: _description,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.taskDescription),
              ),
              DropdownButtonFormField<String>(
                initialValue: _subjectId,
                decoration: InputDecoration(
                  labelText: l10n.taskSubjectOptional,
                ),
                items: [
                  DropdownMenuItem(value: '', child: Text(l10n.subjectNone)),
                  ...widget.subjects.map(
                    (subject) => DropdownMenuItem(
                      value: subject.id,
                      child: Text(subject.title),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => _subjectId = value ?? ''),
              ),
              DropdownButtonFormField<PlannerPriority>(
                initialValue: _priority,
                decoration: InputDecoration(labelText: l10n.taskPriority),
                items: PlannerPriority.values
                    .map(
                      (priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(_priorityLabel(l10n, priority)),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _priority = value ?? _priority),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dateTime == null
                          ? l10n.taskNoDueDate
                          : DateFormat.yMMMd(
                              Localizations.localeOf(context).toLanguageTag(),
                            ).add_jm().format(_dateTime!),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.taskDueDate,
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded),
                  ),
                  if (_dateTime != null)
                    IconButton(
                      tooltip: l10n.clearAction,
                      onPressed: () => setState(() => _dateTime = null),
                      icon: const Icon(Icons.clear_rounded),
                    ),
                ],
              ),
              if (widget.existing != null)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _completed,
                  title: Text(l10n.taskMarkCompleted),
                  onChanged: (value) =>
                      setState(() => _completed = value ?? false),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.saveAction)),
      ],
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTime ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _dateTime == null
          ? TimeOfDay.now()
          : TimeOfDay.fromDateTime(_dateTime!),
    );
    if (time == null || !mounted) return;
    setState(
      () => _dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _TaskFormResult(
        title: _title.text.trim(),
        description: _description.text.trim(),
        subjectId: _subjectId.isEmpty ? null : _subjectId,
        subjectName: widget.subjects
            .where((subject) => subject.id == _subjectId)
            .firstOrNull
            ?.title,
        priority: _priority,
        dateTime: _dateTime,
        completed: _completed,
      ),
    );
  }
}

class _TaskFormResult {
  const _TaskFormResult({
    required this.title,
    required this.description,
    required this.subjectId,
    required this.subjectName,
    required this.priority,
    required this.dateTime,
    required this.completed,
  });

  final String title;
  final String description;
  final String? subjectId;
  final String? subjectName;
  final PlannerPriority priority;
  final DateTime? dateTime;
  final bool completed;
}

String _priorityLabel(AppLocalizations l10n, PlannerPriority priority) =>
    switch (priority) {
      PlannerPriority.low => l10n.priorityLow,
      PlannerPriority.medium => l10n.priorityMedium,
      PlannerPriority.high => l10n.priorityHigh,
    };

class _PlannerError extends StatelessWidget {
  const _PlannerError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.errorContainer,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Expanded(child: Text(message)),
          TextButton(
            onPressed: onRetry,
            child: Text(AppLocalizations.of(context)!.retryAction),
          ),
        ],
      ),
    ),
  );
}

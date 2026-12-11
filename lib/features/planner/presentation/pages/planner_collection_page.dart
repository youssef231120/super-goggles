import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class PlannerCollectionPage extends StatefulWidget {
  const PlannerCollectionPage({
    required this.kind,
    this.openEditorOnStart = false,
    super.key,
  });

  final PlannerKind kind;
  final bool openEditorOnStart;

  @override
  State<PlannerCollectionPage> createState() => _PlannerCollectionPageState();
}

class _PlannerCollectionPageState extends State<PlannerCollectionPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.openEditorOnStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _edit(context);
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
    return Scaffold(
      appBar: AppBar(title: Text(_title(l10n, widget.kind))),
      body: SafeArea(
        child: BlocBuilder<PlannerCubit, PlannerState>(
          builder: (context, state) {
            final items = state.items
                .where((item) => item.kind == widget.kind)
                .toList(growable: false);
            final query = _searchController.text.trim().toLowerCase();
            final filteredItems = items
                .where(
                  (item) =>
                      query.isEmpty ||
                      item.title.toLowerCase().contains(query) ||
                      item.description.toLowerCase().contains(query) ||
                      (item.subjectName?.toLowerCase().contains(query) ??
                          false),
                )
                .toList(growable: false);
            if (state.status == PlannerLoadStatus.loading &&
                state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == PlannerLoadStatus.failure &&
                state.items.isEmpty) {
              return _CollectionError(
                onRetry: context.read<PlannerCubit>().watch,
              );
            }
            return Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (items.isNotEmpty)
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: FilledButton.icon(
                            onPressed: () => _edit(context),
                            icon: const Icon(Icons.add_rounded),
                            label: Text(_addLabel(l10n, widget.kind)),
                          ),
                        ),
                      if (state.status == PlannerLoadStatus.failure) ...[
                        const SizedBox(height: AppSpacing.sm),
                        _CollectionErrorBanner(
                          message: l10n.plannerLoadError,
                          onRetry: context.read<PlannerCubit>().watch,
                        ),
                      ],
                      if (state.uploadProgress case final progress?) ...[
                        const SizedBox(height: AppSpacing.sm),
                        LinearProgressIndicator(value: progress),
                      ],
                      if (widget.kind == PlannerKind.studyMaterial) ...[
                        const SizedBox(height: AppSpacing.sm),
                        TextField(
                          key: const ValueKey('study-material-search'),
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: l10n.materialsSearch,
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
                      ],
                      if (items.isNotEmpty ||
                          widget.kind == PlannerKind.studyMaterial)
                        const SizedBox(height: AppSpacing.md),
                      Expanded(
                        child: items.isEmpty
                            ? SingleChildScrollView(
                                child: EmptyState(
                                  icon: _icon(widget.kind),
                                  title: _emptyTitle(l10n, widget.kind),
                                  description: _emptyBody(l10n, widget.kind),
                                  actionLabel: _addLabel(l10n, widget.kind),
                                  onAction: () => _edit(context),
                                ),
                              )
                            : filteredItems.isEmpty
                            ? Center(
                                child: Text(
                                  widget.kind == PlannerKind.studyMaterial
                                      ? l10n.materialsNoResults
                                      : l10n.plannerNoResults,
                                ),
                              )
                            : ListView.separated(
                                itemCount: filteredItems.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (context, index) => _RecordCard(
                                  item: filteredItems[index],
                                  onEdit: () =>
                                      _edit(context, filteredItems[index]),
                                  onDelete: () =>
                                      _delete(context, filteredItems[index]),
                                  onView: () =>
                                      _view(context, filteredItems[index]),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, [PlannerItem? existing]) async {
    final cubit = context.read<PlannerCubit>();
    final l10n = AppLocalizations.of(context)!;
    final subjects = cubit.items
        .where((item) => item.kind == PlannerKind.subject)
        .toList(growable: false);
    final result = await showDialog<_RecordResult>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _RecordEditor(
          kind: widget.kind,
          existing: existing,
          subjects: subjects,
        ),
      ),
    );
    if (result == null || !context.mounted) return;

    final item =
        (existing ??
                PlannerItem(
                  id: cubit.repository.newId(cubit.userId, widget.kind),
                  userId: cubit.userId,
                  kind: widget.kind,
                  title: '',
                ))
            .copyWith(
              title: result.title,
              description: result.description,
              subjectId: result.subjectId,
              clearSubjectId: result.subjectId == null,
              subjectName: result.subjectName,
              clearSubjectName: result.subjectName == null,
              lecturer: result.lecturer,
              clearLecturer: result.lecturer == null,
              location: result.location,
              clearLocation: result.location == null,
              dateTime: result.dateTime,
              clearDateTime: result.dateTime == null,
              endDateTime: result.endDateTime,
              clearEndDateTime: result.endDateTime == null,
              priority: result.priority,
              status: result.status,
              attachments: result.attachments,
            );
    try {
      await cubit.save(item);
      for (final removed in result.removedAttachments) {
        await cubit.deleteAttachment(removed);
      }
      final file = result.file;
      if (file != null) {
        final attachment = await cubit.uploadAttachment(
          kind: widget.kind,
          itemId: item.id,
          file: file,
        );
        await cubit.save(
          item.copyWith(attachments: [...result.attachments, attachment]),
        );
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.file == null
                  ? l10n.plannerSaveError
                  : l10n.plannerUploadError,
            ),
            action: result.file == null
                ? null
                : SnackBarAction(
                    label: l10n.retryAction,
                    onPressed: () => _retryUpload(
                      context,
                      item,
                      result.file!,
                      result.attachments,
                    ),
                  ),
          ),
        );
      }
    }
  }

  Future<void> _retryUpload(
    BuildContext context,
    PlannerItem item,
    PlatformFile file,
    List<PlannerAttachment> attachments,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final cubit = context.read<PlannerCubit>();
      final attachment = await cubit.uploadAttachment(
        kind: item.kind,
        itemId: item.id,
        file: file,
      );
      await cubit.save(
        item.copyWith(attachments: [...attachments, attachment]),
      );
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.plannerUploadError)));
      }
    }
  }

  Future<void> _delete(BuildContext context, PlannerItem item) async {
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
      await context.read<PlannerCubit>().delete(item);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.plannerDeleteError)));
      }
    }
  }

  void _view(BuildContext context, PlannerItem item) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (item.description.isNotEmpty) Text(item.description),
              if (item.subjectName != null) Text(item.subjectName!),
              if (item.lecturer != null) Text(item.lecturer!),
              if (item.location != null) Text(item.location!),
              if (item.dateTime != null)
                Text(_formatDate(context, item.dateTime!)),
              if (item.endDateTime != null)
                Text(_formatDate(context, item.endDateTime!)),
              for (final attachment in item.attachments)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.attach_file_rounded),
                  title: Text(attachment.name),
                  subtitle: Text(_formatSize(attachment.size)),
                  trailing: IconButton(
                    tooltip: l10n.materialOpen,
                    icon: const Icon(Icons.open_in_new_rounded),
                    onPressed: () =>
                        _openAttachment(context, attachment.downloadUrl),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.authGoBack),
          ),
        ],
      ),
    );
  }

  Future<void> _openAttachment(BuildContext context, String downloadUrl) async {
    final l10n = AppLocalizations.of(context)!;
    final uri = Uri.tryParse(downloadUrl);
    try {
      if (uri == null ||
          uri.scheme != 'https' ||
          !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        throw StateError('The attachment could not be opened.');
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.materialOpenError)));
      }
    }
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
    required this.onView,
  });

  final PlannerItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final details = [
      if (item.subjectName != null) item.subjectName!,
      if (item.dateTime != null) _formatDate(context, item.dateTime!),
      if (item.location?.isNotEmpty ?? false) item.location!,
      if (item.kind == PlannerKind.assignment)
        _priorityLabel(l10n, item.priority),
      if (item.kind == PlannerKind.assignment)
        _assignmentStatusLabel(l10n, item.status),
      if (item.attachments.isNotEmpty)
        l10n.plannerAttachmentCount(item.attachments.length),
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onView,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  _icon(item.kind),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(color: colors.foreground),
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        details.join(' • '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colors.foregroundMuted),
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l10n.viewAction,
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                  if (value == 'view') onView();
                },
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'view', child: Text(l10n.viewAction)),
                  PopupMenuItem(value: 'edit', child: Text(l10n.editAction)),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.deleteAction),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecordEditor extends StatefulWidget {
  const _RecordEditor({
    required this.kind,
    required this.subjects,
    this.existing,
  });

  final PlannerKind kind;
  final List<PlannerItem> subjects;
  final PlannerItem? existing;

  @override
  State<_RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<_RecordEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late final _lecturer = TextEditingController(text: widget.existing?.lecturer);
  late final _location = TextEditingController(text: widget.existing?.location);
  late String _subjectId = widget.existing?.subjectId ?? '';
  late String _status = widget.existing?.status ?? 'planned';
  late PlannerPriority _priority =
      widget.existing?.priority ?? PlannerPriority.medium;
  late DateTime? _dateTime = widget.existing?.dateTime;
  late DateTime? _endDateTime = widget.existing?.endDateTime;
  late final List<PlannerAttachment> _attachments = [
    ...?widget.existing?.attachments,
  ];
  final List<PlannerAttachment> _removedAttachments = [];
  PlatformFile? _file;
  bool _fileRequiredError = false;
  bool _dateRequiredError = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _lecturer.dispose();
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final editing = widget.existing != null;
    return AlertDialog(
      title: Text(
        editing ? _editLabel(l10n, widget.kind) : _addLabel(l10n, widget.kind),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _title,
                  autofocus: true,
                  decoration: InputDecoration(labelText: l10n.plannerTitle),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.validationNameRequired
                      : null,
                ),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: l10n.taskDescription),
                ),
                if (widget.subjects.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: _subjectId,
                    decoration: InputDecoration(
                      labelText: l10n.taskSubjectOptional,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(l10n.subjectNone),
                      ),
                      ...widget.subjects.map(
                        (subject) => DropdownMenuItem(
                          value: subject.id,
                          child: Text(subject.title),
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _subjectId = value ?? ''),
                  ),
                if (widget.kind == PlannerKind.lecture) ...[
                  TextFormField(
                    controller: _lecturer,
                    decoration: InputDecoration(
                      labelText: l10n.lectureLecturerOptional,
                    ),
                  ),
                ],
                if (widget.kind == PlannerKind.lecture ||
                    widget.kind == PlannerKind.appointment)
                  TextFormField(
                    controller: _location,
                    decoration: InputDecoration(
                      labelText: widget.kind == PlannerKind.appointment
                          ? l10n.appointmentLocationOptional
                          : l10n.lectureLocationOptional,
                    ),
                  ),
                if (widget.kind == PlannerKind.assignment)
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
                if (widget.kind == PlannerKind.assignment)
                  DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: InputDecoration(
                      labelText: l10n.assignmentStatus,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'planned',
                        child: Text(l10n.assignmentStatusPlanned),
                      ),
                      DropdownMenuItem(
                        value: 'inProgress',
                        child: Text(l10n.assignmentStatusInProgress),
                      ),
                      DropdownMenuItem(
                        value: 'submitted',
                        child: Text(l10n.assignmentStatusSubmitted),
                      ),
                      DropdownMenuItem(
                        value: 'completed',
                        child: Text(l10n.assignmentStatusCompleted),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _status = value ?? _status),
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (widget.kind != PlannerKind.studyMaterial)
                  _DateField(
                    label: switch (widget.kind) {
                      PlannerKind.lecture => l10n.lectureStartTime,
                      PlannerKind.assignment => l10n.assignmentDeadline,
                      _ => l10n.calendarAppointmentDate,
                    },
                    value: _dateTime,
                    onPick: () => _pickDate((value) {
                      _dateTime = value;
                      if (_endDateTime != null &&
                          _endDateTime!.isBefore(value)) {
                        _endDateTime = value.add(const Duration(hours: 1));
                      }
                    }),
                    onClear: () => setState(() => _dateTime = null),
                  ),
                if (_dateRequiredError)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.calendarAppointmentDateRequired,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (widget.kind == PlannerKind.lecture)
                  _DateField(
                    label: l10n.lectureEndTime,
                    value: _endDateTime,
                    onPick: () => _pickDate((value) => _endDateTime = value),
                    onClear: () => setState(() => _endDateTime = null),
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (widget.kind == PlannerKind.lecture ||
                    widget.kind == PlannerKind.assignment ||
                    widget.kind == PlannerKind.studyMaterial)
                  for (final attachment in _attachments)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.attach_file_rounded),
                      title: Text(attachment.name),
                      trailing: IconButton(
                        tooltip: l10n.deleteAction,
                        onPressed: () => setState(() {
                          _attachments.remove(attachment);
                          _removedAttachments.add(attachment);
                        }),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                if (widget.kind == PlannerKind.lecture ||
                    widget.kind == PlannerKind.assignment ||
                    widget.kind == PlannerKind.studyMaterial)
                  OutlinedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text(_file?.name ?? _filePrompt(l10n, widget.kind)),
                  ),
                if (_fileRequiredError)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.materialFileRequired,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (context.watch<PlannerCubit>().state.uploadProgress
                    case final progress?)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: LinearProgressIndicator(value: progress),
                  ),
              ],
            ),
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

  Future<void> _pickDate(void Function(DateTime) onDateSelected) async {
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
    setState(() {
      onDateSelected(
        DateTime(date.year, date.month, date.day, time.hour, time.minute),
      );
      if (widget.kind == PlannerKind.appointment) {
        _dateRequiredError = false;
      }
    });
  }

  Future<void> _pickFile() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const [
        'pdf',
        'doc',
        'docx',
        'ppt',
        'pptx',
        'png',
        'jpg',
        'jpeg',
        'webp',
      ],
    );
    if (!mounted || file == null) return;
    final size = await file.length();
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    if (size == null || size == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.plannerFileReadError)));
      return;
    }
    if (size > 10 * 1024 * 1024) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.plannerFileTooLarge)));
      return;
    }
    setState(() {
      _file = file;
      _fileRequiredError = false;
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.kind == PlannerKind.appointment && _dateTime == null) {
      setState(() => _dateRequiredError = true);
      return;
    }
    if (widget.kind == PlannerKind.studyMaterial &&
        _file == null &&
        _attachments.isEmpty) {
      setState(() => _fileRequiredError = true);
      return;
    }
    final subject = widget.subjects
        .where((item) => item.id == _subjectId)
        .firstOrNull;
    Navigator.pop(
      context,
      _RecordResult(
        title: _title.text.trim(),
        description: _description.text.trim(),
        subjectId: subject?.id,
        subjectName: subject?.title,
        lecturer: _nullable(_lecturer.text),
        location: _nullable(_location.text),
        dateTime: _dateTime,
        endDateTime: _endDateTime,
        status: _status,
        priority: _priority,
        attachments: _attachments,
        removedAttachments: _removedAttachments,
        file: _file,
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          value == null ? label : '$label: ${_formatDate(context, value!)}',
        ),
      ),
      IconButton(
        tooltip: label,
        onPressed: onPick,
        icon: const Icon(Icons.calendar_today_rounded),
      ),
      if (value != null)
        IconButton(
          tooltip: AppLocalizations.of(context)!.clearAction,
          onPressed: onClear,
          icon: const Icon(Icons.clear_rounded),
        ),
    ],
  );
}

class _RecordResult {
  const _RecordResult({
    required this.title,
    required this.description,
    required this.subjectId,
    required this.subjectName,
    required this.lecturer,
    required this.location,
    required this.dateTime,
    required this.endDateTime,
    required this.status,
    required this.priority,
    required this.attachments,
    required this.removedAttachments,
    required this.file,
  });

  final String title;
  final String description;
  final String? subjectId;
  final String? subjectName;
  final String? lecturer;
  final String? location;
  final DateTime? dateTime;
  final DateTime? endDateTime;
  final String status;
  final PlannerPriority priority;
  final List<PlannerAttachment> attachments;
  final List<PlannerAttachment> removedAttachments;
  final PlatformFile? file;
}

String _title(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => l10n.lecturesTitle,
  PlannerKind.assignment => l10n.assignmentsTitle,
  PlannerKind.appointment => l10n.appointmentsTitle,
  PlannerKind.studyMaterial => l10n.materialsTitle,
  PlannerKind.task => l10n.navTasks,
  PlannerKind.subject => l10n.subjectsTitle,
};

String _emptyTitle(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => l10n.lecturesEmptyTitle,
  PlannerKind.assignment => l10n.assignmentsEmptyTitle,
  PlannerKind.appointment => l10n.appointmentsEmptyTitle,
  PlannerKind.studyMaterial => l10n.materialsEmptyTitle,
  PlannerKind.task => l10n.tasksEmptyTitle,
  PlannerKind.subject => l10n.subjectsEmptyTitle,
};

String _emptyBody(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => l10n.lecturesEmptyBody,
  PlannerKind.assignment => l10n.assignmentsEmptyBody,
  PlannerKind.appointment => l10n.appointmentsEmptyBody,
  PlannerKind.studyMaterial => l10n.materialsEmptyBody,
  PlannerKind.task => l10n.tasksEmptyBody,
  PlannerKind.subject => l10n.subjectsEmptyBody,
};

String _addLabel(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => l10n.lectureAdd,
  PlannerKind.assignment => l10n.assignmentAdd,
  PlannerKind.appointment => l10n.appointmentAdd,
  PlannerKind.studyMaterial => l10n.materialUpload,
  PlannerKind.task => l10n.taskAdd,
  PlannerKind.subject => l10n.subjectAdd,
};

String _editLabel(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => l10n.lectureEdit,
  PlannerKind.assignment => l10n.assignmentEdit,
  PlannerKind.appointment => l10n.appointmentEdit,
  PlannerKind.studyMaterial => l10n.materialEdit,
  PlannerKind.task => l10n.taskEdit,
  PlannerKind.subject => l10n.subjectEdit,
};

String _filePrompt(AppLocalizations l10n, PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => l10n.lectureAttachFile,
  PlannerKind.assignment => l10n.assignmentAttachFile,
  PlannerKind.studyMaterial => l10n.materialChooseFile,
  _ => l10n.materialChooseFile,
};

IconData _icon(PlannerKind kind) => switch (kind) {
  PlannerKind.lecture => Icons.school_outlined,
  PlannerKind.assignment => Icons.assignment_outlined,
  PlannerKind.appointment => Icons.event_outlined,
  PlannerKind.studyMaterial => Icons.folder_open_outlined,
  PlannerKind.task => Icons.checklist_rounded,
  PlannerKind.subject => Icons.menu_book_rounded,
};

String _priorityLabel(AppLocalizations l10n, PlannerPriority priority) =>
    switch (priority) {
      PlannerPriority.low => l10n.priorityLow,
      PlannerPriority.medium => l10n.priorityMedium,
      PlannerPriority.high => l10n.priorityHigh,
    };

String _assignmentStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      'inProgress' => l10n.assignmentStatusInProgress,
      'submitted' => l10n.assignmentStatusSubmitted,
      'completed' => l10n.assignmentStatusCompleted,
      _ => l10n.assignmentStatusPlanned,
    };

String _formatDate(BuildContext context, DateTime date) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .add_jm()
        .format(date);

String _formatSize(int size) {
  if (size < 1024 * 1024) return '${(size / 1024).ceil()} KB';
  return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
}

String? _nullable(String value) => value.trim().isEmpty ? null : value.trim();

class _CollectionError extends StatelessWidget {
  const _CollectionError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.plannerLoadError, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            TextButton(onPressed: onRetry, child: Text(l10n.retryAction)),
          ],
        ),
      ),
    );
  }
}

class _CollectionErrorBanner extends StatelessWidget {
  const _CollectionErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.errorContainer,
    borderRadius: BorderRadius.circular(AppRadius.sm),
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

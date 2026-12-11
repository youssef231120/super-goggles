import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/notes/domain/entities/study_note.dart';
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_state.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notesHeading)),
      body: SafeArea(
        child: BlocBuilder<NotesCubit, NotesState>(
          builder: (context, state) {
            if (state.status == NotesLoadStatus.loading &&
                state.notes.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == NotesLoadStatus.failure &&
                state.notes.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: l10n.notesLoadError,
                  description: l10n.notesEmptyBody,
                  actionLabel: l10n.retryAction,
                  onAction: () => context.read<NotesCubit>().watch(),
                ),
              );
            }

            final query = _searchController.text.trim().toLowerCase();
            final filteredNotes = state.notes
                .where(
                  (note) =>
                      query.isEmpty ||
                      note.title.toLowerCase().contains(query) ||
                      note.content.toLowerCase().contains(query),
                )
                .toList(growable: false);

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
                      if (state.isSaving) ...[
                        const LinearProgressIndicator(),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (state.status == NotesLoadStatus.failure) ...[
                        _NotesErrorBanner(
                          message: l10n.notesLoadError,
                          onRetry: () => context.read<NotesCubit>().watch(),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (state.notes.isNotEmpty) ...[
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                key: const ValueKey('notes-search-field'),
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  hintText: l10n.notesSearch,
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
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            FilledButton.icon(
                              key: const ValueKey('notes-add-button'),
                              onPressed: state.isSaving
                                  ? null
                                  : () => _editNote(context),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(l10n.noteAdd),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Expanded(
                        child: state.notes.isEmpty
                            ? SingleChildScrollView(
                                child: EmptyState(
                                  icon: Icons.edit_note_rounded,
                                  title: l10n.notesEmptyTitle,
                                  description: l10n.notesEmptyBody,
                                  actionLabel: l10n.noteAdd,
                                  onAction: () => _editNote(context),
                                ),
                              )
                            : filteredNotes.isEmpty
                            ? Center(child: Text(l10n.notesNoResults))
                            : ListView.separated(
                                itemCount: filteredNotes.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm),
                                itemBuilder: (context, index) {
                                  final note = filteredNotes[index];
                                  return _NoteCard(
                                    note: note,
                                    colors: colors,
                                    onEdit: () => _editNote(context, note),
                                    onDelete: () => _deleteNote(context, note),
                                  );
                                },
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

  Future<void> _editNote(BuildContext context, [StudyNote? existing]) async {
    final cubit = context.read<NotesCubit>();
    final l10n = AppLocalizations.of(context)!;
    final result = await showDialog<_NoteFormResult>(
      context: context,
      builder: (_) => _NoteEditorDialog(existing: existing),
    );
    if (result == null || !context.mounted) return;

    final note =
        (existing ??
                StudyNote(
                  id: cubit.repository.newId(cubit.userId),
                  userId: cubit.userId,
                  title: '',
                  content: '',
                ))
            .copyWith(title: result.title, content: result.content);

    try {
      await cubit.saveNote(note);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.noteSaved)));
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.notesSaveError)));
      }
    }
  }

  Future<void> _deleteNote(BuildContext context, StudyNote note) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NotesCubit>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.noteDeleteTitle),
        content: Text(l10n.plannerDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancelAction),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await cubit.deleteNote(note.id);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.noteDeleted)));
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.notesDeleteError)));
      }
    }
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({
    required this.note,
    required this.colors,
    required this.onEdit,
    required this.onDelete,
  });

  final StudyNote note;
  final AppColors colors;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final timestamp = note.updatedAt ?? note.createdAt;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outline),
        boxShadow: AppShadows.card(colors),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    Icons.edit_note_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: colors.foreground),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        note.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.foregroundMuted,
                        ),
                      ),
                      if (timestamp != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormat.yMMMd(locale).add_jm().format(timestamp),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.foregroundMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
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
      ),
    );
  }
}

class _NoteEditorDialog extends StatefulWidget {
  const _NoteEditorDialog({this.existing});

  final StudyNote? existing;

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _titleController = TextEditingController(
    text: widget.existing?.title,
  );
  late final _contentController = TextEditingController(
    text: widget.existing?.content,
  );

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.existing != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.noteEdit : l10n.noteAdd),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('note-title-field'),
                  controller: _titleController,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: l10n.noteTitleLabel),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.noteTitleRequired
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const ValueKey('note-content-field'),
                  controller: _contentController,
                  maxLines: 5,
                  minLines: 3,
                  decoration: InputDecoration(labelText: l10n.noteContentLabel),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.noteContentRequired
                      : null,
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
        FilledButton(
          key: const ValueKey('note-save-button'),
          onPressed: _submit,
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _NoteFormResult(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
      ),
    );
  }
}

class _NoteFormResult {
  const _NoteFormResult({required this.title, required this.content});

  final String title;
  final String content;
}

class _NotesErrorBanner extends StatelessWidget {
  const _NotesErrorBanner({required this.message, required this.onRetry});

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

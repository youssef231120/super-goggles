import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/assistant/domain/entities/study_conversation.dart';
import 'package:smart_student_planner/features/assistant/presentation/cubit/assistant_cubit.dart';
import 'package:smart_student_planner/features/assistant/presentation/cubit/assistant_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class AssistantPage extends StatefulWidget {
  const AssistantPage({
    required this.subjects,
    required this.materials,
    required this.languageCode,
    super.key,
  });

  final List<PlannerItem> subjects;
  final List<PlannerItem> materials;
  final String languageCode;

  @override
  State<AssistantPage> createState() => _AssistantPageState();
}

class _AssistantPageState extends State<AssistantPage> {
  final _messageController = TextEditingController();
  String? _selectedSubjectId;

  @override
  void initState() {
    super.initState();
    context.read<AssistantCubit>().watchConversations();
    if (widget.subjects.isNotEmpty) {
      _selectedSubjectId = widget.subjects.first.id;
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return BlocBuilder<AssistantCubit, AssistantState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.assistantTitle),
            actions: [
              if (state.activeConversation != null)
                IconButton(
                  tooltip: l10n.assistantHistory,
                  onPressed: context.read<AssistantCubit>().showHistory,
                  icon: const Icon(Icons.history_rounded),
                ),
              if (state.activeConversation != null)
                IconButton(
                  tooltip: l10n.assistantSummarize,
                  onPressed: state.isSending
                      ? null
                      : () => _chooseMaterial(
                          context,
                          state,
                          generateQuestions: false,
                        ),
                  icon: const Icon(Icons.summarize_rounded),
                ),
              if (state.activeConversation != null)
                IconButton(
                  tooltip: l10n.assistantGenerateQuestions,
                  onPressed: state.isSending
                      ? null
                      : () => _chooseMaterial(
                          context,
                          state,
                          generateQuestions: true,
                        ),
                  icon: const Icon(Icons.quiz_outlined),
                ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (state.failure != null)
                  _FailureBanner(
                    message: _failureMessage(l10n, state.failure!),
                    onDismiss: () =>
                        context.read<AssistantCubit>().watchConversations(),
                  ),
                Expanded(
                  child: state.activeConversation == null
                      ? _historyView(context, state, l10n)
                      : _conversationView(context, state, colors, l10n),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _historyView(
    BuildContext context,
    AssistantState state,
    AppLocalizations l10n,
  ) {
    final subjects = widget.subjects;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(l10n.assistantDescription, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.lg),
        if (subjects.isEmpty)
          Text(l10n.assistantChooseSubject)
        else ...[
          DropdownButtonFormField<String>(
            initialValue:
                subjects.any((subject) => subject.id == _selectedSubjectId)
                ? _selectedSubjectId
                : subjects.first.id,
            decoration: InputDecoration(labelText: l10n.assistantSelectSubject),
            items: subjects
                .map(
                  (subject) => DropdownMenuItem(
                    value: subject.id,
                    child: Text(subject.title),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) => setState(() => _selectedSubjectId = value),
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: state.isLoading || _selectedSubjectId == null
                ? null
                : () {
                    final subject = subjects.firstWhere(
                      (item) => item.id == _selectedSubjectId,
                    );
                    context.read<AssistantCubit>().startConversation(
                      subjectId: subject.id,
                      subjectName: subject.title,
                    );
                  },
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(l10n.assistantNewConversation),
          ),
        ],
        const SizedBox(height: AppSpacing.section),
        Text(l10n.assistantHistory, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        if (state.isLoading && state.conversations.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (state.conversations.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              l10n.assistantEmptyHistory,
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final conversation in state.conversations)
            Card(
              child: ListTile(
                leading: const Icon(Icons.chat_bubble_outline_rounded),
                title: Text(
                  conversation.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(conversation.subjectName),
                onTap: () =>
                    context.read<AssistantCubit>().openConversation(conversation),
                trailing: IconButton(
                  tooltip: l10n.deleteAction,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => _confirmDelete(context, conversation, l10n),
                ),
              ),
            ),
      ],
    );
  }

  Widget _conversationView(
    BuildContext context,
    AssistantState state,
    AppColors colors,
    AppLocalizations l10n,
  ) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              state.activeConversation!.subjectName,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
        Expanded(
          child: state.messages.isEmpty && !state.isLoading
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      l10n.assistantNoMessages,
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: state.messages.length +
                      (state.isSending ? 1 : 0) +
                      (state.isLoading && state.messages.isEmpty ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= state.messages.length) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }
                    return _MessageBubble(
                      message: state.messages[index],
                      colors: colors,
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: l10n.assistantTypeMessage,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton.filled(
                tooltip: l10n.assistantAsk,
                onPressed: state.isSending
                    ? null
                    : () => _sendMessage(context),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _sendMessage(BuildContext context) async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;
    _messageController.clear();
    await context.read<AssistantCubit>().sendMessage(
      content,
      widget.languageCode,
    );
  }

  Future<void> _chooseMaterial(
    BuildContext context,
    AssistantState state,
    {required bool generateQuestions}
  ) async {
    final conversation = state.activeConversation;
    if (conversation == null) return;
    final materials = widget.materials
        .where(
          (material) =>
              material.subjectId == null ||
              material.subjectId == conversation.subjectId,
        )
        .toList(growable: false);
    final l10n = AppLocalizations.of(context)!;
    if (materials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.assistantNoMaterials)),
      );
      return;
    }
    final selected = await showModalBottomSheet<PlannerItem>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                l10n.assistantSelectMaterial,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final material in materials)
              ListTile(
                title: Text(material.title),
                subtitle: Text(
                  material.attachments.isEmpty
                      ? l10n.assistantNoMaterials
                      : material.attachments.first.name,
                ),
                onTap: () => Navigator.pop(context, material),
              ),
          ],
        ),
      ),
    );
    if (selected == null || !context.mounted) return;
    if (generateQuestions) {
      await context.read<AssistantCubit>().sendMessage(
        l10n.assistantPracticePrompt,
        widget.languageCode,
        materialId: selected.id,
      );
    } else {
      await context.read<AssistantCubit>().summarizeMaterial(
        materialId: selected.id,
        languageCode: widget.languageCode,
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    StudyConversation conversation,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.assistantDeleteConversation),
        content: Text(l10n.assistantDeleteConfirmation),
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
    if (confirmed == true && context.mounted) {
      await context.read<AssistantCubit>().deleteConversation(conversation.id);
    }
  }

  String _failureMessage(AppLocalizations l10n, AssistantFailure failure) =>
      switch (failure) {
        AssistantFailure.rateLimited => l10n.assistantRateLimit,
        AssistantFailure.unsupportedMaterial => l10n.assistantUnsupportedMaterial,
        AssistantFailure.permissionDenied => l10n.assistantPermissionError,
        AssistantFailure.invalidResponse => l10n.assistantInvalidResponse,
        AssistantFailure.unavailable || AssistantFailure.unknown =>
          l10n.assistantError,
      };
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.colors});

  final StudyMessage message;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == StudyMessageRole.user;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isUser ? colors.heroStart : colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: isUser ? null : Border.all(color: colors.outline),
        ),
        child: SelectableText(
          message.content,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isUser ? colors.onHero : colors.foreground,
          ),
        ),
      ),
    );
  }
}

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({required this.message, required this.onDismiss});

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) => MaterialBanner(
    content: Text(message),
    leading: const Icon(Icons.error_outline_rounded),
    actions: [
      TextButton(
        onPressed: onDismiss,
        child: Text(AppLocalizations.of(context)!.retryAction),
      ),
    ],
  );
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/flashcards/domain/entities/study_flashcard.dart';
import 'package:smart_student_planner/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:smart_student_planner/features/flashcards/presentation/cubit/flashcards_state.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({
    required this.subjects,
    required this.materials,
    required this.languageCode,
    super.key,
  });

  final List<PlannerItem> subjects;
  final List<PlannerItem> materials;
  final String languageCode;

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  String _subjectFilter = 'all';

  @override
  void initState() {
    super.initState();
    context.read<FlashcardsCubit>().watch();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        final cards = state.cards
            .where(
              (card) =>
                  _subjectFilter == 'all' || card.subjectId == _subjectFilter,
            )
            .toList(growable: false);
        final knownCount = cards
            .where((card) => card.reviewStatus == FlashcardReviewStatus.known)
            .length;
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _subjectFilter,
                      decoration: InputDecoration(
                        labelText: l10n.studySubject,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text(l10n.allSubjects),
                        ),
                        ...widget.subjects.map(
                          (subject) => DropdownMenuItem(
                            value: subject.id,
                            child: Text(subject.title),
                          ),
                        ),
                      ],
                      onChanged: (value) => setState(
                        () => _subjectFilter = value ?? 'all',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filledTonal(
                    tooltip: l10n.flashcardGenerate,
                    onPressed: state.isGenerating ||
                            widget.subjects.isEmpty ||
                            widget.materials.isEmpty
                        ? null
                        : () => _generateFromMaterial(context),
                    icon: state.isGenerating
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome_rounded),
                  ),
                  IconButton.filled(
                    tooltip: l10n.flashcardAdd,
                    onPressed: widget.subjects.isEmpty
                        ? null
                        : () => _editCard(context),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _ProgressSummary(
                known: knownCount,
                total: cards.length,
                label: l10n.flashcardProgress(knownCount, cards.length),
              ),
              const SizedBox(height: AppSpacing.md),
              if (state.failure != null)
                _InlineFailure(message: l10n.studySaveError),
              if (state.isLoading && cards.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (cards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Text(
                    l10n.flashcardEmpty,
                    textAlign: TextAlign.center,
                  ),
                )
              else ...[
                if (cards.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => FlashcardStudyPage(cards: cards),
                      ),
                    ),
                    icon: const Icon(Icons.style_rounded),
                    label: Text(l10n.flashcardStartReview),
                  ),
                const SizedBox(height: AppSpacing.sm),
                for (final card in cards)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  card.subjectName,
                                  style: Theme.of(context).textTheme.labelMedium,
                                ),
                              ),
                              IconButton(
                                tooltip: l10n.editAction,
                                onPressed: () => _editCard(context, card: card),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: l10n.deleteAction,
                                onPressed: () => _deleteCard(context, card.id),
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ],
                          ),
                          Text(card.question, style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text(card.answer),
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton.icon(
                              onPressed: () => _toggleKnown(context, card),
                              icon: Icon(
                                card.reviewStatus == FlashcardReviewStatus.known
                                    ? Icons.check_circle_rounded
                                    : Icons.refresh_rounded,
                              ),
                              label: Text(
                                card.reviewStatus == FlashcardReviewStatus.known
                                    ? l10n.flashcardKnown
                                    : l10n.flashcardNeedsReview,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _editCard(
    BuildContext context, {
    StudyFlashcard? card,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final questionController = TextEditingController(text: card?.question);
    final answerController = TextEditingController(text: card?.answer);
    var subjectId = card?.subjectId ?? widget.subjects.first.id;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(card == null ? l10n.flashcardAdd : l10n.editAction),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: subjectId,
                  decoration: InputDecoration(labelText: l10n.studySubject),
                  items: widget.subjects
                      .map(
                        (subject) => DropdownMenuItem(
                          value: subject.id,
                          child: Text(subject.title),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => subjectId = value);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: questionController,
                  decoration: InputDecoration(labelText: l10n.flashcardQuestion),
                  maxLines: 2,
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: answerController,
                  decoration: InputDecoration(labelText: l10n.flashcardAnswer),
                  minLines: 2,
                  maxLines: 5,
                  onChanged: (_) => setDialogState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancelAction),
            ),
            FilledButton(
              onPressed:
                  questionController.text.trim().isEmpty ||
                      answerController.text.trim().isEmpty
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: Text(l10n.saveAction),
            ),
          ],
        ),
      ),
    );
    if (saved == true && context.mounted) {
      final question = questionController.text.trim();
      final answer = answerController.text.trim();
      if (question.isNotEmpty && answer.isNotEmpty) {
        final subject = widget.subjects.firstWhere((item) => item.id == subjectId);
        final previous = card;
        try {
          await context.read<FlashcardsCubit>().save(
            StudyFlashcard(
              id: previous?.id ?? context.read<FlashcardsCubit>().newId(),
              userId: context.read<FlashcardsCubit>().userId,
              subjectId: subject.id,
              subjectName: subject.title,
              question: question,
              answer: answer,
              reviewStatus:
                  previous?.reviewStatus ?? FlashcardReviewStatus.review,
              updatedAt: DateTime.now(),
            ),
          );
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.studySaveError)),
            );
          }
        }
      }
    }
    questionController.dispose();
    answerController.dispose();
  }

  Future<void> _deleteCard(BuildContext context, String cardId) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<FlashcardsCubit>();
    final messenger = ScaffoldMessenger.of(context);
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
    if (confirmed != true) return;
    try {
      await cubit.delete(cardId);
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.studySaveError)),
        );
      }
    }
  }

  Future<void> _toggleKnown(
    BuildContext context,
    StudyFlashcard card,
  ) async {
    final nextStatus =
        card.reviewStatus == FlashcardReviewStatus.known
        ? FlashcardReviewStatus.review
        : FlashcardReviewStatus.known;
    try {
      await context.read<FlashcardsCubit>().save(
        card.copyWith(reviewStatus: nextStatus),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.studySaveError),
          ),
        );
      }
    }
  }

  Future<void> _generateFromMaterial(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final subjects = widget.subjects;
    if (subjects.isEmpty) return;
    final choice = await showDialog<({PlannerItem subject, PlannerItem material})>(
      context: context,
      builder: (dialogContext) => _MaterialChoiceDialog(
        subjects: subjects,
        materials: widget.materials,
        title: l10n.flashcardGenerate,
        l10n: l10n,
      ),
    );
    if (choice == null || !context.mounted) return;
    try {
      final cards = await context.read<FlashcardsCubit>().generate(
        subjectId: choice.subject.id,
        subjectName: choice.subject.title,
        materialId: choice.material.id,
        languageCode: widget.languageCode,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.flashcardGenerated(cards.length))),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.aiGenerationError)),
        );
      }
    }
  }
}

class FlashcardStudyPage extends StatefulWidget {
  const FlashcardStudyPage({required this.cards, super.key});

  final List<StudyFlashcard> cards;

  @override
  State<FlashcardStudyPage> createState() => _FlashcardStudyPageState();
}

class _FlashcardStudyPageState extends State<FlashcardStudyPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flipController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  int _index = 0;
  bool _showAnswer = false;

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (widget.cards.isEmpty) return const SizedBox.shrink();
    final card = widget.cards[_index];
    final colors = context.appColors;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.flashcardStartReview)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            LinearProgressIndicator(value: (_index + 1) / widget.cards.length),
            const SizedBox(height: AppSpacing.sm),
            Text('${_index + 1} / ${widget.cards.length}'),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _flip,
                  child: AnimatedBuilder(
                    animation: _flipController,
                    builder: (context, _) {
                      final progress = _flipController.value;
                      final angle = progress * math.pi;
                      final showAnswer = progress >= 0.5;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.001)
                          ..rotateY(angle),
                        child: Card(
                          color: colors.surface,
                          child: SizedBox(
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.xl),
                              child: Center(
                                child: Transform(
                                  alignment: Alignment.center,
                                  transform: Matrix4.identity()
                                    ..rotateY(showAnswer ? math.pi : 0),
                                  child: Text(
                                    showAnswer ? card.answer : card.question,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Text(l10n.flashcardTapToFlip),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _index == 0 ? null : () => _move(-1),
                    child: Text(l10n.flashcardPrevious),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => _mark(
                      card,
                      FlashcardReviewStatus.review,
                    ),
                    child: Text(l10n.flashcardNeedsReview),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _mark(card, FlashcardReviewStatus.known),
                    child: Text(l10n.flashcardKnown),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _index == widget.cards.length - 1
                        ? null
                        : () => _move(1),
                    child: Text(l10n.flashcardNext),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _flip() {
    setState(() {
      _showAnswer = !_showAnswer;
      _flipController.forward(from: 0);
    });
  }

  void _move(int delta) {
    setState(() {
      _index += delta;
      _showAnswer = false;
      _flipController.reset();
    });
  }

  Future<void> _mark(
    StudyFlashcard card,
    FlashcardReviewStatus status,
  ) async {
    try {
      await context.read<FlashcardsCubit>().save(
        card.copyWith(reviewStatus: status),
      );
      if (_index < widget.cards.length - 1) {
        _move(1);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.studySaveError),
          ),
        );
      }
    }
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({
    required this.known,
    required this.total,
    required this.label,
  });

  final int known;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              value: total == 0 ? 0 : known / total,
              color: colors.success,
            ),
          ],
        ),
      ),
    );
  }
}

class _MaterialChoiceDialog extends StatefulWidget {
  const _MaterialChoiceDialog({
    required this.subjects,
    required this.materials,
    required this.title,
    required this.l10n,
  });

  final List<PlannerItem> subjects;
  final List<PlannerItem> materials;
  final String title;
  final AppLocalizations l10n;

  @override
  State<_MaterialChoiceDialog> createState() => _MaterialChoiceDialogState();
}

class _MaterialChoiceDialogState extends State<_MaterialChoiceDialog> {
  late String _subjectId = widget.subjects.first.id;
  String? _materialId;

  List<PlannerItem> get _eligibleMaterials => widget.materials
      .where((material) => material.subjectId == null || material.subjectId == _subjectId)
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final eligible = _eligibleMaterials;
    final selectedSubject = widget.subjects.firstWhere(
      (subject) => subject.id == _subjectId,
    );
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _subjectId,
            decoration: InputDecoration(labelText: l10n.studySubject),
            items: widget.subjects
                .map(
                  (subject) => DropdownMenuItem(
                    value: subject.id,
                    child: Text(subject.title),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) => setState(() {
              _subjectId = value ?? _subjectId;
              _materialId = null;
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: eligible.any((material) => material.id == _materialId)
                ? _materialId
                : null,
            decoration: InputDecoration(labelText: l10n.assistantSelectMaterial),
            items: eligible
                .map(
                  (material) => DropdownMenuItem(
                    value: material.id,
                    child: Text(material.title),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) => setState(() => _materialId = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: _materialId == null
              ? null
              : () => Navigator.pop(
                    context,
                    (
                      subject: selectedSubject,
                      material: eligible.firstWhere(
                        (material) => material.id == _materialId,
                      ),
                    ),
                  ),
          child: Text(l10n.flashcardGenerate),
        ),
      ],
    );
  }
}

class _InlineFailure extends StatelessWidget {
  const _InlineFailure({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Text(
      message,
      style: TextStyle(color: context.appColors.error),
    ),
  );
}

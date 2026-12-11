import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/quizzes/domain/entities/study_quiz.dart';
import 'package:smart_student_planner/features/quizzes/presentation/cubit/quizzes_cubit.dart';
import 'package:smart_student_planner/features/quizzes/presentation/cubit/quizzes_state.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class QuizzesPage extends StatefulWidget {
  const QuizzesPage({
    required this.subjects,
    required this.materials,
    required this.languageCode,
    super.key,
  });

  final List<PlannerItem> subjects;
  final List<PlannerItem> materials;
  final String languageCode;

  @override
  State<QuizzesPage> createState() => _QuizzesPageState();
}

class _QuizzesPageState extends State<QuizzesPage> {
  String _subjectFilter = 'all';

  @override
  void initState() {
    super.initState();
    context.read<QuizzesCubit>().watch();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<QuizzesCubit, QuizzesState>(
      builder: (context, state) {
        final quizzes = state.quizzes
            .where(
              (quiz) =>
                  _subjectFilter == 'all' || quiz.subjectId == _subjectFilter,
            )
            .toList(growable: false);
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _subjectFilter,
                      decoration: InputDecoration(labelText: l10n.studySubject),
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
                    tooltip: l10n.quizGenerate,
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
                    tooltip: l10n.quizAdd,
                    onPressed: widget.subjects.isEmpty
                        ? null
                        : () => _editQuiz(context),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              if (state.failure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: Text(
                    l10n.studySaveError,
                    style: TextStyle(color: context.appColors.error),
                  ),
                ),
              if (state.attempts.isNotEmpty)
                Builder(
                  builder: (context) {
                    final selectedAttempts = state.attempts
                        .where(
                          (attempt) =>
                              _subjectFilter == 'all' ||
                              attempt.subjectId == _subjectFilter,
                        )
                        .toList(growable: false);
                    if (selectedAttempts.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final total = selectedAttempts.fold<int>(
                      0,
                      (sum, attempt) => sum + attempt.total,
                    );
                    final score = selectedAttempts.fold<int>(
                      0,
                      (sum, attempt) => sum + attempt.score,
                    );
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.quizSubjectPerformance(
                                score,
                                total,
                                selectedAttempts.length,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            LinearProgressIndicator(
                              value: total == 0 ? 0 : score / total,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: AppSpacing.md),
              if (state.isLoading && quizzes.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (quizzes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Text(l10n.quizEmpty, textAlign: TextAlign.center),
                )
              else
                for (final quiz in quizzes)
                  _QuizCard(
                    quiz: quiz,
                    attempts: state.attempts
                        .where((attempt) => attempt.quizId == quiz.id)
                        .toList(growable: false),
                    onStart: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            QuizSessionPage(quiz: quiz, languageCode: widget.languageCode),
                      ),
                    ),
                    onAddQuestion: () => _editQuiz(context, quiz: quiz),
                    onDelete: () => _deleteQuiz(context, quiz.id),
                  ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editQuiz(BuildContext context, {StudyQuiz? quiz}) async {
    final l10n = AppLocalizations.of(context)!;
    final subject = quiz == null
        ? widget.subjects.first
        : widget.subjects.firstWhere(
            (item) => item.id == quiz.subjectId,
            orElse: () => PlannerItem(
              id: quiz.subjectId,
              userId: quiz.userId,
              kind: PlannerKind.subject,
              title: quiz.subjectName,
            ),
          );
    final result = await showDialog<({String title, List<StudyQuizQuestion> questions})>(
      context: context,
      builder: (_) => _QuizEditorDialog(quiz: quiz, l10n: l10n),
    );
    if (result == null || !context.mounted) return;
    try {
      await context.read<QuizzesCubit>().saveQuiz(
        StudyQuiz(
          id: quiz?.id ?? context.read<QuizzesCubit>().newId(),
          userId: context.read<QuizzesCubit>().userId,
          subjectId: subject.id,
          subjectName: subject.title,
          title: result.title,
          questions: result.questions,
          updatedAt: DateTime.now(),
          sourceMaterialId: quiz?.sourceMaterialId,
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

  Future<void> _deleteQuiz(BuildContext context, String quizId) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<QuizzesCubit>();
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
      await cubit.deleteQuiz(quizId);
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.studySaveError)),
        );
      }
    }
  }

  Future<void> _generateFromMaterial(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final choice = await showDialog<({PlannerItem subject, PlannerItem material})>(
      context: context,
      builder: (_) => _QuizMaterialChoiceDialog(
        subjects: widget.subjects,
        materials: widget.materials,
        l10n: l10n,
      ),
    );
    if (choice == null || !context.mounted) return;
    try {
      await context.read<QuizzesCubit>().generate(
        subjectId: choice.subject.id,
        subjectName: choice.subject.title,
        materialId: choice.material.id,
        languageCode: widget.languageCode,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.aiGenerationError)),
        );
      }
    }
  }
}

class QuizSessionPage extends StatefulWidget {
  const QuizSessionPage({
    required this.quiz,
    required this.languageCode,
    super.key,
  });

  final StudyQuiz quiz;
  final String languageCode;

  @override
  State<QuizSessionPage> createState() => _QuizSessionPageState();
}

class _QuizSessionPageState extends State<QuizSessionPage> {
  late final List<int> _answers = List<int>.filled(
    widget.quiz.questions.length,
    -1,
  );
  int _questionIndex = 0;
  int? _selectedOption;
  bool _submitted = false;
  bool _finished = false;
  bool _savingResult = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final quiz = widget.quiz;
    if (quiz.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(quiz.title)),
        body: Center(child: Text(l10n.quizEmpty)),
      );
    }
    if (_finished) return _resultView(context, l10n);
    final question = quiz.questions[_questionIndex];
    return Scaffold(
      appBar: AppBar(title: Text(quiz.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          LinearProgressIndicator(
            value: (_questionIndex + 1) / quiz.questions.length,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.quizQuestionProgress(_questionIndex + 1, quiz.questions.length),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(question.question, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          IgnorePointer(
            ignoring: _submitted,
            child: RadioGroup<int>(
              groupValue: _selectedOption,
              onChanged: (value) {
                if (!_submitted && value != null) {
                  setState(() => _selectedOption = value);
                }
              },
              child: Column(
                children: [
                  for (var index = 0; index < question.options.length; index++)
                    Card(
                      color: _submitted && index == question.correctOptionIndex
                          ? context.appColors.primarySoft
                          : null,
                      child: RadioListTile<int>(
                        value: index,
                        title: Text(question.options[index]),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_submitted) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              _selectedOption == question.correctOptionIndex
                  ? l10n.quizCorrect
                  : l10n.quizIncorrect,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: _selectedOption == question.correctOptionIndex
                    ? context.appColors.success
                    : context.appColors.error,
              ),
            ),
            if (question.explanation.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(question.explanation),
              ),
          ],
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _selectedOption == null || _savingResult
                ? null
                : _submitted
                ? _nextQuestion
                : _submitAnswer,
            child: Text(
              _submitted
                  ? _questionIndex == quiz.questions.length - 1
                        ? l10n.quizFinish
                        : l10n.quizNext
                  : l10n.quizCheckAnswer,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultView(BuildContext context, AppLocalizations l10n) {
    final score = widget.quiz.questions
        .asMap()
        .entries
        .where(
          (entry) =>
              _answers[entry.key] == entry.value.correctOptionIndex,
        )
        .length;
    return Scaffold(
      appBar: AppBar(title: Text(widget.quiz.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 52,
            color: context.appColors.gold,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.quizScore(score, widget.quiz.questions.length),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var index = 0; index < widget.quiz.questions.length; index++)
            _AnswerReview(
              index: index,
              question: widget.quiz.questions[index],
              selectedOption: _answers[index],
            ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.backToStudyTools),
          ),
        ],
      ),
    );
  }

  void _submitAnswer() {
    setState(() {
      _answers[_questionIndex] = _selectedOption!;
      _submitted = true;
    });
  }

  Future<void> _nextQuestion() async {
    if (_questionIndex < widget.quiz.questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedOption = null;
        _submitted = false;
      });
      return;
    }
    setState(() => _savingResult = true);
    final attempt = context.read<QuizzesCubit>().createAttempt(
      widget.quiz,
      _answers,
    );
    try {
      await context.read<QuizzesCubit>().saveAttempt(attempt);
      if (mounted) setState(() => _finished = true);
    } catch (_) {
      if (mounted) {
        setState(() => _savingResult = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.studySaveError)),
        );
      }
    }
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.quiz,
    required this.attempts,
    required this.onStart,
    required this.onAddQuestion,
    required this.onDelete,
  });

  final StudyQuiz quiz;
  final List<QuizAttempt> attempts;
  final VoidCallback onStart;
  final VoidCallback onAddQuestion;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final latestAttempt = attempts.isEmpty ? null : attempts.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    quiz.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: l10n.quizAddQuestion,
                  onPressed: onAddQuestion,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
                IconButton(
                  tooltip: l10n.deleteAction,
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
            Text(quiz.subjectName),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.quizQuestionCount(quiz.questions.length)),
            if (latestAttempt != null)
              Text(
                l10n.quizLastScore(
                  latestAttempt.score,
                  latestAttempt.total,
                  attempts.length,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onStart,
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.quizStart),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizEditorDialog extends StatefulWidget {
  const _QuizEditorDialog({required this.quiz, required this.l10n});

  final StudyQuiz? quiz;
  final AppLocalizations l10n;

  @override
  State<_QuizEditorDialog> createState() => _QuizEditorDialogState();
}

class _QuizEditorDialogState extends State<_QuizEditorDialog> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.quiz?.title,
  );
  late final List<_QuestionDraft> _questions = widget.quiz?.questions
          .map(_QuestionDraft.fromQuestion)
          .toList() ??
      [_QuestionDraft()];

  @override
  void dispose() {
    _titleController.dispose();
    for (final question in _questions) {
      question.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(widget.quiz == null ? l10n.quizAdd : l10n.editAction),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: InputDecoration(labelText: l10n.quizTitle),
                onChanged: (_) => setState(() {}),
              ),
              for (var questionIndex = 0;
                  questionIndex < _questions.length;
                  questionIndex++)
                _QuestionEditor(
                  key: ValueKey(questionIndex),
                  draft: _questions[questionIndex],
                  questionNumber: questionIndex + 1,
                  l10n: l10n,
                  onChanged: () => setState(() {}),
                ),
              TextButton.icon(
                onPressed: () => setState(() => _questions.add(_QuestionDraft())),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.quizAddQuestion),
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
        FilledButton(
          onPressed: _canSave
              ? () => Navigator.pop(
                    context,
                    (
                      title: _titleController.text.trim(),
                      questions: _questions
                          .map((draft) => draft.toQuestion())
                          .toList(growable: false),
                    ),
                  )
              : null,
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }

  bool get _canSave =>
      _titleController.text.trim().isNotEmpty &&
      _questions.isNotEmpty &&
      _questions.every((question) => question.isValid);
}

class _QuestionDraft {
  _QuestionDraft({
    String question = '',
    List<String> options = const ['', '', '', ''],
    this.correctOptionIndex = 0,
    String explanation = '',
  }) : questionController = TextEditingController(text: question),
       optionControllers = options
           .map((option) => TextEditingController(text: option))
           .toList(growable: false),
       explanationController = TextEditingController(text: explanation);

  final TextEditingController questionController;
  final List<TextEditingController> optionControllers;
  final TextEditingController explanationController;
  int correctOptionIndex;

  bool get isValid =>
      questionController.text.trim().isNotEmpty &&
      optionControllers.every((option) => option.text.trim().isNotEmpty);

  StudyQuizQuestion toQuestion() => StudyQuizQuestion(
    question: questionController.text.trim(),
    options: optionControllers
        .map((option) => option.text.trim())
        .toList(growable: false),
    correctOptionIndex: correctOptionIndex,
    explanation: explanationController.text.trim(),
  );

  static _QuestionDraft fromQuestion(StudyQuizQuestion question) =>
      _QuestionDraft(
        question: question.question,
        options: question.options,
        correctOptionIndex: question.correctOptionIndex,
        explanation: question.explanation,
      );

  void dispose() {
    questionController.dispose();
    for (final option in optionControllers) {
      option.dispose();
    }
    explanationController.dispose();
  }
}

class _QuestionEditor extends StatelessWidget {
  const _QuestionEditor({
    super.key,
    required this.draft,
    required this.questionNumber,
    required this.l10n,
    required this.onChanged,
  });

  final _QuestionDraft draft;
  final int questionNumber;
  final AppLocalizations l10n;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.quizQuestionNumber(questionNumber),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        TextField(
          controller: draft.questionController,
          decoration: InputDecoration(labelText: l10n.quizQuestion),
          onChanged: (_) => onChanged(),
        ),
        for (var index = 0; index < 4; index++)
          TextField(
            controller: draft.optionControllers[index],
            decoration: InputDecoration(
              labelText: l10n.quizOptionNumber(index + 1),
            ),
            onChanged: (_) => onChanged(),
          ),
        DropdownButtonFormField<int>(
          initialValue: draft.correctOptionIndex,
          decoration: InputDecoration(labelText: l10n.quizCorrectOption),
          items: List.generate(
            4,
            (index) => DropdownMenuItem(
              value: index,
              child: Text(l10n.quizOptionNumber(index + 1)),
            ),
          ),
          onChanged: (value) {
            if (value != null) {
              draft.correctOptionIndex = value;
              onChanged();
            }
          },
        ),
        TextField(
          controller: draft.explanationController,
          decoration: InputDecoration(labelText: l10n.quizExplanation),
          onChanged: (_) => onChanged(),
        ),
      ],
    ),
  );
}

class _QuizMaterialChoiceDialog extends StatefulWidget {
  const _QuizMaterialChoiceDialog({
    required this.subjects,
    required this.materials,
    required this.l10n,
  });

  final List<PlannerItem> subjects;
  final List<PlannerItem> materials;
  final AppLocalizations l10n;

  @override
  State<_QuizMaterialChoiceDialog> createState() =>
      _QuizMaterialChoiceDialogState();
}

class _QuizMaterialChoiceDialogState extends State<_QuizMaterialChoiceDialog> {
  late String _subjectId = widget.subjects.first.id;
  String? _materialId;

  List<PlannerItem> get _eligibleMaterials => widget.materials
      .where(
        (material) =>
            material.subjectId == null || material.subjectId == _subjectId,
      )
      .toList(growable: false);

  @override
  Widget build(BuildContext context) {
    final eligible = _eligibleMaterials;
    final selectedSubject = widget.subjects.firstWhere(
      (subject) => subject.id == _subjectId,
    );
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.quizGenerate),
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
            decoration: InputDecoration(
              labelText: l10n.assistantSelectMaterial,
            ),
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
          child: Text(l10n.quizGenerate),
        ),
      ],
    );
  }
}

class _AnswerReview extends StatelessWidget {
  const _AnswerReview({
    required this.index,
    required this.question,
    required this.selectedOption,
  });

  final int index;
  final StudyQuizQuestion question;
  final int selectedOption;

  @override
  Widget build(BuildContext context) {
    final correct = selectedOption == question.correctOptionIndex;
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: ListTile(
        leading: Icon(
          correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
          color: correct ? context.appColors.success : context.appColors.error,
        ),
        title: Text('${index + 1}. ${question.question}'),
        subtitle: Text(
          '${l10n.quizYourAnswer}: '
          '${selectedOption >= 0 ? question.options[selectedOption] : l10n.quizNoAnswer}\n'
          '${l10n.quizCorrectAnswer}: '
          '${question.options[question.correctOptionIndex]}'
          '${question.explanation.isEmpty ? '' : '\n${question.explanation}'}',
        ),
      ),
    );
  }
}

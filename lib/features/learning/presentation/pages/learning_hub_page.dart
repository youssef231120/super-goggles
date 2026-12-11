import 'package:flutter/material.dart';
import 'package:smart_student_planner/features/flashcards/presentation/pages/flashcards_page.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/quizzes/presentation/pages/quizzes_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class LearningHubPage extends StatelessWidget {
  const LearningHubPage({
    required this.subjects,
    required this.materials,
    required this.languageCode,
    super.key,
  });

  final List<PlannerItem> subjects;
  final List<PlannerItem> materials;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.quickLearning),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.style_outlined),
                text: l10n.flashcardsTitle,
              ),
              Tab(
                icon: const Icon(Icons.quiz_outlined),
                text: l10n.quizzesTitle,
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            FlashcardsPage(
              subjects: subjects,
              materials: materials,
              languageCode: languageCode,
            ),
            QuizzesPage(
              subjects: subjects,
              materials: materials,
              languageCode: languageCode,
            ),
          ],
        ),
      ),
    );
  }
}

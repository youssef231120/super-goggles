import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/home/presentation/pages/home_page.dart';
import 'package:smart_student_planner/features/navigation/presentation/widgets/app_bottom_navigation.dart';
import 'package:smart_student_planner/features/placeholders/presentation/pages/feature_placeholder_page.dart';
import 'package:smart_student_planner/features/profile/presentation/pages/profile_page.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/tasks_page.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/planner_calendar_page.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.userProfile,
    required this.plannerRepository,
    required this.onEditProfile,
    required this.onSaveProfile,
    required this.onLogout,
    super.key,
  });

  final StudentProfile userProfile;
  final PlannerRepository plannerRepository;
  final VoidCallback onEditProfile;
  final Future<void> Function(StudentProfile profile) onSaveProfile;
  final VoidCallback onLogout;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _selectDestination(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlannerCubit(
        userId: widget.userProfile.userId,
        repository: widget.plannerRepository,
      )..watch(),
      child: Builder(
        builder: (context) => Scaffold(
          body: SafeArea(
            bottom: false,
            child: SizedBox.expand(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 280),
                reverseDuration: const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  fit: StackFit.expand,
                  children: [
                    for (final child in previousChildren)
                      Positioned.fill(child: child),
                    if (currentChild != null)
                      Positioned.fill(child: currentChild),
                  ],
                ),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: animation.drive(
                      Tween<Offset>(
                        begin: const Offset(0, 0.015),
                        end: Offset.zero,
                      ),
                    ),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_selectedIndex),
                  child: _pageForIndex(context, _selectedIndex),
                ),
              ),
            ),
          ),
          bottomNavigationBar: AppBottomNavigation(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectDestination,
          ),
        ),
      ),
    );
  }

  Widget _pageForIndex(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context)!;

    return switch (index) {
      0 => HomePage(
        onNavigate: _selectDestination,
        profile: widget.userProfile,
      ),
      1 => const TasksPage(),
      2 => const PlannerCalendarPage(),
      3 => FeaturePlaceholderPage(
        title: l10n.navFocus,
        messageTitle: l10n.focusEmptyTitle,
        description: l10n.focusEmptyBody,
        icon: Icons.center_focus_strong_rounded,
        backToHomeLabel: l10n.backToHome,
        onGoHome: () => _selectDestination(0),
      ),
      _ => ProfilePage(
        profile: widget.userProfile,
        onEdit: widget.onEditProfile,
        onSave: widget.onSaveProfile,
        onLogout: widget.onLogout,
      ),
    };
  }
}

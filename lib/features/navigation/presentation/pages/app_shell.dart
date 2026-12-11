import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:smart_student_planner/features/assistant/presentation/cubit/assistant_cubit.dart';
import 'package:smart_student_planner/features/assistant/presentation/pages/assistant_page.dart';
import 'package:smart_student_planner/features/flashcards/domain/repositories/flashcards_repository.dart';
import 'package:smart_student_planner/features/flashcards/presentation/cubit/flashcards_cubit.dart';
import 'package:smart_student_planner/features/focus/presentation/cubit/focus_cubit.dart';
import 'package:smart_student_planner/features/focus/presentation/pages/focus_page.dart';
import 'package:smart_student_planner/features/home/presentation/pages/home_page.dart';
import 'package:smart_student_planner/features/learning/presentation/pages/learning_hub_page.dart';
import 'package:smart_student_planner/features/navigation/presentation/widgets/app_bottom_navigation.dart';
import 'package:smart_student_planner/features/notes/domain/repositories/notes_repository.dart';
import 'package:smart_student_planner/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smart_student_planner/features/notifications/presentation/pages/notifications_page.dart';
import 'package:smart_student_planner/features/notifications/presentation/widgets/reminder_copy.dart';
import 'package:smart_student_planner/features/profile/presentation/pages/profile_page.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/domain/repositories/planner_repository.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/tasks_page.dart';
import 'package:smart_student_planner/features/planner/presentation/pages/planner_calendar_page.dart';
import 'package:smart_student_planner/features/quizzes/domain/repositories/quizzes_repository.dart';
import 'package:smart_student_planner/features/quizzes/presentation/cubit/quizzes_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.userProfile,
    required this.plannerRepository,
    required this.notesRepository,
    this.assistantRepository,
    this.flashcardsRepository,
    this.quizzesRepository,
    required this.notificationRepository,
    required this.notificationScheduler,
    required this.onEditProfile,
    required this.onSaveProfile,
    required this.onLogout,
    super.key,
  });

  final StudentProfile userProfile;
  final PlannerRepository plannerRepository;
  final NotesRepository notesRepository;
  final AssistantRepository? assistantRepository;
  final FlashcardsRepository? flashcardsRepository;
  final QuizzesRepository? quizzesRepository;
  final NotificationRepository notificationRepository;
  final LocalNotificationScheduler notificationScheduler;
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
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => PlannerCubit(
            userId: widget.userProfile.userId,
            repository: widget.plannerRepository,
          )..watch(),
        ),
        BlocProvider(
          create: (_) => NotificationCubit(
            userId: widget.userProfile.userId,
            repository: widget.notificationRepository,
            scheduler: widget.notificationScheduler,
          ),
        ),
        BlocProvider(create: (_) => FocusCubit()),
        BlocProvider(
          create: (_) => NotesCubit(
            userId: widget.userProfile.userId,
            repository: widget.notesRepository,
          )..watch(),
        ),
      ],
      child: _AppShellCoordinator(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
        userProfile: widget.userProfile,
        assistantRepository: widget.assistantRepository,
        flashcardsRepository: widget.flashcardsRepository,
        quizzesRepository: widget.quizzesRepository,
        onEditProfile: widget.onEditProfile,
        onSaveProfile: widget.onSaveProfile,
        onLogout: widget.onLogout,
      ),
    );
  }
}

class _AppShellCoordinator extends StatefulWidget {
  const _AppShellCoordinator({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.userProfile,
    this.assistantRepository,
    this.flashcardsRepository,
    this.quizzesRepository,
    required this.onEditProfile,
    required this.onSaveProfile,
    required this.onLogout,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final StudentProfile userProfile;
  final AssistantRepository? assistantRepository;
  final FlashcardsRepository? flashcardsRepository;
  final QuizzesRepository? quizzesRepository;
  final VoidCallback onEditProfile;
  final Future<void> Function(StudentProfile profile) onSaveProfile;
  final VoidCallback onLogout;

  @override
  State<_AppShellCoordinator> createState() => _AppShellCoordinatorState();
}

class _AppShellCoordinatorState extends State<_AppShellCoordinator> {
  bool _initialized = false;
  Locale? _lastLocale;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<NotificationCubit>();
      cubit.watch(onNotificationTap: _handleNotificationTap);
      cubit.requestPermissions();
      _syncFromContext();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (!_initialized) {
      _initialized = true;
      _lastLocale = locale;
      return;
    }
    if (_lastLocale != locale) {
      _lastLocale = locale;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncFromContext();
      });
    }
  }

  void _syncFromContext() {
    final l10n = AppLocalizations.of(context)!;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final items = context.read<PlannerCubit>().state.items;
    context.read<NotificationCubit>().syncWithPlannerItems(
      items,
      textBuilder: (type, item) => ReminderCopy.forItem(
        l10n: l10n,
        localeTag: localeTag,
        type: type,
        item: item,
      ),
    );
  }

  void _handleNotificationTap(String? payload) {
    if (!mounted) return;
    final notificationCubit = context.read<NotificationCubit>();
    final plannerCubit = context.read<PlannerCubit>();
    if (payload != null && payload.isNotEmpty) {
      notificationCubit.markAsRead(payload);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: notificationCubit),
            BlocProvider.value(value: plannerCubit),
          ],
          child: const NotificationsPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final localeTag = Localizations.localeOf(context).toLanguageTag();

    return BlocListener<PlannerCubit, PlannerState>(
      listener: (context, state) {
        context.read<NotificationCubit>().syncWithPlannerItems(
          state.items,
          textBuilder: (type, item) => ReminderCopy.forItem(
            l10n: l10n,
            localeTag: localeTag,
            type: type,
            item: item,
          ),
        );
      },
      child: Scaffold(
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
                  if (currentChild != null) Positioned.fill(child: currentChild),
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
                key: ValueKey(widget.selectedIndex),
                child: _pageForIndex(context, widget.selectedIndex),
              ),
            ),
          ),
        ),
        bottomNavigationBar: AppBottomNavigation(
          selectedIndex: widget.selectedIndex,
          onDestinationSelected: widget.onDestinationSelected,
        ),
      ),
    );
  }

  Widget _pageForIndex(BuildContext context, int index) {
    return switch (index) {
      0 => HomePage(
        onNavigate: widget.onDestinationSelected,
        profile: widget.userProfile,
        onOpenAssistant: widget.assistantRepository == null
            ? null
            : () => _openAssistant(context),
        onOpenLearningHub:
            widget.flashcardsRepository == null ||
                widget.quizzesRepository == null
            ? null
            : () => _openLearningHub(context),
      ),
      1 => const TasksPage(),
      2 => const PlannerCalendarPage(),
      3 => const FocusPage(),
      _ => ProfilePage(
        profile: widget.userProfile,
        onEdit: widget.onEditProfile,
        onSave: widget.onSaveProfile,
        onLogout: () {
          context.read<NotificationCubit>().clearScheduledOnLogout();
          widget.onLogout();
        },
      ),
    };
  }

  void _openAssistant(BuildContext context) {
    final repository = widget.assistantRepository;
    if (repository == null) return;
    final items = context.read<PlannerCubit>().state.items;
    final subjects = items
        .where((item) => item.kind == PlannerKind.subject)
        .toList(growable: false);
    final materials = items
        .where((item) => item.kind == PlannerKind.studyMaterial)
        .toList(growable: false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (_) => AssistantCubit(
            userId: widget.userProfile.userId,
            repository: repository,
          ),
          child: AssistantPage(
            subjects: subjects,
            materials: materials,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        ),
      ),
    );
  }

  void _openLearningHub(BuildContext context) {
    final flashcards = widget.flashcardsRepository;
    final quizzes = widget.quizzesRepository;
    if (flashcards == null || quizzes == null) return;
    final items = context.read<PlannerCubit>().state.items;
    final subjects = items
        .where((item) => item.kind == PlannerKind.subject)
        .toList(growable: false);
    final materials = items
        .where((item) => item.kind == PlannerKind.studyMaterial)
        .toList(growable: false);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => FlashcardsCubit(
                userId: widget.userProfile.userId,
                repository: flashcards,
              ),
            ),
            BlocProvider(
              create: (_) => QuizzesCubit(
                userId: widget.userProfile.userId,
                repository: quizzes,
              ),
            ),
          ],
          child: LearningHubPage(
            subjects: subjects,
            materials: materials,
            languageCode: Localizations.localeOf(context).languageCode,
          ),
        ),
      ),
    );
  }
}

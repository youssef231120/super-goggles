import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/authentication/domain/entities/student_profile.dart';
import 'package:smart_student_planner/features/home/presentation/pages/home_page.dart';
import 'package:smart_student_planner/features/navigation/presentation/widgets/app_bottom_navigation.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/local_notification_scheduler.dart';
import 'package:smart_student_planner/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smart_student_planner/features/notifications/presentation/pages/notifications_page.dart';
import 'package:smart_student_planner/features/notifications/presentation/widgets/reminder_copy.dart';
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
    required this.notificationRepository,
    required this.notificationScheduler,
    required this.onEditProfile,
    required this.onSaveProfile,
    required this.onLogout,
    super.key,
  });

  final StudentProfile userProfile;
  final PlannerRepository plannerRepository;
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
      ],
      child: _AppShellCoordinator(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
        userProfile: widget.userProfile,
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
    required this.onEditProfile,
    required this.onSaveProfile,
    required this.onLogout,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final StudentProfile userProfile;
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
    final l10n = AppLocalizations.of(context)!;

    return switch (index) {
      0 => HomePage(
        onNavigate: widget.onDestinationSelected,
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
        onGoHome: () => widget.onDestinationSelected(0),
      ),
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
}

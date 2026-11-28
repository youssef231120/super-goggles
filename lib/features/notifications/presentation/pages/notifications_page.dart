import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_student_planner/core/theme/app_design_system.dart';
import 'package:smart_student_planner/core/widgets/empty_state.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/app_notification.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_permission_status.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_settings.dart';
import 'package:smart_student_planner/features/notifications/domain/entities/notification_type.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_cubit.dart';
import 'package:smart_student_planner/features/notifications/presentation/cubit/notification_state.dart';
import 'package:smart_student_planner/features/notifications/presentation/widgets/reminder_copy.dart';
import 'package:smart_student_planner/features/planner/domain/entities/planner_item.dart';
import 'package:smart_student_planner/features/planner/presentation/cubit/planner_cubit.dart';
import 'package:smart_student_planner/l10n/app_localizations.dart';

enum NotificationsTab { history, settings }

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({
    this.initialTab = NotificationsTab.history,
    super.key,
  });

  final NotificationsTab initialTab;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage>
    with WidgetsBindingObserver {
  late NotificationsTab _activeTab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<NotificationCubit>().refreshPermissionStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: SafeArea(
        child: BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, state) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: SegmentedButton<NotificationsTab>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: NotificationsTab.history,
                            icon: const Icon(Icons.notifications_none_rounded),
                            label: Text(l10n.notificationsHistoryTab),
                          ),
                          ButtonSegment(
                            value: NotificationsTab.settings,
                            icon: const Icon(Icons.tune_rounded),
                            label: Text(l10n.notificationsSettingsTab),
                          ),
                        ],
                        selected: {_activeTab},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            setState(() => _activeTab = selection.first);
                          }
                        },
                      ),
                    ),
                    if (state.isSavingSettings)
                      const LinearProgressIndicator(),
                    Expanded(
                      child: _activeTab == NotificationsTab.history
                          ? _HistoryView(state: state, colors: colors)
                          : _SettingsView(state: state, colors: colors),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({required this.state, required this.colors});

  final NotificationState state;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (state.historyStatus == NotificationLoadStatus.loading &&
        state.history.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.historyStatus == NotificationLoadStatus.failure &&
        state.history.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: EmptyState(
          icon: Icons.cloud_off_rounded,
          title: l10n.notificationsLoadError,
          description: l10n.notificationsEmptyBody,
          actionLabel: l10n.retryAction,
          onAction: () => context.read<NotificationCubit>().watch(),
        ),
      );
    }

    if (state.history.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: EmptyState(
          icon: Icons.notifications_none_rounded,
          title: l10n.notificationsEmptyTitle,
          description: l10n.notificationsEmptyBody,
        ),
      );
    }

    final unreadCount = state.unreadCount;
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      itemCount: state.history.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                unreadCount == 0
                    ? l10n.notificationsHistoryTab
                    : l10n.notificationsUnreadBadge(unreadCount),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: colors.foreground,
                ),
              ),
              if (unreadCount > 0)
                TextButton.icon(
                  key: const ValueKey('notifications-mark-all-read'),
                  onPressed: () => _runAction(
                    context,
                    () => context.read<NotificationCubit>().markAllAsRead(),
                    l10n.notificationsSaveError,
                  ),
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: Text(l10n.notificationsMarkAllRead),
                ),
            ],
          );
        }

        final notification = state.history[index - 1];
        return _NotificationCard(
          notification: notification,
          locale: locale,
          colors: colors,
          onMarkRead: notification.isRead
              ? null
              : () => _runAction(
                  context,
                  () => context.read<NotificationCubit>().markAsRead(
                    notification.id,
                  ),
                  l10n.notificationsSaveError,
                ),
          onDelete: () => _runAction(
            context,
            () => context.read<NotificationCubit>().deleteNotification(
              notification.id,
            ),
            l10n.notificationsSaveError,
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.locale,
    required this.colors,
    required this.onMarkRead,
    required this.onDelete,
  });

  final AppNotification notification;
  final String locale;
  final AppColors colors;
  final VoidCallback? onMarkRead;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unread = !notification.isRead;
    final primary = Theme.of(context).colorScheme.primary;

    return Card(
      color: unread ? colors.primarySoft.withValues(alpha: 0.45) : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(
          color: unread ? primary.withValues(alpha: 0.35) : colors.outline,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onMarkRead,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: unread ? primary.withValues(alpha: 0.14) : colors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      ReminderCopy.typeIcon(notification.type),
                      size: 20,
                      color: unread ? primary : colors.foregroundMuted,
                    ),
                  ),
                  if (unread)
                    PositionedDirectional(
                      top: -2,
                      end: -2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: colors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.foreground,
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        notification.body,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.foregroundMuted,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      DateFormat.yMMMd(locale)
                          .add_jm()
                          .format(notification.scheduledFor),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.foregroundMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onMarkRead != null)
                    IconButton(
                      tooltip: l10n.notificationsMarkRead,
                      onPressed: onMarkRead,
                      icon: Icon(
                        Icons.mark_email_read_outlined,
                        size: 20,
                        color: primary,
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.deleteAction,
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: colors.foregroundMuted,
                    ),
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

class _SettingsView extends StatelessWidget {
  const _SettingsView({required this.state, required this.colors});

  final NotificationState state;
  final AppColors colors;

  static const _presetMinutes = [15, 30, 60, 120, 1440];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plannerItems = context.select<PlannerCubit, List<PlannerItem>>(
      (cubit) => cubit.state.items,
    );
    final scheduledCount = _countUpcomingScheduled(
      plannerItems,
      state.settings,
    );

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.settingsStatus == NotificationLoadStatus.failure) ...[
            _StatusCard(
              color: Theme.of(context).colorScheme.errorContainer,
              icon: Icons.error_outline_rounded,
              title: l10n.notificationsLoadError,
              actionLabel: l10n.retryAction,
              onAction: () => context.read<NotificationCubit>().watch(),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (state.permissionStatus.isSupported &&
              !state.permissionStatus.notificationsGranted) ...[
            _PermissionBanner(
              permissionStatus: state.permissionStatus,
              isExactAlarmWarning: false,
            ),
            const SizedBox(height: AppSpacing.md),
          ] else if (state.permissionStatus.isSupported &&
              !state.permissionStatus.exactAlarmsGranted) ...[
            _PermissionBanner(
              permissionStatus: state.permissionStatus,
              isExactAlarmWarning: true,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.alarm_on_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.notificationsScheduledSummary(scheduledCount),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.notificationsTypesTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: colors.foreground,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.notificationsTypesSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colors.foregroundMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final type in NotificationType.values) ...[
            _ReminderTypeCard(
              type: type,
              enabled: state.settings.isEnabledFor(type),
              minutes: state.settings.minutesFor(type),
              presets: _presetMinutes,
              busy: state.isSavingSettings,
              colors: colors,
              onToggle: (value) => _runAction(
                context,
                () => context.read<NotificationCubit>().toggleType(type, value),
                l10n.notificationsSaveError,
              ),
              onMinutesSelected: (minutes) => _runAction(
                context,
                () => context.read<NotificationCubit>().updateLeadMinutes(
                  type,
                  minutes,
                ),
                l10n.notificationsSaveError,
              ),
              onPickCustom: () => _pickCustomMinutes(
                context,
                type,
                state.settings.minutesFor(type),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            key: const ValueKey('notifications-send-test'),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await context.read<NotificationCubit>().sendSampleReminder(
                  title: l10n.notificationsTestTitle,
                  body: l10n.notificationsTestBody,
                );
                if (context.mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.notificationsTestSent)),
                  );
                }
              } on Object {
                if (context.mounted) {
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.notificationsSaveError)),
                  );
                }
              }
            },
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(l10n.notificationsSendTest),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCustomMinutes(
    BuildContext context,
    NotificationType type,
    int currentMinutes,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<NotificationCubit>();
    final chosen = await showDialog<int>(
      context: context,
      builder: (_) => _CustomMinutesDialog(initialMinutes: currentMinutes),
    );
    if (chosen == null || !context.mounted) return;
    await _runAction(
      context,
      () => cubit.updateLeadMinutes(type, chosen),
      l10n.notificationsSaveError,
    );
  }

  int _countUpcomingScheduled(
    List<PlannerItem> items,
    NotificationSettings settings,
  ) {
    final now = DateTime.now();
    var count = 0;
    for (final item in items) {
      final type = switch (item.kind) {
        PlannerKind.task when !item.isCompleted && item.dateTime != null =>
          NotificationType.taskDeadline,
        PlannerKind.assignment
            when !item.isCompleted && item.dateTime != null =>
          NotificationType.assignmentDeadline,
        PlannerKind.lecture when item.dateTime != null =>
          NotificationType.upcomingLecture,
        _ => null,
      };
      if (type == null || !settings.isEnabledFor(type)) continue;
      final scheduledFor = item.dateTime!.subtract(
        Duration(minutes: settings.minutesFor(type)),
      );
      if (scheduledFor.isAfter(now)) count++;
    }
    return count;
  }
}

class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({
    required this.permissionStatus,
    required this.isExactAlarmWarning,
  });

  final NotificationPermissionStatus permissionStatus;
  final bool isExactAlarmWarning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final cubit = context.read<NotificationCubit>();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications_off_outlined, color: colors.gold),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  isExactAlarmWarning
                      ? l10n.notificationsExactAlarmTitle
                      : l10n.notificationsPermissionTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.foreground,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            isExactAlarmWarning
                ? l10n.notificationsExactAlarmBody
                : l10n.notificationsPermissionBody,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.foregroundMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              FilledButton(
                onPressed: isExactAlarmWarning
                    ? cubit.requestExactAlarmsPermission
                    : cubit.requestPermissions,
                child: Text(
                  isExactAlarmWarning
                      ? l10n.notificationsExactAlarmAction
                      : l10n.notificationsPermissionAction,
                ),
              ),
              TextButton(
                onPressed: cubit.openSystemSettings,
                child: Text(l10n.notificationsOpenSettings),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReminderTypeCard extends StatelessWidget {
  const _ReminderTypeCard({
    required this.type,
    required this.enabled,
    required this.minutes,
    required this.presets,
    required this.busy,
    required this.colors,
    required this.onToggle,
    required this.onMinutesSelected,
    required this.onPickCustom,
  });

  final NotificationType type;
  final bool enabled;
  final int minutes;
  final List<int> presets;
  final bool busy;
  final AppColors colors;
  final ValueChanged<bool> onToggle;
  final ValueChanged<int> onMinutesSelected;
  final VoidCallback onPickCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = presets.contains(minutes) ? presets : [...presets, minutes];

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
        child: Column(
          children: [
            SwitchListTile(
              key: ValueKey('notification-toggle-${type.name}'),
              secondary: Icon(
                ReminderCopy.typeIcon(type),
                color: enabled
                    ? Theme.of(context).colorScheme.primary
                    : colors.foregroundMuted,
              ),
              title: Text(ReminderCopy.typeLabel(l10n, type)),
              value: enabled,
              onChanged: busy ? null : onToggle,
            ),
            if (enabled)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.notificationsTimingLabel,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.foregroundMuted,
                        ),
                      ),
                    ),
                    DropdownButton<int>(
                      key: ValueKey('notification-timing-${type.name}'),
                      value: minutes,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final preset in options)
                          DropdownMenuItem(
                            value: preset,
                            child: Text(
                              ReminderCopy.formatLeadTime(l10n, preset),
                            ),
                          ),
                        DropdownMenuItem(
                          value: -1,
                          child: Text(l10n.notificationsCustomTiming),
                        ),
                      ],
                      onChanged: busy
                          ? null
                          : (selected) {
                              if (selected == null) return;
                              if (selected == -1) {
                                onPickCustom();
                              } else {
                                onMinutesSelected(selected);
                              }
                            },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final Color color;
  final IconData icon;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(title)),
            TextButton(onPressed: onAction, child: Text(actionLabel)),
          ],
        ),
      ),
    );
  }
}

class _CustomMinutesDialog extends StatefulWidget {
  const _CustomMinutesDialog({required this.initialMinutes});

  final int initialMinutes;

  @override
  State<_CustomMinutesDialog> createState() => _CustomMinutesDialogState();
}

class _CustomMinutesDialogState extends State<_CustomMinutesDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: '${widget.initialMinutes}',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.notificationsCustomTiming),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.notificationsCustomMinutesLabel,
          ),
          validator: (value) {
            final parsed = int.tryParse(value?.trim() ?? '');
            if (parsed == null ||
                parsed < NotificationSettings.minCustomMinutes ||
                parsed > NotificationSettings.maxCustomMinutes) {
              return l10n.notificationsCustomMinutesInvalid;
            }
            return null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelAction),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            Navigator.pop(context, int.parse(_controller.text.trim()));
          },
          child: Text(l10n.saveAction),
        ),
      ],
    );
  }
}

Future<void> _runAction(
  BuildContext context,
  Future<void> Function() action,
  String errorMessage,
) async {
  try {
    await action();
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }
}

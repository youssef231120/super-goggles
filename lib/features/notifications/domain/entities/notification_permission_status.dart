import 'package:equatable/equatable.dart';

/// Platform permission state for local notifications and exact alarms.
class NotificationPermissionStatus extends Equatable {
  const NotificationPermissionStatus({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
    this.isSupported = true,
  });

  final bool notificationsGranted;
  final bool exactAlarmsGranted;
  final bool isSupported;

  @override
  List<Object?> get props => [
    notificationsGranted,
    exactAlarmsGranted,
    isSupported,
  ];
}

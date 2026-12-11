import 'package:equatable/equatable.dart';
import 'package:smart_student_planner/features/focus/domain/entities/focus_timer_config.dart';

class FocusState extends Equatable {
  const FocusState({
    this.status = FocusTimerStatus.initial,
    this.selectedMinutes = FocusPresets.defaultMinutes,
    this.totalSeconds = FocusPresets.defaultMinutes * 60,
    this.remainingSeconds = FocusPresets.defaultMinutes * 60,
    this.completedSessions = 0,
    this.activeTaskTitle,
  });

  final FocusTimerStatus status;
  final int selectedMinutes;
  final int totalSeconds;
  final int remainingSeconds;
  final int completedSessions;
  final String? activeTaskTitle;

  double get progress {
    if (totalSeconds <= 0) return 0;
    final elapsed = (totalSeconds - remainingSeconds).clamp(0, totalSeconds);
    return elapsed / totalSeconds;
  }

  bool get isInitial => status == FocusTimerStatus.initial;
  bool get isRunning => status == FocusTimerStatus.running;
  bool get isPaused => status == FocusTimerStatus.paused;
  bool get isCompleted => status == FocusTimerStatus.completed;

  FocusState copyWith({
    FocusTimerStatus? status,
    int? selectedMinutes,
    int? totalSeconds,
    int? remainingSeconds,
    int? completedSessions,
    String? activeTaskTitle,
    bool clearActiveTaskTitle = false,
  }) => FocusState(
    status: status ?? this.status,
    selectedMinutes: selectedMinutes ?? this.selectedMinutes,
    totalSeconds: totalSeconds ?? this.totalSeconds,
    remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    completedSessions: completedSessions ?? this.completedSessions,
    activeTaskTitle: clearActiveTaskTitle
        ? null
        : activeTaskTitle ?? this.activeTaskTitle,
  );

  @override
  List<Object?> get props => [
    status,
    selectedMinutes,
    totalSeconds,
    remainingSeconds,
    completedSessions,
    activeTaskTitle,
  ];
}

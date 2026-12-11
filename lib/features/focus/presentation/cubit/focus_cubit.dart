import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_student_planner/features/focus/domain/entities/focus_timer_config.dart';
import 'package:smart_student_planner/features/focus/presentation/cubit/focus_state.dart';

typedef PeriodicTimerFactory =
    Timer Function(Duration duration, void Function(Timer timer) callback);

/// Manages the study focus countdown timer independently of network state.
class FocusCubit extends Cubit<FocusState> {
  FocusCubit({PeriodicTimerFactory? timerFactory})
    : _timerFactory = timerFactory ?? Timer.periodic,
      super(const FocusState());

  final PeriodicTimerFactory _timerFactory;
  Timer? _timer;

  void selectDuration(int minutes) {
    final normalized = minutes.clamp(
      FocusPresets.minCustomMinutes,
      FocusPresets.maxCustomMinutes,
    );
    _cancelTimer();
    final totalSeconds = normalized * 60;
    emit(
      state.copyWith(
        status: FocusTimerStatus.initial,
        selectedMinutes: normalized,
        totalSeconds: totalSeconds,
        remainingSeconds: totalSeconds,
      ),
    );
  }

  void selectTask(String? taskTitle) {
    final trimmed = taskTitle?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      emit(state.copyWith(clearActiveTaskTitle: true));
      return;
    }
    emit(state.copyWith(activeTaskTitle: trimmed));
  }

  void start() {
    _cancelTimer();
    final totalSeconds = state.selectedMinutes * 60;
    emit(
      state.copyWith(
        status: FocusTimerStatus.running,
        totalSeconds: totalSeconds,
        remainingSeconds: totalSeconds,
      ),
    );
    _startTicker();
  }

  void pause() {
    if (state.status != FocusTimerStatus.running) return;
    _cancelTimer();
    emit(state.copyWith(status: FocusTimerStatus.paused));
  }

  void resume() {
    if (state.status != FocusTimerStatus.paused) return;
    if (state.remainingSeconds <= 0) {
      _completeSession();
      return;
    }
    _cancelTimer();
    emit(state.copyWith(status: FocusTimerStatus.running));
    _startTicker();
  }

  void reset() {
    _cancelTimer();
    final totalSeconds = state.selectedMinutes * 60;
    emit(
      state.copyWith(
        status: FocusTimerStatus.initial,
        totalSeconds: totalSeconds,
        remainingSeconds: totalSeconds,
      ),
    );
  }

  void _startTicker() {
    _timer = _timerFactory(const Duration(seconds: 1), _onTick);
  }

  void _onTick(Timer timer) {
    if (isClosed || state.status != FocusTimerStatus.running) {
      timer.cancel();
      if (identical(_timer, timer)) _timer = null;
      return;
    }
    final nextRemaining = state.remainingSeconds - 1;
    if (nextRemaining <= 0) {
      _completeSession();
      return;
    }
    emit(state.copyWith(remainingSeconds: nextRemaining));
  }

  void _completeSession() {
    _cancelTimer();
    emit(
      state.copyWith(
        status: FocusTimerStatus.completed,
        remainingSeconds: 0,
        completedSessions: state.completedSessions + 1,
      ),
    );
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> close() {
    _cancelTimer();
    return super.close();
  }
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_student_planner/features/focus/domain/entities/focus_timer_config.dart';
import 'package:smart_student_planner/features/focus/presentation/cubit/focus_cubit.dart';

void main() {
  group('FocusCubit', () {
    late _FakePeriodicTimerController timerController;
    late FocusCubit cubit;

    setUp(() {
      timerController = _FakePeriodicTimerController();
      cubit = FocusCubit(timerFactory: timerController.create);
    });

    tearDown(() async {
      await cubit.close();
    });

    test('starts in initial state with 25 minute default', () {
      expect(cubit.state.status, FocusTimerStatus.initial);
      expect(cubit.state.selectedMinutes, 25);
      expect(cubit.state.totalSeconds, 1500);
      expect(cubit.state.remainingSeconds, 1500);
      expect(cubit.state.completedSessions, 0);
      expect(cubit.state.progress, 0);
    });

    test('supports start, pause, resume, and reset transitions', () {
      cubit.selectDuration(15);
      expect(cubit.state.selectedMinutes, 15);
      expect(cubit.state.remainingSeconds, 900);

      cubit.start();
      expect(cubit.state.status, FocusTimerStatus.running);
      expect(timerController.activeCount, 1);

      timerController.tick(3);
      expect(cubit.state.remainingSeconds, 897);

      cubit.pause();
      expect(cubit.state.status, FocusTimerStatus.paused);
      expect(timerController.activeCount, 0);
      expect(cubit.state.remainingSeconds, 897);

      cubit.resume();
      expect(cubit.state.status, FocusTimerStatus.running);
      expect(timerController.activeCount, 1);

      timerController.tick(2);
      expect(cubit.state.remainingSeconds, 895);

      cubit.reset();
      expect(cubit.state.status, FocusTimerStatus.initial);
      expect(cubit.state.remainingSeconds, 900);
      expect(timerController.activeCount, 0);
    });

    test('completes session when countdown reaches zero', () {
      cubit.selectDuration(1);
      expect(cubit.state.totalSeconds, 60);

      cubit.start();
      timerController.tick(59);
      expect(cubit.state.status, FocusTimerStatus.running);
      expect(cubit.state.remainingSeconds, 1);

      timerController.tick(1);
      expect(cubit.state.status, FocusTimerStatus.completed);
      expect(cubit.state.remainingSeconds, 0);
      expect(cubit.state.completedSessions, 1);
      expect(cubit.state.progress, 1);
      expect(timerController.activeCount, 0);
    });

    test('cancels active timer safely when closed', () async {
      cubit.start();
      expect(timerController.activeCount, 1);

      await cubit.close();
      expect(timerController.activeCount, 0);
    });
  });
}

class _FakePeriodicTimerController {
  final List<_FakeTimer> _timers = [];

  int get activeCount => _timers.where((timer) => timer.isActive).length;

  Timer create(Duration duration, void Function(Timer timer) callback) {
    final timer = _FakeTimer(callback);
    _timers.add(timer);
    return timer;
  }

  void tick([int count = 1]) {
    for (var i = 0; i < count; i++) {
      final active = _timers.where((timer) => timer.isActive).toList();
      for (final timer in active) {
        timer.fire();
      }
    }
  }
}

class _FakeTimer implements Timer {
  _FakeTimer(this._callback);

  final void Function(Timer timer) _callback;
  bool _active = true;
  int _tickCount = 0;

  @override
  bool get isActive => _active;

  @override
  int get tick => _tickCount;

  void fire() {
    if (!_active) return;
    _tickCount++;
    _callback(this);
  }

  @override
  void cancel() {
    _active = false;
  }
}

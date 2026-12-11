enum FocusTimerStatus { initial, running, paused, completed }

abstract final class FocusPresets {
  static const int defaultMinutes = 25;
  static const int minCustomMinutes = 1;
  static const int maxCustomMinutes = 180;
  static const List<int> durationMinutes = [5, 15, 25, 45, 60];
}

import 'package:detox/features/core/rewards/models/level_info.dart';

/// Deterministic progression curve mapping total XP to levels and rank titles.
abstract class LevelCalculator {
  static const List<int> _thresholds = [
    0, // Lv 1
    100, // Lv 2
    250, // Lv 3
    500, // Lv 4
    850, // Lv 5
    1300, // Lv 6
    1850, // Lv 7
  ];

  static const int _postTableStep = 650;

  static const List<String> _rankTitles = [
    'Scroll Breaker',
    'Focus Seeker',
    'Deep Thinker',
    'Flow Builder',
    'Habit Forger',
    'Time Alchemist',
    'Flow Master',
  ];

  /// Computes [LevelInfo] from cumulative [totalPoints].
  static LevelInfo fromTotalPoints(int totalPoints) {
    final safePoints = totalPoints < 0 ? 0 : totalPoints;

    for (var i = 0; i < _thresholds.length - 1; i++) {
      final floor = _thresholds[i];
      final next = _thresholds[i + 1];
      if (safePoints < next) {
        return LevelInfo(
          level: i + 1,
          rankTitle: _rankTitles[i],
          totalPoints: safePoints,
          currentLevelFloor: floor,
          nextLevelThreshold: next,
        );
      }
    }

    final baseFloor = _thresholds.last;
    final extraLevels = (safePoints - baseFloor) ~/ _postTableStep;
    final level = _thresholds.length + extraLevels;
    final floor = baseFloor + (extraLevels * _postTableStep);
    final next = floor + _postTableStep;
    final title = level == _thresholds.length
        ? _rankTitles.last
        : 'Grand Scholar';

    return LevelInfo(
      level: level,
      rankTitle: title,
      totalPoints: safePoints,
      currentLevelFloor: floor,
      nextLevelThreshold: next,
    );
  }
}

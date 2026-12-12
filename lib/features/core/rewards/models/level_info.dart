import 'package:equatable/equatable.dart';

/// Calculated level, rank title, and XP progression toward the next level.
class LevelInfo extends Equatable {
  final int level;
  final String rankTitle;
  final int totalPoints;
  final int currentLevelFloor;
  final int nextLevelThreshold;

  const LevelInfo({
    required this.level,
    required this.rankTitle,
    required this.totalPoints,
    required this.currentLevelFloor,
    required this.nextLevelThreshold,
  });

  int get xpIntoLevel => (totalPoints - currentLevelFloor).clamp(0, xpRequiredForLevel);

  int get xpRequiredForLevel =>
      (nextLevelThreshold - currentLevelFloor).clamp(1, 1000000);

  int get xpRemaining => (nextLevelThreshold - totalPoints).clamp(0, xpRequiredForLevel);

  double get progress => (xpIntoLevel / xpRequiredForLevel).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
    level,
    rankTitle,
    totalPoints,
    currentLevelFloor,
    nextLevelThreshold,
  ];
}

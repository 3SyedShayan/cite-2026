import 'package:equatable/equatable.dart';

/// Evaluated daily quest progress for the current local calendar day.
class DailyQuest extends Equatable {
  final String id;
  final String title;
  final String subtitle;
  final int bonusXp;
  final int currentValue;
  final int targetValue;
  final bool isCompleted;
  final bool isAwarded;

  const DailyQuest({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.bonusXp,
    required this.currentValue,
    required this.targetValue,
    required this.isCompleted,
    required this.isAwarded,
  });

  int get clampedCurrent => currentValue.clamp(0, targetValue);

  double get progress =>
      isCompleted ? 1.0 : (clampedCurrent / targetValue).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
    id,
    title,
    subtitle,
    bonusXp,
    currentValue,
    targetValue,
    isCompleted,
    isAwarded,
  ];
}

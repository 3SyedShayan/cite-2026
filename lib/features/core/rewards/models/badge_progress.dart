import 'package:equatable/equatable.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';

/// Live progress and unlock state for a single [BadgeDefinition].
class BadgeProgress extends Equatable {
  final BadgeDefinition definition;
  final int currentValue;
  final bool isUnlocked;
  final DateTime? unlockedAt;

  const BadgeProgress({
    required this.definition,
    required this.currentValue,
    required this.isUnlocked,
    this.unlockedAt,
  });

  int get targetValue => definition.targetValue;

  int get clampedCurrent => currentValue.clamp(0, targetValue);

  double get progress =>
      isUnlocked ? 1.0 : (clampedCurrent / targetValue).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
    definition,
    currentValue,
    isUnlocked,
    unlockedAt,
  ];
}

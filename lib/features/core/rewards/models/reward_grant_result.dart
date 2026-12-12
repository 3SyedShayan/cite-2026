import 'package:equatable/equatable.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';
import 'package:detox/features/core/rewards/models/daily_quest.dart';
import 'package:detox/features/core/rewards/models/level_info.dart';
import 'package:detox/features/core/rewards/models/point_event.dart';

/// Summary of an atomic reward grant emitted for UI feedback & celebrations.
class RewardGrantResult extends Equatable {
  final List<PointEvent> events;
  final int pointsAwarded;
  final int previousLevel;
  final LevelInfo newLevelInfo;
  final List<BadgeDefinition> newlyUnlockedBadges;
  final List<DailyQuest> completedQuests;
  final int? sessionMinutes;

  const RewardGrantResult({
    required this.events,
    required this.pointsAwarded,
    required this.previousLevel,
    required this.newLevelInfo,
    required this.newlyUnlockedBadges,
    required this.completedQuests,
    this.sessionMinutes,
  });

  bool get leveledUp => newLevelInfo.level > previousLevel;

  bool get hasModalCelebration => leveledUp || newlyUnlockedBadges.isNotEmpty;

  @override
  List<Object?> get props => [
    events,
    pointsAwarded,
    previousLevel,
    newLevelInfo,
    newlyUnlockedBadges,
    completedQuests,
    sessionMinutes,
  ];
}

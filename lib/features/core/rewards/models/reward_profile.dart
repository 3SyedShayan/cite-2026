import 'package:freezed_annotation/freezed_annotation.dart';

part 'reward_profile.freezed.dart';
part 'reward_profile.g.dart';

/// Rewards & university membership projection of `users/{uid}`.
@freezed
abstract class RewardProfile with _$RewardProfile {
  const RewardProfile._();

  const factory RewardProfile({
    required String uid,
    String? displayName,
    String? photoUrl,
    @Default(0) int totalPoints,
    @Default(0) int weeklyPoints,
    String? weeklyKey,
    @Default(1) int level,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    String? lastStudyDate,
    @Default(0) int totalSessionsCompleted,
    @Default(0) int totalFocusedMinutes,
    @Default(<String>[]) List<String> unlockedBadges,
    @Default(<String, DateTime>{}) Map<String, DateTime> badgeUnlockedAt,
    String? communityId,
    String? lastFirstSessionDate,
    String? lastDailyGoalDate,
    String? lastStreakBonusDate,
    String? questDateKey,
    @Default(<String>[]) List<String> awardedQuestIdsToday,
  }) = _RewardProfile;

  factory RewardProfile.fromJson(Map<String, dynamic> json) =>
      _$RewardProfileFromJson(json);
}

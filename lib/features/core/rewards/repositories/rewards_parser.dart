part of 'rewards_repo.dart';

class _RewardsParser {
  static RewardProfile parseProfile(String uid, Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['uid'] ??= uid;

    final rawBadgeMap = normalized['badgeUnlockedAt'];
    if (rawBadgeMap is Map) {
      final converted = <String, String>{};
      for (final entry in rawBadgeMap.entries) {
        final key = entry.key.toString();
        final val = entry.value;
        if (val is Timestamp) {
          converted[key] = val.toDate().toIso8601String();
        } else if (val is String) {
          converted[key] = val;
        }
      }
      normalized['badgeUnlockedAt'] = converted;
    }

    return RewardProfile.fromJson(normalized);
  }

  static PointEvent parseEvent(String id, Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['id'] ??= id;
    final createdAt = normalized['createdAt'];
    if (createdAt is Timestamp) {
      normalized['createdAt'] = createdAt.toDate().toIso8601String();
    } else if (createdAt == null) {
      normalized['createdAt'] = DateTime.now().toIso8601String();
    }
    return PointEvent.fromJson(normalized);
  }

  static Map<String, dynamic> serializeEvent(PointEvent event) {
    final json = event.toJson();
    json['createdAt'] = Timestamp.fromDate(event.createdAt);
    return json;
  }

  static Map<String, dynamic> serializeProfileUpdate(RewardProfile profile) {
    final badgeTimestamps = <String, dynamic>{
      for (final entry in profile.badgeUnlockedAt.entries)
        entry.key: Timestamp.fromDate(entry.value),
    };

    return {
      'totalPoints': profile.totalPoints,
      'weeklyPoints': profile.weeklyPoints,
      'weeklyKey': profile.weeklyKey,
      'level': profile.level,
      'currentStreak': profile.currentStreak,
      'longestStreak': profile.longestStreak,
      'lastStudyDate': profile.lastStudyDate,
      'totalSessionsCompleted': profile.totalSessionsCompleted,
      'totalFocusedMinutes': profile.totalFocusedMinutes,
      'unlockedBadges': profile.unlockedBadges,
      'badgeUnlockedAt': badgeTimestamps,
      'lastFirstSessionDate': profile.lastFirstSessionDate,
      'lastDailyGoalDate': profile.lastDailyGoalDate,
      'lastStreakBonusDate': profile.lastStreakBonusDate,
      'questDateKey': profile.questDateKey,
      'awardedQuestIdsToday': profile.awardedQuestIdsToday,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

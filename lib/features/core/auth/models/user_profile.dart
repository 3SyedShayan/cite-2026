import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Persistent per-user Firestore profile at `users/{uid}`.
@freezed
abstract class UserProfile with _$UserProfile {
  const UserProfile._();

  const factory UserProfile({
    required String uid,
    String? email,
    String? displayName,
    String? photoUrl,
    @Default(60) int dailyGoalMinutes,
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
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

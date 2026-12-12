import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_entry.freezed.dart';
part 'leaderboard_entry.g.dart';

/// Public denormalized student row at `communities/{uniId}/members/{uid}`.
@freezed
abstract class LeaderboardEntry with _$LeaderboardEntry {
  const LeaderboardEntry._();

  const factory LeaderboardEntry({
    required String uid,
    String? displayName,
    String? photoUrl,
    @Default(0) int totalPoints,
    @Default(0) int weeklyPoints,
    String? weeklyKey,
    @Default(1) int level,
    @Default('Scroll Breaker') String rankTitle,
    @Default(0) int currentStreak,
    String? topBadgeId,
    DateTime? updatedAt,
  }) = _LeaderboardEntry;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      _$LeaderboardEntryFromJson(json);
}

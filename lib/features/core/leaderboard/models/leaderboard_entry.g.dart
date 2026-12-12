// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leaderboard_entry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LeaderboardEntry _$LeaderboardEntryFromJson(Map<String, dynamic> json) =>
    _LeaderboardEntry(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
      weeklyPoints: (json['weeklyPoints'] as num?)?.toInt() ?? 0,
      weeklyKey: json['weeklyKey'] as String?,
      level: (json['level'] as num?)?.toInt() ?? 1,
      rankTitle: json['rankTitle'] as String? ?? 'Scroll Breaker',
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      topBadgeId: json['topBadgeId'] as String?,
      updatedAt: json['updatedAt'] == null
          ? null
          : DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$LeaderboardEntryToJson(_LeaderboardEntry instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'displayName': instance.displayName,
      'photoUrl': instance.photoUrl,
      'totalPoints': instance.totalPoints,
      'weeklyPoints': instance.weeklyPoints,
      'weeklyKey': instance.weeklyKey,
      'level': instance.level,
      'rankTitle': instance.rankTitle,
      'currentStreak': instance.currentStreak,
      'topBadgeId': instance.topBadgeId,
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  uid: json['uid'] as String,
  email: json['email'] as String?,
  displayName: json['displayName'] as String?,
  photoUrl: json['photoUrl'] as String?,
  dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 60,
  totalPoints: (json['totalPoints'] as num?)?.toInt() ?? 0,
  weeklyPoints: (json['weeklyPoints'] as num?)?.toInt() ?? 0,
  weeklyKey: json['weeklyKey'] as String?,
  level: (json['level'] as num?)?.toInt() ?? 1,
  currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
  longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
  lastStudyDate: json['lastStudyDate'] as String?,
  totalSessionsCompleted:
      (json['totalSessionsCompleted'] as num?)?.toInt() ?? 0,
  totalFocusedMinutes: (json['totalFocusedMinutes'] as num?)?.toInt() ?? 0,
  unlockedBadges:
      (json['unlockedBadges'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  badgeUnlockedAt:
      (json['badgeUnlockedAt'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, DateTime.parse(e as String)),
      ) ??
      const <String, DateTime>{},
  communityId: json['communityId'] as String?,
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'displayName': instance.displayName,
      'photoUrl': instance.photoUrl,
      'dailyGoalMinutes': instance.dailyGoalMinutes,
      'totalPoints': instance.totalPoints,
      'weeklyPoints': instance.weeklyPoints,
      'weeklyKey': instance.weeklyKey,
      'level': instance.level,
      'currentStreak': instance.currentStreak,
      'longestStreak': instance.longestStreak,
      'lastStudyDate': instance.lastStudyDate,
      'totalSessionsCompleted': instance.totalSessionsCompleted,
      'totalFocusedMinutes': instance.totalFocusedMinutes,
      'unlockedBadges': instance.unlockedBadges,
      'badgeUnlockedAt': instance.badgeUnlockedAt.map(
        (k, e) => MapEntry(k, e.toIso8601String()),
      ),
      'communityId': instance.communityId,
    };

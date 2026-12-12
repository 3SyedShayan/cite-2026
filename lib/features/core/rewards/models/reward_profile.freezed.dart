// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reward_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RewardProfile {

 String get uid; String? get displayName; String? get photoUrl; int get totalPoints; int get weeklyPoints; String? get weeklyKey; int get level; int get currentStreak; int get longestStreak; String? get lastStudyDate; int get totalSessionsCompleted; int get totalFocusedMinutes; List<String> get unlockedBadges; Map<String, DateTime> get badgeUnlockedAt; String? get communityId; String? get lastFirstSessionDate; String? get lastDailyGoalDate; String? get lastStreakBonusDate; String? get questDateKey; List<String> get awardedQuestIdsToday;
/// Create a copy of RewardProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RewardProfileCopyWith<RewardProfile> get copyWith => _$RewardProfileCopyWithImpl<RewardProfile>(this as RewardProfile, _$identity);

  /// Serializes this RewardProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RewardProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RewardProfile&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.totalPoints, _this.totalPoints) || other.totalPoints == _this.totalPoints)&&(identical(other.weeklyPoints, _this.weeklyPoints) || other.weeklyPoints == _this.weeklyPoints)&&(identical(other.weeklyKey, _this.weeklyKey) || other.weeklyKey == _this.weeklyKey)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.currentStreak, _this.currentStreak) || other.currentStreak == _this.currentStreak)&&(identical(other.longestStreak, _this.longestStreak) || other.longestStreak == _this.longestStreak)&&(identical(other.lastStudyDate, _this.lastStudyDate) || other.lastStudyDate == _this.lastStudyDate)&&(identical(other.totalSessionsCompleted, _this.totalSessionsCompleted) || other.totalSessionsCompleted == _this.totalSessionsCompleted)&&(identical(other.totalFocusedMinutes, _this.totalFocusedMinutes) || other.totalFocusedMinutes == _this.totalFocusedMinutes)&&const DeepCollectionEquality().equals(other.unlockedBadges, _this.unlockedBadges)&&const DeepCollectionEquality().equals(other.badgeUnlockedAt, _this.badgeUnlockedAt)&&(identical(other.communityId, _this.communityId) || other.communityId == _this.communityId)&&(identical(other.lastFirstSessionDate, _this.lastFirstSessionDate) || other.lastFirstSessionDate == _this.lastFirstSessionDate)&&(identical(other.lastDailyGoalDate, _this.lastDailyGoalDate) || other.lastDailyGoalDate == _this.lastDailyGoalDate)&&(identical(other.lastStreakBonusDate, _this.lastStreakBonusDate) || other.lastStreakBonusDate == _this.lastStreakBonusDate)&&(identical(other.questDateKey, _this.questDateKey) || other.questDateKey == _this.questDateKey)&&const DeepCollectionEquality().equals(other.awardedQuestIdsToday, _this.awardedQuestIdsToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RewardProfile;
  return Object.hashAll([runtimeType,_this.uid,_this.displayName,_this.photoUrl,_this.totalPoints,_this.weeklyPoints,_this.weeklyKey,_this.level,_this.currentStreak,_this.longestStreak,_this.lastStudyDate,_this.totalSessionsCompleted,_this.totalFocusedMinutes,const DeepCollectionEquality().hash(_this.unlockedBadges),const DeepCollectionEquality().hash(_this.badgeUnlockedAt),_this.communityId,_this.lastFirstSessionDate,_this.lastDailyGoalDate,_this.lastStreakBonusDate,_this.questDateKey,const DeepCollectionEquality().hash(_this.awardedQuestIdsToday)]);
}

@override
String toString() {
  final _this = this as RewardProfile;
  return 'RewardProfile(uid: ${_this.uid}, displayName: ${_this.displayName}, photoUrl: ${_this.photoUrl}, totalPoints: ${_this.totalPoints}, weeklyPoints: ${_this.weeklyPoints}, weeklyKey: ${_this.weeklyKey}, level: ${_this.level}, currentStreak: ${_this.currentStreak}, longestStreak: ${_this.longestStreak}, lastStudyDate: ${_this.lastStudyDate}, totalSessionsCompleted: ${_this.totalSessionsCompleted}, totalFocusedMinutes: ${_this.totalFocusedMinutes}, unlockedBadges: ${_this.unlockedBadges}, badgeUnlockedAt: ${_this.badgeUnlockedAt}, communityId: ${_this.communityId}, lastFirstSessionDate: ${_this.lastFirstSessionDate}, lastDailyGoalDate: ${_this.lastDailyGoalDate}, lastStreakBonusDate: ${_this.lastStreakBonusDate}, questDateKey: ${_this.questDateKey}, awardedQuestIdsToday: ${_this.awardedQuestIdsToday})';
}


}

/// @nodoc
abstract mixin class $RewardProfileCopyWith<$Res>  {
  factory $RewardProfileCopyWith(RewardProfile value, $Res Function(RewardProfile) _then) = _$RewardProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String? displayName, String? photoUrl, int totalPoints, int weeklyPoints, String? weeklyKey, int level, int currentStreak, int longestStreak, String? lastStudyDate, int totalSessionsCompleted, int totalFocusedMinutes, List<String> unlockedBadges, Map<String, DateTime> badgeUnlockedAt, String? communityId, String? lastFirstSessionDate, String? lastDailyGoalDate, String? lastStreakBonusDate, String? questDateKey, List<String> awardedQuestIdsToday
});




}
/// @nodoc
class _$RewardProfileCopyWithImpl<$Res>
    implements $RewardProfileCopyWith<$Res> {
  _$RewardProfileCopyWithImpl(this._self, this._then);

  final RewardProfile _self;
  final $Res Function(RewardProfile) _then;

/// Create a copy of RewardProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? displayName = freezed,Object? photoUrl = freezed,Object? totalPoints = null,Object? weeklyPoints = null,Object? weeklyKey = freezed,Object? level = null,Object? currentStreak = null,Object? longestStreak = null,Object? lastStudyDate = freezed,Object? totalSessionsCompleted = null,Object? totalFocusedMinutes = null,Object? unlockedBadges = null,Object? badgeUnlockedAt = null,Object? communityId = freezed,Object? lastFirstSessionDate = freezed,Object? lastDailyGoalDate = freezed,Object? lastStreakBonusDate = freezed,Object? questDateKey = freezed,Object? awardedQuestIdsToday = null,}) {
  return _then(RewardProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyPoints: null == weeklyPoints ? _self.weeklyPoints : weeklyPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyKey: freezed == weeklyKey ? _self.weeklyKey : weeklyKey // ignore: cast_nullable_to_non_nullable
as String?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,lastStudyDate: freezed == lastStudyDate ? _self.lastStudyDate : lastStudyDate // ignore: cast_nullable_to_non_nullable
as String?,totalSessionsCompleted: null == totalSessionsCompleted ? _self.totalSessionsCompleted : totalSessionsCompleted // ignore: cast_nullable_to_non_nullable
as int,totalFocusedMinutes: null == totalFocusedMinutes ? _self.totalFocusedMinutes : totalFocusedMinutes // ignore: cast_nullable_to_non_nullable
as int,unlockedBadges: null == unlockedBadges ? _self.unlockedBadges : unlockedBadges // ignore: cast_nullable_to_non_nullable
as List<String>,badgeUnlockedAt: null == badgeUnlockedAt ? _self.badgeUnlockedAt : badgeUnlockedAt // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,communityId: freezed == communityId ? _self.communityId : communityId // ignore: cast_nullable_to_non_nullable
as String?,lastFirstSessionDate: freezed == lastFirstSessionDate ? _self.lastFirstSessionDate : lastFirstSessionDate // ignore: cast_nullable_to_non_nullable
as String?,lastDailyGoalDate: freezed == lastDailyGoalDate ? _self.lastDailyGoalDate : lastDailyGoalDate // ignore: cast_nullable_to_non_nullable
as String?,lastStreakBonusDate: freezed == lastStreakBonusDate ? _self.lastStreakBonusDate : lastStreakBonusDate // ignore: cast_nullable_to_non_nullable
as String?,questDateKey: freezed == questDateKey ? _self.questDateKey : questDateKey // ignore: cast_nullable_to_non_nullable
as String?,awardedQuestIdsToday: null == awardedQuestIdsToday ? _self.awardedQuestIdsToday : awardedQuestIdsToday // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [RewardProfile].
extension RewardProfilePatterns on RewardProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RewardProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RewardProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RewardProfile value)  $default,){
final _that = this;
switch (_that) {
case _RewardProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RewardProfile value)?  $default,){
final _that = this;
switch (_that) {
case _RewardProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String? displayName,  String? photoUrl,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  int currentStreak,  int longestStreak,  String? lastStudyDate,  int totalSessionsCompleted,  int totalFocusedMinutes,  List<String> unlockedBadges,  Map<String, DateTime> badgeUnlockedAt,  String? communityId,  String? lastFirstSessionDate,  String? lastDailyGoalDate,  String? lastStreakBonusDate,  String? questDateKey,  List<String> awardedQuestIdsToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RewardProfile() when $default != null:
return $default(_that.uid,_that.displayName,_that.photoUrl,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.currentStreak,_that.longestStreak,_that.lastStudyDate,_that.totalSessionsCompleted,_that.totalFocusedMinutes,_that.unlockedBadges,_that.badgeUnlockedAt,_that.communityId,_that.lastFirstSessionDate,_that.lastDailyGoalDate,_that.lastStreakBonusDate,_that.questDateKey,_that.awardedQuestIdsToday);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String? displayName,  String? photoUrl,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  int currentStreak,  int longestStreak,  String? lastStudyDate,  int totalSessionsCompleted,  int totalFocusedMinutes,  List<String> unlockedBadges,  Map<String, DateTime> badgeUnlockedAt,  String? communityId,  String? lastFirstSessionDate,  String? lastDailyGoalDate,  String? lastStreakBonusDate,  String? questDateKey,  List<String> awardedQuestIdsToday)  $default,) {final _that = this;
switch (_that) {
case _RewardProfile():
return $default(_that.uid,_that.displayName,_that.photoUrl,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.currentStreak,_that.longestStreak,_that.lastStudyDate,_that.totalSessionsCompleted,_that.totalFocusedMinutes,_that.unlockedBadges,_that.badgeUnlockedAt,_that.communityId,_that.lastFirstSessionDate,_that.lastDailyGoalDate,_that.lastStreakBonusDate,_that.questDateKey,_that.awardedQuestIdsToday);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String? displayName,  String? photoUrl,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  int currentStreak,  int longestStreak,  String? lastStudyDate,  int totalSessionsCompleted,  int totalFocusedMinutes,  List<String> unlockedBadges,  Map<String, DateTime> badgeUnlockedAt,  String? communityId,  String? lastFirstSessionDate,  String? lastDailyGoalDate,  String? lastStreakBonusDate,  String? questDateKey,  List<String> awardedQuestIdsToday)?  $default,) {final _that = this;
switch (_that) {
case _RewardProfile() when $default != null:
return $default(_that.uid,_that.displayName,_that.photoUrl,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.currentStreak,_that.longestStreak,_that.lastStudyDate,_that.totalSessionsCompleted,_that.totalFocusedMinutes,_that.unlockedBadges,_that.badgeUnlockedAt,_that.communityId,_that.lastFirstSessionDate,_that.lastDailyGoalDate,_that.lastStreakBonusDate,_that.questDateKey,_that.awardedQuestIdsToday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RewardProfile extends RewardProfile {
  const _RewardProfile({required this.uid, this.displayName, this.photoUrl, this.totalPoints = 0, this.weeklyPoints = 0, this.weeklyKey, this.level = 1, this.currentStreak = 0, this.longestStreak = 0, this.lastStudyDate, this.totalSessionsCompleted = 0, this.totalFocusedMinutes = 0,  List<String> unlockedBadges = const <String>[],  Map<String, DateTime> badgeUnlockedAt = const <String, DateTime>{}, this.communityId, this.lastFirstSessionDate, this.lastDailyGoalDate, this.lastStreakBonusDate, this.questDateKey,  List<String> awardedQuestIdsToday = const <String>[]}): _unlockedBadges = unlockedBadges,_badgeUnlockedAt = badgeUnlockedAt,_awardedQuestIdsToday = awardedQuestIdsToday,super._();
  factory _RewardProfile.fromJson(Map<String, dynamic> json) => _$RewardProfileFromJson(json);

@override final  String uid;
@override final  String? displayName;
@override final  String? photoUrl;
@override@JsonKey() final  int totalPoints;
@override@JsonKey() final  int weeklyPoints;
@override final  String? weeklyKey;
@override@JsonKey() final  int level;
@override@JsonKey() final  int currentStreak;
@override@JsonKey() final  int longestStreak;
@override final  String? lastStudyDate;
@override@JsonKey() final  int totalSessionsCompleted;
@override@JsonKey() final  int totalFocusedMinutes;
 final  List<String> _unlockedBadges;
@override@JsonKey() List<String> get unlockedBadges {
  if (_unlockedBadges is EqualUnmodifiableListView) return _unlockedBadges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unlockedBadges);
}

 final  Map<String, DateTime> _badgeUnlockedAt;
@override@JsonKey() Map<String, DateTime> get badgeUnlockedAt {
  if (_badgeUnlockedAt is EqualUnmodifiableMapView) return _badgeUnlockedAt;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_badgeUnlockedAt);
}

@override final  String? communityId;
@override final  String? lastFirstSessionDate;
@override final  String? lastDailyGoalDate;
@override final  String? lastStreakBonusDate;
@override final  String? questDateKey;
 final  List<String> _awardedQuestIdsToday;
@override@JsonKey() List<String> get awardedQuestIdsToday {
  if (_awardedQuestIdsToday is EqualUnmodifiableListView) return _awardedQuestIdsToday;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_awardedQuestIdsToday);
}


/// Create a copy of RewardProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RewardProfileCopyWith<_RewardProfile> get copyWith => __$RewardProfileCopyWithImpl<_RewardProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RewardProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RewardProfile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&(identical(other.weeklyPoints, weeklyPoints) || other.weeklyPoints == weeklyPoints)&&(identical(other.weeklyKey, weeklyKey) || other.weeklyKey == weeklyKey)&&(identical(other.level, level) || other.level == level)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.lastStudyDate, lastStudyDate) || other.lastStudyDate == lastStudyDate)&&(identical(other.totalSessionsCompleted, totalSessionsCompleted) || other.totalSessionsCompleted == totalSessionsCompleted)&&(identical(other.totalFocusedMinutes, totalFocusedMinutes) || other.totalFocusedMinutes == totalFocusedMinutes)&&const DeepCollectionEquality().equals(other.unlockedBadges, _unlockedBadges)&&const DeepCollectionEquality().equals(other.badgeUnlockedAt, _badgeUnlockedAt)&&(identical(other.communityId, communityId) || other.communityId == communityId)&&(identical(other.lastFirstSessionDate, lastFirstSessionDate) || other.lastFirstSessionDate == lastFirstSessionDate)&&(identical(other.lastDailyGoalDate, lastDailyGoalDate) || other.lastDailyGoalDate == lastDailyGoalDate)&&(identical(other.lastStreakBonusDate, lastStreakBonusDate) || other.lastStreakBonusDate == lastStreakBonusDate)&&(identical(other.questDateKey, questDateKey) || other.questDateKey == questDateKey)&&const DeepCollectionEquality().equals(other.awardedQuestIdsToday, _awardedQuestIdsToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,uid,displayName,photoUrl,totalPoints,weeklyPoints,weeklyKey,level,currentStreak,longestStreak,lastStudyDate,totalSessionsCompleted,totalFocusedMinutes,const DeepCollectionEquality().hash(_unlockedBadges),const DeepCollectionEquality().hash(_badgeUnlockedAt),communityId,lastFirstSessionDate,lastDailyGoalDate,lastStreakBonusDate,questDateKey,const DeepCollectionEquality().hash(_awardedQuestIdsToday)]);
}

@override
String toString() {
    return 'RewardProfile(uid: $uid, displayName: $displayName, photoUrl: $photoUrl, totalPoints: $totalPoints, weeklyPoints: $weeklyPoints, weeklyKey: $weeklyKey, level: $level, currentStreak: $currentStreak, longestStreak: $longestStreak, lastStudyDate: $lastStudyDate, totalSessionsCompleted: $totalSessionsCompleted, totalFocusedMinutes: $totalFocusedMinutes, unlockedBadges: $unlockedBadges, badgeUnlockedAt: $badgeUnlockedAt, communityId: $communityId, lastFirstSessionDate: $lastFirstSessionDate, lastDailyGoalDate: $lastDailyGoalDate, lastStreakBonusDate: $lastStreakBonusDate, questDateKey: $questDateKey, awardedQuestIdsToday: $awardedQuestIdsToday)';
}


}

/// @nodoc
abstract mixin class _$RewardProfileCopyWith<$Res> implements $RewardProfileCopyWith<$Res> {
  factory _$RewardProfileCopyWith(_RewardProfile value, $Res Function(_RewardProfile) _then) = __$RewardProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String? displayName, String? photoUrl, int totalPoints, int weeklyPoints, String? weeklyKey, int level, int currentStreak, int longestStreak, String? lastStudyDate, int totalSessionsCompleted, int totalFocusedMinutes, List<String> unlockedBadges, Map<String, DateTime> badgeUnlockedAt, String? communityId, String? lastFirstSessionDate, String? lastDailyGoalDate, String? lastStreakBonusDate, String? questDateKey, List<String> awardedQuestIdsToday
});




}
/// @nodoc
class __$RewardProfileCopyWithImpl<$Res>
    implements _$RewardProfileCopyWith<$Res> {
  __$RewardProfileCopyWithImpl(this._self, this._then);

  final _RewardProfile _self;
  final $Res Function(_RewardProfile) _then;

/// Create a copy of RewardProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? displayName = freezed,Object? photoUrl = freezed,Object? totalPoints = null,Object? weeklyPoints = null,Object? weeklyKey = freezed,Object? level = null,Object? currentStreak = null,Object? longestStreak = null,Object? lastStudyDate = freezed,Object? totalSessionsCompleted = null,Object? totalFocusedMinutes = null,Object? unlockedBadges = null,Object? badgeUnlockedAt = null,Object? communityId = freezed,Object? lastFirstSessionDate = freezed,Object? lastDailyGoalDate = freezed,Object? lastStreakBonusDate = freezed,Object? questDateKey = freezed,Object? awardedQuestIdsToday = null,}) {
  return _then(_RewardProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyPoints: null == weeklyPoints ? _self.weeklyPoints : weeklyPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyKey: freezed == weeklyKey ? _self.weeklyKey : weeklyKey // ignore: cast_nullable_to_non_nullable
as String?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,lastStudyDate: freezed == lastStudyDate ? _self.lastStudyDate : lastStudyDate // ignore: cast_nullable_to_non_nullable
as String?,totalSessionsCompleted: null == totalSessionsCompleted ? _self.totalSessionsCompleted : totalSessionsCompleted // ignore: cast_nullable_to_non_nullable
as int,totalFocusedMinutes: null == totalFocusedMinutes ? _self.totalFocusedMinutes : totalFocusedMinutes // ignore: cast_nullable_to_non_nullable
as int,unlockedBadges: null == unlockedBadges ? _self._unlockedBadges : unlockedBadges // ignore: cast_nullable_to_non_nullable
as List<String>,badgeUnlockedAt: null == badgeUnlockedAt ? _self._badgeUnlockedAt : badgeUnlockedAt // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,communityId: freezed == communityId ? _self.communityId : communityId // ignore: cast_nullable_to_non_nullable
as String?,lastFirstSessionDate: freezed == lastFirstSessionDate ? _self.lastFirstSessionDate : lastFirstSessionDate // ignore: cast_nullable_to_non_nullable
as String?,lastDailyGoalDate: freezed == lastDailyGoalDate ? _self.lastDailyGoalDate : lastDailyGoalDate // ignore: cast_nullable_to_non_nullable
as String?,lastStreakBonusDate: freezed == lastStreakBonusDate ? _self.lastStreakBonusDate : lastStreakBonusDate // ignore: cast_nullable_to_non_nullable
as String?,questDateKey: freezed == questDateKey ? _self.questDateKey : questDateKey // ignore: cast_nullable_to_non_nullable
as String?,awardedQuestIdsToday: null == awardedQuestIdsToday ? _self._awardedQuestIdsToday : awardedQuestIdsToday // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on

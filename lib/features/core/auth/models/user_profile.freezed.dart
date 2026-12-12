// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserProfile {

 String get uid; String? get email; String? get displayName; String? get photoUrl; int get dailyGoalMinutes; int get totalPoints; int get weeklyPoints; String? get weeklyKey; int get level; int get currentStreak; int get longestStreak; String? get lastStudyDate; int get totalSessionsCompleted; int get totalFocusedMinutes; List<String> get unlockedBadges; Map<String, DateTime> get badgeUnlockedAt; String? get communityId;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);

  /// Serializes this UserProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.dailyGoalMinutes, _this.dailyGoalMinutes) || other.dailyGoalMinutes == _this.dailyGoalMinutes)&&(identical(other.totalPoints, _this.totalPoints) || other.totalPoints == _this.totalPoints)&&(identical(other.weeklyPoints, _this.weeklyPoints) || other.weeklyPoints == _this.weeklyPoints)&&(identical(other.weeklyKey, _this.weeklyKey) || other.weeklyKey == _this.weeklyKey)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.currentStreak, _this.currentStreak) || other.currentStreak == _this.currentStreak)&&(identical(other.longestStreak, _this.longestStreak) || other.longestStreak == _this.longestStreak)&&(identical(other.lastStudyDate, _this.lastStudyDate) || other.lastStudyDate == _this.lastStudyDate)&&(identical(other.totalSessionsCompleted, _this.totalSessionsCompleted) || other.totalSessionsCompleted == _this.totalSessionsCompleted)&&(identical(other.totalFocusedMinutes, _this.totalFocusedMinutes) || other.totalFocusedMinutes == _this.totalFocusedMinutes)&&const DeepCollectionEquality().equals(other.unlockedBadges, _this.unlockedBadges)&&const DeepCollectionEquality().equals(other.badgeUnlockedAt, _this.badgeUnlockedAt)&&(identical(other.communityId, _this.communityId) || other.communityId == _this.communityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserProfile;
  return Object.hash(runtimeType,_this.uid,_this.email,_this.displayName,_this.photoUrl,_this.dailyGoalMinutes,_this.totalPoints,_this.weeklyPoints,_this.weeklyKey,_this.level,_this.currentStreak,_this.longestStreak,_this.lastStudyDate,_this.totalSessionsCompleted,_this.totalFocusedMinutes,const DeepCollectionEquality().hash(_this.unlockedBadges),const DeepCollectionEquality().hash(_this.badgeUnlockedAt),_this.communityId);
}

@override
String toString() {
  final _this = this as UserProfile;
  return 'UserProfile(uid: ${_this.uid}, email: ${_this.email}, displayName: ${_this.displayName}, photoUrl: ${_this.photoUrl}, dailyGoalMinutes: ${_this.dailyGoalMinutes}, totalPoints: ${_this.totalPoints}, weeklyPoints: ${_this.weeklyPoints}, weeklyKey: ${_this.weeklyKey}, level: ${_this.level}, currentStreak: ${_this.currentStreak}, longestStreak: ${_this.longestStreak}, lastStudyDate: ${_this.lastStudyDate}, totalSessionsCompleted: ${_this.totalSessionsCompleted}, totalFocusedMinutes: ${_this.totalFocusedMinutes}, unlockedBadges: ${_this.unlockedBadges}, badgeUnlockedAt: ${_this.badgeUnlockedAt}, communityId: ${_this.communityId})';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String? email, String? displayName, String? photoUrl, int dailyGoalMinutes, int totalPoints, int weeklyPoints, String? weeklyKey, int level, int currentStreak, int longestStreak, String? lastStudyDate, int totalSessionsCompleted, int totalFocusedMinutes, List<String> unlockedBadges, Map<String, DateTime> badgeUnlockedAt, String? communityId
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? email = freezed,Object? displayName = freezed,Object? photoUrl = freezed,Object? dailyGoalMinutes = null,Object? totalPoints = null,Object? weeklyPoints = null,Object? weeklyKey = freezed,Object? level = null,Object? currentStreak = null,Object? longestStreak = null,Object? lastStudyDate = freezed,Object? totalSessionsCompleted = null,Object? totalFocusedMinutes = null,Object? unlockedBadges = null,Object? badgeUnlockedAt = null,Object? communityId = freezed,}) {
  return _then(UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,dailyGoalMinutes: null == dailyGoalMinutes ? _self.dailyGoalMinutes : dailyGoalMinutes // ignore: cast_nullable_to_non_nullable
as int,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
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
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String? email,  String? displayName,  String? photoUrl,  int dailyGoalMinutes,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  int currentStreak,  int longestStreak,  String? lastStudyDate,  int totalSessionsCompleted,  int totalFocusedMinutes,  List<String> unlockedBadges,  Map<String, DateTime> badgeUnlockedAt,  String? communityId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.email,_that.displayName,_that.photoUrl,_that.dailyGoalMinutes,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.currentStreak,_that.longestStreak,_that.lastStudyDate,_that.totalSessionsCompleted,_that.totalFocusedMinutes,_that.unlockedBadges,_that.badgeUnlockedAt,_that.communityId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String? email,  String? displayName,  String? photoUrl,  int dailyGoalMinutes,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  int currentStreak,  int longestStreak,  String? lastStudyDate,  int totalSessionsCompleted,  int totalFocusedMinutes,  List<String> unlockedBadges,  Map<String, DateTime> badgeUnlockedAt,  String? communityId)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.uid,_that.email,_that.displayName,_that.photoUrl,_that.dailyGoalMinutes,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.currentStreak,_that.longestStreak,_that.lastStudyDate,_that.totalSessionsCompleted,_that.totalFocusedMinutes,_that.unlockedBadges,_that.badgeUnlockedAt,_that.communityId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String? email,  String? displayName,  String? photoUrl,  int dailyGoalMinutes,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  int currentStreak,  int longestStreak,  String? lastStudyDate,  int totalSessionsCompleted,  int totalFocusedMinutes,  List<String> unlockedBadges,  Map<String, DateTime> badgeUnlockedAt,  String? communityId)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.uid,_that.email,_that.displayName,_that.photoUrl,_that.dailyGoalMinutes,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.currentStreak,_that.longestStreak,_that.lastStudyDate,_that.totalSessionsCompleted,_that.totalFocusedMinutes,_that.unlockedBadges,_that.badgeUnlockedAt,_that.communityId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfile extends UserProfile {
  const _UserProfile({required this.uid, this.email, this.displayName, this.photoUrl, this.dailyGoalMinutes = 60, this.totalPoints = 0, this.weeklyPoints = 0, this.weeklyKey, this.level = 1, this.currentStreak = 0, this.longestStreak = 0, this.lastStudyDate, this.totalSessionsCompleted = 0, this.totalFocusedMinutes = 0,  List<String> unlockedBadges = const <String>[],  Map<String, DateTime> badgeUnlockedAt = const <String, DateTime>{}, this.communityId}): _unlockedBadges = unlockedBadges,_badgeUnlockedAt = badgeUnlockedAt,super._();
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

@override final  String uid;
@override final  String? email;
@override final  String? displayName;
@override final  String? photoUrl;
@override@JsonKey() final  int dailyGoalMinutes;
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

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.email, email) || other.email == email)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.dailyGoalMinutes, dailyGoalMinutes) || other.dailyGoalMinutes == dailyGoalMinutes)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&(identical(other.weeklyPoints, weeklyPoints) || other.weeklyPoints == weeklyPoints)&&(identical(other.weeklyKey, weeklyKey) || other.weeklyKey == weeklyKey)&&(identical(other.level, level) || other.level == level)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak)&&(identical(other.lastStudyDate, lastStudyDate) || other.lastStudyDate == lastStudyDate)&&(identical(other.totalSessionsCompleted, totalSessionsCompleted) || other.totalSessionsCompleted == totalSessionsCompleted)&&(identical(other.totalFocusedMinutes, totalFocusedMinutes) || other.totalFocusedMinutes == totalFocusedMinutes)&&const DeepCollectionEquality().equals(other.unlockedBadges, _unlockedBadges)&&const DeepCollectionEquality().equals(other.badgeUnlockedAt, _badgeUnlockedAt)&&(identical(other.communityId, communityId) || other.communityId == communityId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,email,displayName,photoUrl,dailyGoalMinutes,totalPoints,weeklyPoints,weeklyKey,level,currentStreak,longestStreak,lastStudyDate,totalSessionsCompleted,totalFocusedMinutes,const DeepCollectionEquality().hash(_unlockedBadges),const DeepCollectionEquality().hash(_badgeUnlockedAt),communityId);
}

@override
String toString() {
    return 'UserProfile(uid: $uid, email: $email, displayName: $displayName, photoUrl: $photoUrl, dailyGoalMinutes: $dailyGoalMinutes, totalPoints: $totalPoints, weeklyPoints: $weeklyPoints, weeklyKey: $weeklyKey, level: $level, currentStreak: $currentStreak, longestStreak: $longestStreak, lastStudyDate: $lastStudyDate, totalSessionsCompleted: $totalSessionsCompleted, totalFocusedMinutes: $totalFocusedMinutes, unlockedBadges: $unlockedBadges, badgeUnlockedAt: $badgeUnlockedAt, communityId: $communityId)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String? email, String? displayName, String? photoUrl, int dailyGoalMinutes, int totalPoints, int weeklyPoints, String? weeklyKey, int level, int currentStreak, int longestStreak, String? lastStudyDate, int totalSessionsCompleted, int totalFocusedMinutes, List<String> unlockedBadges, Map<String, DateTime> badgeUnlockedAt, String? communityId
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? email = freezed,Object? displayName = freezed,Object? photoUrl = freezed,Object? dailyGoalMinutes = null,Object? totalPoints = null,Object? weeklyPoints = null,Object? weeklyKey = freezed,Object? level = null,Object? currentStreak = null,Object? longestStreak = null,Object? lastStudyDate = freezed,Object? totalSessionsCompleted = null,Object? totalFocusedMinutes = null,Object? unlockedBadges = null,Object? badgeUnlockedAt = null,Object? communityId = freezed,}) {
  return _then(_UserProfile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,dailyGoalMinutes: null == dailyGoalMinutes ? _self.dailyGoalMinutes : dailyGoalMinutes // ignore: cast_nullable_to_non_nullable
as int,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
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
as String?,
  ));
}


}

// dart format on

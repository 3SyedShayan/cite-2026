// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeaderboardEntry {

 String get uid; String? get displayName; String? get photoUrl; int get totalPoints; int get weeklyPoints; String? get weeklyKey; int get level; String get rankTitle; int get currentStreak; String? get topBadgeId; DateTime? get updatedAt;
/// Create a copy of LeaderboardEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LeaderboardEntryCopyWith<LeaderboardEntry> get copyWith => _$LeaderboardEntryCopyWithImpl<LeaderboardEntry>(this as LeaderboardEntry, _$identity);

  /// Serializes this LeaderboardEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LeaderboardEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LeaderboardEntry&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.totalPoints, _this.totalPoints) || other.totalPoints == _this.totalPoints)&&(identical(other.weeklyPoints, _this.weeklyPoints) || other.weeklyPoints == _this.weeklyPoints)&&(identical(other.weeklyKey, _this.weeklyKey) || other.weeklyKey == _this.weeklyKey)&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.rankTitle, _this.rankTitle) || other.rankTitle == _this.rankTitle)&&(identical(other.currentStreak, _this.currentStreak) || other.currentStreak == _this.currentStreak)&&(identical(other.topBadgeId, _this.topBadgeId) || other.topBadgeId == _this.topBadgeId)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LeaderboardEntry;
  return Object.hash(runtimeType,_this.uid,_this.displayName,_this.photoUrl,_this.totalPoints,_this.weeklyPoints,_this.weeklyKey,_this.level,_this.rankTitle,_this.currentStreak,_this.topBadgeId,_this.updatedAt);
}

@override
String toString() {
  final _this = this as LeaderboardEntry;
  return 'LeaderboardEntry(uid: ${_this.uid}, displayName: ${_this.displayName}, photoUrl: ${_this.photoUrl}, totalPoints: ${_this.totalPoints}, weeklyPoints: ${_this.weeklyPoints}, weeklyKey: ${_this.weeklyKey}, level: ${_this.level}, rankTitle: ${_this.rankTitle}, currentStreak: ${_this.currentStreak}, topBadgeId: ${_this.topBadgeId}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $LeaderboardEntryCopyWith<$Res>  {
  factory $LeaderboardEntryCopyWith(LeaderboardEntry value, $Res Function(LeaderboardEntry) _then) = _$LeaderboardEntryCopyWithImpl;
@useResult
$Res call({
 String uid, String? displayName, String? photoUrl, int totalPoints, int weeklyPoints, String? weeklyKey, int level, String rankTitle, int currentStreak, String? topBadgeId, DateTime? updatedAt
});




}
/// @nodoc
class _$LeaderboardEntryCopyWithImpl<$Res>
    implements $LeaderboardEntryCopyWith<$Res> {
  _$LeaderboardEntryCopyWithImpl(this._self, this._then);

  final LeaderboardEntry _self;
  final $Res Function(LeaderboardEntry) _then;

/// Create a copy of LeaderboardEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? displayName = freezed,Object? photoUrl = freezed,Object? totalPoints = null,Object? weeklyPoints = null,Object? weeklyKey = freezed,Object? level = null,Object? rankTitle = null,Object? currentStreak = null,Object? topBadgeId = freezed,Object? updatedAt = freezed,}) {
  return _then(LeaderboardEntry(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyPoints: null == weeklyPoints ? _self.weeklyPoints : weeklyPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyKey: freezed == weeklyKey ? _self.weeklyKey : weeklyKey // ignore: cast_nullable_to_non_nullable
as String?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,rankTitle: null == rankTitle ? _self.rankTitle : rankTitle // ignore: cast_nullable_to_non_nullable
as String,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,topBadgeId: freezed == topBadgeId ? _self.topBadgeId : topBadgeId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [LeaderboardEntry].
extension LeaderboardEntryPatterns on LeaderboardEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LeaderboardEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LeaderboardEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LeaderboardEntry value)  $default,){
final _that = this;
switch (_that) {
case _LeaderboardEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LeaderboardEntry value)?  $default,){
final _that = this;
switch (_that) {
case _LeaderboardEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String? displayName,  String? photoUrl,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  String rankTitle,  int currentStreak,  String? topBadgeId,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LeaderboardEntry() when $default != null:
return $default(_that.uid,_that.displayName,_that.photoUrl,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.rankTitle,_that.currentStreak,_that.topBadgeId,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String? displayName,  String? photoUrl,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  String rankTitle,  int currentStreak,  String? topBadgeId,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _LeaderboardEntry():
return $default(_that.uid,_that.displayName,_that.photoUrl,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.rankTitle,_that.currentStreak,_that.topBadgeId,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String? displayName,  String? photoUrl,  int totalPoints,  int weeklyPoints,  String? weeklyKey,  int level,  String rankTitle,  int currentStreak,  String? topBadgeId,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _LeaderboardEntry() when $default != null:
return $default(_that.uid,_that.displayName,_that.photoUrl,_that.totalPoints,_that.weeklyPoints,_that.weeklyKey,_that.level,_that.rankTitle,_that.currentStreak,_that.topBadgeId,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LeaderboardEntry extends LeaderboardEntry {
  const _LeaderboardEntry({required this.uid, this.displayName, this.photoUrl, this.totalPoints = 0, this.weeklyPoints = 0, this.weeklyKey, this.level = 1, this.rankTitle = 'Scroll Breaker', this.currentStreak = 0, this.topBadgeId, this.updatedAt}): super._();
  factory _LeaderboardEntry.fromJson(Map<String, dynamic> json) => _$LeaderboardEntryFromJson(json);

@override final  String uid;
@override final  String? displayName;
@override final  String? photoUrl;
@override@JsonKey() final  int totalPoints;
@override@JsonKey() final  int weeklyPoints;
@override final  String? weeklyKey;
@override@JsonKey() final  int level;
@override@JsonKey() final  String rankTitle;
@override@JsonKey() final  int currentStreak;
@override final  String? topBadgeId;
@override final  DateTime? updatedAt;

/// Create a copy of LeaderboardEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LeaderboardEntryCopyWith<_LeaderboardEntry> get copyWith => __$LeaderboardEntryCopyWithImpl<_LeaderboardEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LeaderboardEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LeaderboardEntry&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.totalPoints, totalPoints) || other.totalPoints == totalPoints)&&(identical(other.weeklyPoints, weeklyPoints) || other.weeklyPoints == weeklyPoints)&&(identical(other.weeklyKey, weeklyKey) || other.weeklyKey == weeklyKey)&&(identical(other.level, level) || other.level == level)&&(identical(other.rankTitle, rankTitle) || other.rankTitle == rankTitle)&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.topBadgeId, topBadgeId) || other.topBadgeId == topBadgeId)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,displayName,photoUrl,totalPoints,weeklyPoints,weeklyKey,level,rankTitle,currentStreak,topBadgeId,updatedAt);
}

@override
String toString() {
    return 'LeaderboardEntry(uid: $uid, displayName: $displayName, photoUrl: $photoUrl, totalPoints: $totalPoints, weeklyPoints: $weeklyPoints, weeklyKey: $weeklyKey, level: $level, rankTitle: $rankTitle, currentStreak: $currentStreak, topBadgeId: $topBadgeId, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$LeaderboardEntryCopyWith<$Res> implements $LeaderboardEntryCopyWith<$Res> {
  factory _$LeaderboardEntryCopyWith(_LeaderboardEntry value, $Res Function(_LeaderboardEntry) _then) = __$LeaderboardEntryCopyWithImpl;
@override @useResult
$Res call({
 String uid, String? displayName, String? photoUrl, int totalPoints, int weeklyPoints, String? weeklyKey, int level, String rankTitle, int currentStreak, String? topBadgeId, DateTime? updatedAt
});




}
/// @nodoc
class __$LeaderboardEntryCopyWithImpl<$Res>
    implements _$LeaderboardEntryCopyWith<$Res> {
  __$LeaderboardEntryCopyWithImpl(this._self, this._then);

  final _LeaderboardEntry _self;
  final $Res Function(_LeaderboardEntry) _then;

/// Create a copy of LeaderboardEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? displayName = freezed,Object? photoUrl = freezed,Object? totalPoints = null,Object? weeklyPoints = null,Object? weeklyKey = freezed,Object? level = null,Object? rankTitle = null,Object? currentStreak = null,Object? topBadgeId = freezed,Object? updatedAt = freezed,}) {
  return _then(_LeaderboardEntry(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,totalPoints: null == totalPoints ? _self.totalPoints : totalPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyPoints: null == weeklyPoints ? _self.weeklyPoints : weeklyPoints // ignore: cast_nullable_to_non_nullable
as int,weeklyKey: freezed == weeklyKey ? _self.weeklyKey : weeklyKey // ignore: cast_nullable_to_non_nullable
as String?,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,rankTitle: null == rankTitle ? _self.rankTitle : rankTitle // ignore: cast_nullable_to_non_nullable
as String,currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,topBadgeId: freezed == topBadgeId ? _self.topBadgeId : topBadgeId // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on

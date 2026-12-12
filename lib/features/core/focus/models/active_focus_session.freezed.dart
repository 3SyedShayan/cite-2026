// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'active_focus_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ActiveFocusSession {

 String get sessionId; int get plannedMinutes; int get durationSeconds; DateTime get startedAt; DateTime? get targetEndAt; int? get remainingSecondsWhenPaused; bool get isPaused; bool get hasCompleted;
/// Create a copy of ActiveFocusSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActiveFocusSessionCopyWith<ActiveFocusSession> get copyWith => _$ActiveFocusSessionCopyWithImpl<ActiveFocusSession>(this as ActiveFocusSession, _$identity);

  /// Serializes this ActiveFocusSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActiveFocusSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveFocusSession&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.plannedMinutes, _this.plannedMinutes) || other.plannedMinutes == _this.plannedMinutes)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.targetEndAt, _this.targetEndAt) || other.targetEndAt == _this.targetEndAt)&&(identical(other.remainingSecondsWhenPaused, _this.remainingSecondsWhenPaused) || other.remainingSecondsWhenPaused == _this.remainingSecondsWhenPaused)&&(identical(other.isPaused, _this.isPaused) || other.isPaused == _this.isPaused)&&(identical(other.hasCompleted, _this.hasCompleted) || other.hasCompleted == _this.hasCompleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActiveFocusSession;
  return Object.hash(runtimeType,_this.sessionId,_this.plannedMinutes,_this.durationSeconds,_this.startedAt,_this.targetEndAt,_this.remainingSecondsWhenPaused,_this.isPaused,_this.hasCompleted);
}

@override
String toString() {
  final _this = this as ActiveFocusSession;
  return 'ActiveFocusSession(sessionId: ${_this.sessionId}, plannedMinutes: ${_this.plannedMinutes}, durationSeconds: ${_this.durationSeconds}, startedAt: ${_this.startedAt}, targetEndAt: ${_this.targetEndAt}, remainingSecondsWhenPaused: ${_this.remainingSecondsWhenPaused}, isPaused: ${_this.isPaused}, hasCompleted: ${_this.hasCompleted})';
}


}

/// @nodoc
abstract mixin class $ActiveFocusSessionCopyWith<$Res>  {
  factory $ActiveFocusSessionCopyWith(ActiveFocusSession value, $Res Function(ActiveFocusSession) _then) = _$ActiveFocusSessionCopyWithImpl;
@useResult
$Res call({
 String sessionId, int plannedMinutes, int durationSeconds, DateTime startedAt, DateTime? targetEndAt, int? remainingSecondsWhenPaused, bool isPaused, bool hasCompleted
});




}
/// @nodoc
class _$ActiveFocusSessionCopyWithImpl<$Res>
    implements $ActiveFocusSessionCopyWith<$Res> {
  _$ActiveFocusSessionCopyWithImpl(this._self, this._then);

  final ActiveFocusSession _self;
  final $Res Function(ActiveFocusSession) _then;

/// Create a copy of ActiveFocusSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? plannedMinutes = null,Object? durationSeconds = null,Object? startedAt = null,Object? targetEndAt = freezed,Object? remainingSecondsWhenPaused = freezed,Object? isPaused = null,Object? hasCompleted = null,}) {
  return _then(ActiveFocusSession(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,plannedMinutes: null == plannedMinutes ? _self.plannedMinutes : plannedMinutes // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,targetEndAt: freezed == targetEndAt ? _self.targetEndAt : targetEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,remainingSecondsWhenPaused: freezed == remainingSecondsWhenPaused ? _self.remainingSecondsWhenPaused : remainingSecondsWhenPaused // ignore: cast_nullable_to_non_nullable
as int?,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,hasCompleted: null == hasCompleted ? _self.hasCompleted : hasCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ActiveFocusSession].
extension ActiveFocusSessionPatterns on ActiveFocusSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActiveFocusSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActiveFocusSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActiveFocusSession value)  $default,){
final _that = this;
switch (_that) {
case _ActiveFocusSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActiveFocusSession value)?  $default,){
final _that = this;
switch (_that) {
case _ActiveFocusSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  int plannedMinutes,  int durationSeconds,  DateTime startedAt,  DateTime? targetEndAt,  int? remainingSecondsWhenPaused,  bool isPaused,  bool hasCompleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActiveFocusSession() when $default != null:
return $default(_that.sessionId,_that.plannedMinutes,_that.durationSeconds,_that.startedAt,_that.targetEndAt,_that.remainingSecondsWhenPaused,_that.isPaused,_that.hasCompleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  int plannedMinutes,  int durationSeconds,  DateTime startedAt,  DateTime? targetEndAt,  int? remainingSecondsWhenPaused,  bool isPaused,  bool hasCompleted)  $default,) {final _that = this;
switch (_that) {
case _ActiveFocusSession():
return $default(_that.sessionId,_that.plannedMinutes,_that.durationSeconds,_that.startedAt,_that.targetEndAt,_that.remainingSecondsWhenPaused,_that.isPaused,_that.hasCompleted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  int plannedMinutes,  int durationSeconds,  DateTime startedAt,  DateTime? targetEndAt,  int? remainingSecondsWhenPaused,  bool isPaused,  bool hasCompleted)?  $default,) {final _that = this;
switch (_that) {
case _ActiveFocusSession() when $default != null:
return $default(_that.sessionId,_that.plannedMinutes,_that.durationSeconds,_that.startedAt,_that.targetEndAt,_that.remainingSecondsWhenPaused,_that.isPaused,_that.hasCompleted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActiveFocusSession extends ActiveFocusSession {
  const _ActiveFocusSession({required this.sessionId, required this.plannedMinutes, required this.durationSeconds, required this.startedAt, this.targetEndAt, this.remainingSecondsWhenPaused, this.isPaused = false, this.hasCompleted = false}): super._();
  factory _ActiveFocusSession.fromJson(Map<String, dynamic> json) => _$ActiveFocusSessionFromJson(json);

@override final  String sessionId;
@override final  int plannedMinutes;
@override final  int durationSeconds;
@override final  DateTime startedAt;
@override final  DateTime? targetEndAt;
@override final  int? remainingSecondsWhenPaused;
@override@JsonKey() final  bool isPaused;
@override@JsonKey() final  bool hasCompleted;

/// Create a copy of ActiveFocusSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActiveFocusSessionCopyWith<_ActiveFocusSession> get copyWith => __$ActiveFocusSessionCopyWithImpl<_ActiveFocusSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActiveFocusSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActiveFocusSession&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.plannedMinutes, plannedMinutes) || other.plannedMinutes == plannedMinutes)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.targetEndAt, targetEndAt) || other.targetEndAt == targetEndAt)&&(identical(other.remainingSecondsWhenPaused, remainingSecondsWhenPaused) || other.remainingSecondsWhenPaused == remainingSecondsWhenPaused)&&(identical(other.isPaused, isPaused) || other.isPaused == isPaused)&&(identical(other.hasCompleted, hasCompleted) || other.hasCompleted == hasCompleted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,plannedMinutes,durationSeconds,startedAt,targetEndAt,remainingSecondsWhenPaused,isPaused,hasCompleted);
}

@override
String toString() {
    return 'ActiveFocusSession(sessionId: $sessionId, plannedMinutes: $plannedMinutes, durationSeconds: $durationSeconds, startedAt: $startedAt, targetEndAt: $targetEndAt, remainingSecondsWhenPaused: $remainingSecondsWhenPaused, isPaused: $isPaused, hasCompleted: $hasCompleted)';
}


}

/// @nodoc
abstract mixin class _$ActiveFocusSessionCopyWith<$Res> implements $ActiveFocusSessionCopyWith<$Res> {
  factory _$ActiveFocusSessionCopyWith(_ActiveFocusSession value, $Res Function(_ActiveFocusSession) _then) = __$ActiveFocusSessionCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, int plannedMinutes, int durationSeconds, DateTime startedAt, DateTime? targetEndAt, int? remainingSecondsWhenPaused, bool isPaused, bool hasCompleted
});




}
/// @nodoc
class __$ActiveFocusSessionCopyWithImpl<$Res>
    implements _$ActiveFocusSessionCopyWith<$Res> {
  __$ActiveFocusSessionCopyWithImpl(this._self, this._then);

  final _ActiveFocusSession _self;
  final $Res Function(_ActiveFocusSession) _then;

/// Create a copy of ActiveFocusSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? plannedMinutes = null,Object? durationSeconds = null,Object? startedAt = null,Object? targetEndAt = freezed,Object? remainingSecondsWhenPaused = freezed,Object? isPaused = null,Object? hasCompleted = null,}) {
  return _then(_ActiveFocusSession(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,plannedMinutes: null == plannedMinutes ? _self.plannedMinutes : plannedMinutes // ignore: cast_nullable_to_non_nullable
as int,durationSeconds: null == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,targetEndAt: freezed == targetEndAt ? _self.targetEndAt : targetEndAt // ignore: cast_nullable_to_non_nullable
as DateTime?,remainingSecondsWhenPaused: freezed == remainingSecondsWhenPaused ? _self.remainingSecondsWhenPaused : remainingSecondsWhenPaused // ignore: cast_nullable_to_non_nullable
as int?,isPaused: null == isPaused ? _self.isPaused : isPaused // ignore: cast_nullable_to_non_nullable
as bool,hasCompleted: null == hasCompleted ? _self.hasCompleted : hasCompleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

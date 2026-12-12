// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'focus_session_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FocusSessionRecord {

 String get id; int get plannedMinutes; int get completedMinutes; int get pointsAwarded; String get dateKey; DateTime get startedAt; DateTime get completedAt;
/// Create a copy of FocusSessionRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FocusSessionRecordCopyWith<FocusSessionRecord> get copyWith => _$FocusSessionRecordCopyWithImpl<FocusSessionRecord>(this as FocusSessionRecord, _$identity);

  /// Serializes this FocusSessionRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FocusSessionRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FocusSessionRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.plannedMinutes, _this.plannedMinutes) || other.plannedMinutes == _this.plannedMinutes)&&(identical(other.completedMinutes, _this.completedMinutes) || other.completedMinutes == _this.completedMinutes)&&(identical(other.pointsAwarded, _this.pointsAwarded) || other.pointsAwarded == _this.pointsAwarded)&&(identical(other.dateKey, _this.dateKey) || other.dateKey == _this.dateKey)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FocusSessionRecord;
  return Object.hash(runtimeType,_this.id,_this.plannedMinutes,_this.completedMinutes,_this.pointsAwarded,_this.dateKey,_this.startedAt,_this.completedAt);
}

@override
String toString() {
  final _this = this as FocusSessionRecord;
  return 'FocusSessionRecord(id: ${_this.id}, plannedMinutes: ${_this.plannedMinutes}, completedMinutes: ${_this.completedMinutes}, pointsAwarded: ${_this.pointsAwarded}, dateKey: ${_this.dateKey}, startedAt: ${_this.startedAt}, completedAt: ${_this.completedAt})';
}


}

/// @nodoc
abstract mixin class $FocusSessionRecordCopyWith<$Res>  {
  factory $FocusSessionRecordCopyWith(FocusSessionRecord value, $Res Function(FocusSessionRecord) _then) = _$FocusSessionRecordCopyWithImpl;
@useResult
$Res call({
 String id, int plannedMinutes, int completedMinutes, int pointsAwarded, String dateKey, DateTime startedAt, DateTime completedAt
});




}
/// @nodoc
class _$FocusSessionRecordCopyWithImpl<$Res>
    implements $FocusSessionRecordCopyWith<$Res> {
  _$FocusSessionRecordCopyWithImpl(this._self, this._then);

  final FocusSessionRecord _self;
  final $Res Function(FocusSessionRecord) _then;

/// Create a copy of FocusSessionRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? plannedMinutes = null,Object? completedMinutes = null,Object? pointsAwarded = null,Object? dateKey = null,Object? startedAt = null,Object? completedAt = null,}) {
  return _then(FocusSessionRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,plannedMinutes: null == plannedMinutes ? _self.plannedMinutes : plannedMinutes // ignore: cast_nullable_to_non_nullable
as int,completedMinutes: null == completedMinutes ? _self.completedMinutes : completedMinutes // ignore: cast_nullable_to_non_nullable
as int,pointsAwarded: null == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int,dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FocusSessionRecord].
extension FocusSessionRecordPatterns on FocusSessionRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FocusSessionRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FocusSessionRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FocusSessionRecord value)  $default,){
final _that = this;
switch (_that) {
case _FocusSessionRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FocusSessionRecord value)?  $default,){
final _that = this;
switch (_that) {
case _FocusSessionRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int plannedMinutes,  int completedMinutes,  int pointsAwarded,  String dateKey,  DateTime startedAt,  DateTime completedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FocusSessionRecord() when $default != null:
return $default(_that.id,_that.plannedMinutes,_that.completedMinutes,_that.pointsAwarded,_that.dateKey,_that.startedAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int plannedMinutes,  int completedMinutes,  int pointsAwarded,  String dateKey,  DateTime startedAt,  DateTime completedAt)  $default,) {final _that = this;
switch (_that) {
case _FocusSessionRecord():
return $default(_that.id,_that.plannedMinutes,_that.completedMinutes,_that.pointsAwarded,_that.dateKey,_that.startedAt,_that.completedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int plannedMinutes,  int completedMinutes,  int pointsAwarded,  String dateKey,  DateTime startedAt,  DateTime completedAt)?  $default,) {final _that = this;
switch (_that) {
case _FocusSessionRecord() when $default != null:
return $default(_that.id,_that.plannedMinutes,_that.completedMinutes,_that.pointsAwarded,_that.dateKey,_that.startedAt,_that.completedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FocusSessionRecord extends FocusSessionRecord {
  const _FocusSessionRecord({required this.id, required this.plannedMinutes, required this.completedMinutes, this.pointsAwarded = 0, required this.dateKey, required this.startedAt, required this.completedAt}): super._();
  factory _FocusSessionRecord.fromJson(Map<String, dynamic> json) => _$FocusSessionRecordFromJson(json);

@override final  String id;
@override final  int plannedMinutes;
@override final  int completedMinutes;
@override@JsonKey() final  int pointsAwarded;
@override final  String dateKey;
@override final  DateTime startedAt;
@override final  DateTime completedAt;

/// Create a copy of FocusSessionRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FocusSessionRecordCopyWith<_FocusSessionRecord> get copyWith => __$FocusSessionRecordCopyWithImpl<_FocusSessionRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FocusSessionRecordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FocusSessionRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.plannedMinutes, plannedMinutes) || other.plannedMinutes == plannedMinutes)&&(identical(other.completedMinutes, completedMinutes) || other.completedMinutes == completedMinutes)&&(identical(other.pointsAwarded, pointsAwarded) || other.pointsAwarded == pointsAwarded)&&(identical(other.dateKey, dateKey) || other.dateKey == dateKey)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,plannedMinutes,completedMinutes,pointsAwarded,dateKey,startedAt,completedAt);
}

@override
String toString() {
    return 'FocusSessionRecord(id: $id, plannedMinutes: $plannedMinutes, completedMinutes: $completedMinutes, pointsAwarded: $pointsAwarded, dateKey: $dateKey, startedAt: $startedAt, completedAt: $completedAt)';
}


}

/// @nodoc
abstract mixin class _$FocusSessionRecordCopyWith<$Res> implements $FocusSessionRecordCopyWith<$Res> {
  factory _$FocusSessionRecordCopyWith(_FocusSessionRecord value, $Res Function(_FocusSessionRecord) _then) = __$FocusSessionRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, int plannedMinutes, int completedMinutes, int pointsAwarded, String dateKey, DateTime startedAt, DateTime completedAt
});




}
/// @nodoc
class __$FocusSessionRecordCopyWithImpl<$Res>
    implements _$FocusSessionRecordCopyWith<$Res> {
  __$FocusSessionRecordCopyWithImpl(this._self, this._then);

  final _FocusSessionRecord _self;
  final $Res Function(_FocusSessionRecord) _then;

/// Create a copy of FocusSessionRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? plannedMinutes = null,Object? completedMinutes = null,Object? pointsAwarded = null,Object? dateKey = null,Object? startedAt = null,Object? completedAt = null,}) {
  return _then(_FocusSessionRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,plannedMinutes: null == plannedMinutes ? _self.plannedMinutes : plannedMinutes // ignore: cast_nullable_to_non_nullable
as int,completedMinutes: null == completedMinutes ? _self.completedMinutes : completedMinutes // ignore: cast_nullable_to_non_nullable
as int,pointsAwarded: null == pointsAwarded ? _self.pointsAwarded : pointsAwarded // ignore: cast_nullable_to_non_nullable
as int,dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

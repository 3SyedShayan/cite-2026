// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'point_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PointEvent {

 String get id; PointEventType get type; int get points; String get title; String? get description; String get dateKey; String? get referenceId; DateTime get createdAt;
/// Create a copy of PointEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PointEventCopyWith<PointEvent> get copyWith => _$PointEventCopyWithImpl<PointEvent>(this as PointEvent, _$identity);

  /// Serializes this PointEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PointEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PointEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.dateKey, _this.dateKey) || other.dateKey == _this.dateKey)&&(identical(other.referenceId, _this.referenceId) || other.referenceId == _this.referenceId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PointEvent;
  return Object.hash(runtimeType,_this.id,_this.type,_this.points,_this.title,_this.description,_this.dateKey,_this.referenceId,_this.createdAt);
}

@override
String toString() {
  final _this = this as PointEvent;
  return 'PointEvent(id: ${_this.id}, type: ${_this.type}, points: ${_this.points}, title: ${_this.title}, description: ${_this.description}, dateKey: ${_this.dateKey}, referenceId: ${_this.referenceId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PointEventCopyWith<$Res>  {
  factory $PointEventCopyWith(PointEvent value, $Res Function(PointEvent) _then) = _$PointEventCopyWithImpl;
@useResult
$Res call({
 String id, PointEventType type, int points, String title, String? description, String dateKey, String? referenceId, DateTime createdAt
});




}
/// @nodoc
class _$PointEventCopyWithImpl<$Res>
    implements $PointEventCopyWith<$Res> {
  _$PointEventCopyWithImpl(this._self, this._then);

  final PointEvent _self;
  final $Res Function(PointEvent) _then;

/// Create a copy of PointEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? points = null,Object? title = null,Object? description = freezed,Object? dateKey = null,Object? referenceId = freezed,Object? createdAt = null,}) {
  return _then(PointEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PointEventType,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,referenceId: freezed == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PointEvent].
extension PointEventPatterns on PointEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PointEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PointEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PointEvent value)  $default,){
final _that = this;
switch (_that) {
case _PointEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PointEvent value)?  $default,){
final _that = this;
switch (_that) {
case _PointEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PointEventType type,  int points,  String title,  String? description,  String dateKey,  String? referenceId,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PointEvent() when $default != null:
return $default(_that.id,_that.type,_that.points,_that.title,_that.description,_that.dateKey,_that.referenceId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PointEventType type,  int points,  String title,  String? description,  String dateKey,  String? referenceId,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _PointEvent():
return $default(_that.id,_that.type,_that.points,_that.title,_that.description,_that.dateKey,_that.referenceId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PointEventType type,  int points,  String title,  String? description,  String dateKey,  String? referenceId,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PointEvent() when $default != null:
return $default(_that.id,_that.type,_that.points,_that.title,_that.description,_that.dateKey,_that.referenceId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PointEvent extends PointEvent {
  const _PointEvent({required this.id, required this.type, required this.points, required this.title, this.description, required this.dateKey, this.referenceId, required this.createdAt}): super._();
  factory _PointEvent.fromJson(Map<String, dynamic> json) => _$PointEventFromJson(json);

@override final  String id;
@override final  PointEventType type;
@override final  int points;
@override final  String title;
@override final  String? description;
@override final  String dateKey;
@override final  String? referenceId;
@override final  DateTime createdAt;

/// Create a copy of PointEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PointEventCopyWith<_PointEvent> get copyWith => __$PointEventCopyWithImpl<_PointEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PointEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PointEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.points, points) || other.points == points)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.dateKey, dateKey) || other.dateKey == dateKey)&&(identical(other.referenceId, referenceId) || other.referenceId == referenceId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,points,title,description,dateKey,referenceId,createdAt);
}

@override
String toString() {
    return 'PointEvent(id: $id, type: $type, points: $points, title: $title, description: $description, dateKey: $dateKey, referenceId: $referenceId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PointEventCopyWith<$Res> implements $PointEventCopyWith<$Res> {
  factory _$PointEventCopyWith(_PointEvent value, $Res Function(_PointEvent) _then) = __$PointEventCopyWithImpl;
@override @useResult
$Res call({
 String id, PointEventType type, int points, String title, String? description, String dateKey, String? referenceId, DateTime createdAt
});




}
/// @nodoc
class __$PointEventCopyWithImpl<$Res>
    implements _$PointEventCopyWith<$Res> {
  __$PointEventCopyWithImpl(this._self, this._then);

  final _PointEvent _self;
  final $Res Function(_PointEvent) _then;

/// Create a copy of PointEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? points = null,Object? title = null,Object? description = freezed,Object? dateKey = null,Object? referenceId = freezed,Object? createdAt = null,}) {
  return _then(_PointEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PointEventType,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dateKey: null == dateKey ? _self.dateKey : dateKey // ignore: cast_nullable_to_non_nullable
as String,referenceId: freezed == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

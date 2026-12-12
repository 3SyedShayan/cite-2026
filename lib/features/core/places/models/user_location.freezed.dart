// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserLocation {

 double get lat; double get lng; String get label; String? get subtitle; bool get isPinnedToNust; double? get actualLat; double? get actualLng;
/// Create a copy of UserLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserLocationCopyWith<UserLocation> get copyWith => _$UserLocationCopyWithImpl<UserLocation>(this as UserLocation, _$identity);

  /// Serializes this UserLocation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserLocation&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.subtitle, _this.subtitle) || other.subtitle == _this.subtitle)&&(identical(other.isPinnedToNust, _this.isPinnedToNust) || other.isPinnedToNust == _this.isPinnedToNust)&&(identical(other.actualLat, _this.actualLat) || other.actualLat == _this.actualLat)&&(identical(other.actualLng, _this.actualLng) || other.actualLng == _this.actualLng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserLocation;
  return Object.hash(runtimeType,_this.lat,_this.lng,_this.label,_this.subtitle,_this.isPinnedToNust,_this.actualLat,_this.actualLng);
}

@override
String toString() {
  final _this = this as UserLocation;
  return 'UserLocation(lat: ${_this.lat}, lng: ${_this.lng}, label: ${_this.label}, subtitle: ${_this.subtitle}, isPinnedToNust: ${_this.isPinnedToNust}, actualLat: ${_this.actualLat}, actualLng: ${_this.actualLng})';
}


}

/// @nodoc
abstract mixin class $UserLocationCopyWith<$Res>  {
  factory $UserLocationCopyWith(UserLocation value, $Res Function(UserLocation) _then) = _$UserLocationCopyWithImpl;
@useResult
$Res call({
 double lat, double lng, String label, String? subtitle, bool isPinnedToNust, double? actualLat, double? actualLng
});




}
/// @nodoc
class _$UserLocationCopyWithImpl<$Res>
    implements $UserLocationCopyWith<$Res> {
  _$UserLocationCopyWithImpl(this._self, this._then);

  final UserLocation _self;
  final $Res Function(UserLocation) _then;

/// Create a copy of UserLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lat = null,Object? lng = null,Object? label = null,Object? subtitle = freezed,Object? isPinnedToNust = null,Object? actualLat = freezed,Object? actualLng = freezed,}) {
  return _then(UserLocation(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,isPinnedToNust: null == isPinnedToNust ? _self.isPinnedToNust : isPinnedToNust // ignore: cast_nullable_to_non_nullable
as bool,actualLat: freezed == actualLat ? _self.actualLat : actualLat // ignore: cast_nullable_to_non_nullable
as double?,actualLng: freezed == actualLng ? _self.actualLng : actualLng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserLocation].
extension UserLocationPatterns on UserLocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserLocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserLocation value)  $default,){
final _that = this;
switch (_that) {
case _UserLocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserLocation value)?  $default,){
final _that = this;
switch (_that) {
case _UserLocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double lat,  double lng,  String label,  String? subtitle,  bool isPinnedToNust,  double? actualLat,  double? actualLng)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserLocation() when $default != null:
return $default(_that.lat,_that.lng,_that.label,_that.subtitle,_that.isPinnedToNust,_that.actualLat,_that.actualLng);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double lat,  double lng,  String label,  String? subtitle,  bool isPinnedToNust,  double? actualLat,  double? actualLng)  $default,) {final _that = this;
switch (_that) {
case _UserLocation():
return $default(_that.lat,_that.lng,_that.label,_that.subtitle,_that.isPinnedToNust,_that.actualLat,_that.actualLng);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double lat,  double lng,  String label,  String? subtitle,  bool isPinnedToNust,  double? actualLat,  double? actualLng)?  $default,) {final _that = this;
switch (_that) {
case _UserLocation() when $default != null:
return $default(_that.lat,_that.lng,_that.label,_that.subtitle,_that.isPinnedToNust,_that.actualLat,_that.actualLng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserLocation extends UserLocation {
  const _UserLocation({required this.lat, required this.lng, required this.label, this.subtitle, this.isPinnedToNust = false, this.actualLat, this.actualLng}): super._();
  factory _UserLocation.fromJson(Map<String, dynamic> json) => _$UserLocationFromJson(json);

@override final  double lat;
@override final  double lng;
@override final  String label;
@override final  String? subtitle;
@override@JsonKey() final  bool isPinnedToNust;
@override final  double? actualLat;
@override final  double? actualLng;

/// Create a copy of UserLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserLocationCopyWith<_UserLocation> get copyWith => __$UserLocationCopyWithImpl<_UserLocation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserLocationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserLocation&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.label, label) || other.label == label)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle)&&(identical(other.isPinnedToNust, isPinnedToNust) || other.isPinnedToNust == isPinnedToNust)&&(identical(other.actualLat, actualLat) || other.actualLat == actualLat)&&(identical(other.actualLng, actualLng) || other.actualLng == actualLng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lat,lng,label,subtitle,isPinnedToNust,actualLat,actualLng);
}

@override
String toString() {
    return 'UserLocation(lat: $lat, lng: $lng, label: $label, subtitle: $subtitle, isPinnedToNust: $isPinnedToNust, actualLat: $actualLat, actualLng: $actualLng)';
}


}

/// @nodoc
abstract mixin class _$UserLocationCopyWith<$Res> implements $UserLocationCopyWith<$Res> {
  factory _$UserLocationCopyWith(_UserLocation value, $Res Function(_UserLocation) _then) = __$UserLocationCopyWithImpl;
@override @useResult
$Res call({
 double lat, double lng, String label, String? subtitle, bool isPinnedToNust, double? actualLat, double? actualLng
});




}
/// @nodoc
class __$UserLocationCopyWithImpl<$Res>
    implements _$UserLocationCopyWith<$Res> {
  __$UserLocationCopyWithImpl(this._self, this._then);

  final _UserLocation _self;
  final $Res Function(_UserLocation) _then;

/// Create a copy of UserLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lat = null,Object? lng = null,Object? label = null,Object? subtitle = freezed,Object? isPinnedToNust = null,Object? actualLat = freezed,Object? actualLng = freezed,}) {
  return _then(_UserLocation(
lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,isPinnedToNust: null == isPinnedToNust ? _self.isPinnedToNust : isPinnedToNust // ignore: cast_nullable_to_non_nullable
as bool,actualLat: freezed == actualLat ? _self.actualLat : actualLat // ignore: cast_nullable_to_non_nullable
as double?,actualLng: freezed == actualLng ? _self.actualLng : actualLng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on

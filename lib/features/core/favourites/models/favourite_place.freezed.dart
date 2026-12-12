// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favourite_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FavouritePlace {

 String get placeId; String get name; StudyPlaceCategory get category; String get address; double get lat; double get lng; double? get googleRating; String? get photoName; String? get googleMapsUri; DateTime get savedAt;
/// Create a copy of FavouritePlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavouritePlaceCopyWith<FavouritePlace> get copyWith => _$FavouritePlaceCopyWithImpl<FavouritePlace>(this as FavouritePlace, _$identity);

  /// Serializes this FavouritePlace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FavouritePlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FavouritePlace&&(identical(other.placeId, _this.placeId) || other.placeId == _this.placeId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.googleRating, _this.googleRating) || other.googleRating == _this.googleRating)&&(identical(other.photoName, _this.photoName) || other.photoName == _this.photoName)&&(identical(other.googleMapsUri, _this.googleMapsUri) || other.googleMapsUri == _this.googleMapsUri)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FavouritePlace;
  return Object.hash(runtimeType,_this.placeId,_this.name,_this.category,_this.address,_this.lat,_this.lng,_this.googleRating,_this.photoName,_this.googleMapsUri,_this.savedAt);
}

@override
String toString() {
  final _this = this as FavouritePlace;
  return 'FavouritePlace(placeId: ${_this.placeId}, name: ${_this.name}, category: ${_this.category}, address: ${_this.address}, lat: ${_this.lat}, lng: ${_this.lng}, googleRating: ${_this.googleRating}, photoName: ${_this.photoName}, googleMapsUri: ${_this.googleMapsUri}, savedAt: ${_this.savedAt})';
}


}

/// @nodoc
abstract mixin class $FavouritePlaceCopyWith<$Res>  {
  factory $FavouritePlaceCopyWith(FavouritePlace value, $Res Function(FavouritePlace) _then) = _$FavouritePlaceCopyWithImpl;
@useResult
$Res call({
 String placeId, String name, StudyPlaceCategory category, String address, double lat, double lng, double? googleRating, String? photoName, String? googleMapsUri, DateTime savedAt
});




}
/// @nodoc
class _$FavouritePlaceCopyWithImpl<$Res>
    implements $FavouritePlaceCopyWith<$Res> {
  _$FavouritePlaceCopyWithImpl(this._self, this._then);

  final FavouritePlace _self;
  final $Res Function(FavouritePlace) _then;

/// Create a copy of FavouritePlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? placeId = null,Object? name = null,Object? category = null,Object? address = null,Object? lat = null,Object? lng = null,Object? googleRating = freezed,Object? photoName = freezed,Object? googleMapsUri = freezed,Object? savedAt = null,}) {
  return _then(FavouritePlace(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as StudyPlaceCategory,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,googleRating: freezed == googleRating ? _self.googleRating : googleRating // ignore: cast_nullable_to_non_nullable
as double?,photoName: freezed == photoName ? _self.photoName : photoName // ignore: cast_nullable_to_non_nullable
as String?,googleMapsUri: freezed == googleMapsUri ? _self.googleMapsUri : googleMapsUri // ignore: cast_nullable_to_non_nullable
as String?,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FavouritePlace].
extension FavouritePlacePatterns on FavouritePlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FavouritePlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FavouritePlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FavouritePlace value)  $default,){
final _that = this;
switch (_that) {
case _FavouritePlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FavouritePlace value)?  $default,){
final _that = this;
switch (_that) {
case _FavouritePlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String placeId,  String name,  StudyPlaceCategory category,  String address,  double lat,  double lng,  double? googleRating,  String? photoName,  String? googleMapsUri,  DateTime savedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FavouritePlace() when $default != null:
return $default(_that.placeId,_that.name,_that.category,_that.address,_that.lat,_that.lng,_that.googleRating,_that.photoName,_that.googleMapsUri,_that.savedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String placeId,  String name,  StudyPlaceCategory category,  String address,  double lat,  double lng,  double? googleRating,  String? photoName,  String? googleMapsUri,  DateTime savedAt)  $default,) {final _that = this;
switch (_that) {
case _FavouritePlace():
return $default(_that.placeId,_that.name,_that.category,_that.address,_that.lat,_that.lng,_that.googleRating,_that.photoName,_that.googleMapsUri,_that.savedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String placeId,  String name,  StudyPlaceCategory category,  String address,  double lat,  double lng,  double? googleRating,  String? photoName,  String? googleMapsUri,  DateTime savedAt)?  $default,) {final _that = this;
switch (_that) {
case _FavouritePlace() when $default != null:
return $default(_that.placeId,_that.name,_that.category,_that.address,_that.lat,_that.lng,_that.googleRating,_that.photoName,_that.googleMapsUri,_that.savedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FavouritePlace extends FavouritePlace {
  const _FavouritePlace({required this.placeId, required this.name, required this.category, required this.address, required this.lat, required this.lng, this.googleRating, this.photoName, this.googleMapsUri, required this.savedAt}): super._();
  factory _FavouritePlace.fromJson(Map<String, dynamic> json) => _$FavouritePlaceFromJson(json);

@override final  String placeId;
@override final  String name;
@override final  StudyPlaceCategory category;
@override final  String address;
@override final  double lat;
@override final  double lng;
@override final  double? googleRating;
@override final  String? photoName;
@override final  String? googleMapsUri;
@override final  DateTime savedAt;

/// Create a copy of FavouritePlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavouritePlaceCopyWith<_FavouritePlace> get copyWith => __$FavouritePlaceCopyWithImpl<_FavouritePlace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FavouritePlaceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FavouritePlace&&(identical(other.placeId, placeId) || other.placeId == placeId)&&(identical(other.name, name) || other.name == name)&&(identical(other.category, category) || other.category == category)&&(identical(other.address, address) || other.address == address)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.googleRating, googleRating) || other.googleRating == googleRating)&&(identical(other.photoName, photoName) || other.photoName == photoName)&&(identical(other.googleMapsUri, googleMapsUri) || other.googleMapsUri == googleMapsUri)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,placeId,name,category,address,lat,lng,googleRating,photoName,googleMapsUri,savedAt);
}

@override
String toString() {
    return 'FavouritePlace(placeId: $placeId, name: $name, category: $category, address: $address, lat: $lat, lng: $lng, googleRating: $googleRating, photoName: $photoName, googleMapsUri: $googleMapsUri, savedAt: $savedAt)';
}


}

/// @nodoc
abstract mixin class _$FavouritePlaceCopyWith<$Res> implements $FavouritePlaceCopyWith<$Res> {
  factory _$FavouritePlaceCopyWith(_FavouritePlace value, $Res Function(_FavouritePlace) _then) = __$FavouritePlaceCopyWithImpl;
@override @useResult
$Res call({
 String placeId, String name, StudyPlaceCategory category, String address, double lat, double lng, double? googleRating, String? photoName, String? googleMapsUri, DateTime savedAt
});




}
/// @nodoc
class __$FavouritePlaceCopyWithImpl<$Res>
    implements _$FavouritePlaceCopyWith<$Res> {
  __$FavouritePlaceCopyWithImpl(this._self, this._then);

  final _FavouritePlace _self;
  final $Res Function(_FavouritePlace) _then;

/// Create a copy of FavouritePlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? placeId = null,Object? name = null,Object? category = null,Object? address = null,Object? lat = null,Object? lng = null,Object? googleRating = freezed,Object? photoName = freezed,Object? googleMapsUri = freezed,Object? savedAt = null,}) {
  return _then(_FavouritePlace(
placeId: null == placeId ? _self.placeId : placeId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as StudyPlaceCategory,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,googleRating: freezed == googleRating ? _self.googleRating : googleRating // ignore: cast_nullable_to_non_nullable
as double?,photoName: freezed == photoName ? _self.photoName : photoName // ignore: cast_nullable_to_non_nullable
as String?,googleMapsUri: freezed == googleMapsUri ? _self.googleMapsUri : googleMapsUri // ignore: cast_nullable_to_non_nullable
as String?,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on

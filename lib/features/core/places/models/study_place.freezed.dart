// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'study_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudyPlace {

 String get id; String get name; String get address; StudyPlaceCategory get category; double get lat; double get lng; double get distanceMeters; double? get googleRating; int? get googleRatingCount; bool? get isOpenNow; List<String> get weekdayHours; String? get photoName; String? get websiteUri; String? get phoneNumber; String? get googleMapsUri;
/// Create a copy of StudyPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StudyPlaceCopyWith<StudyPlace> get copyWith => _$StudyPlaceCopyWithImpl<StudyPlace>(this as StudyPlace, _$identity);

  /// Serializes this StudyPlace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StudyPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StudyPlace&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.googleRating, _this.googleRating) || other.googleRating == _this.googleRating)&&(identical(other.googleRatingCount, _this.googleRatingCount) || other.googleRatingCount == _this.googleRatingCount)&&(identical(other.isOpenNow, _this.isOpenNow) || other.isOpenNow == _this.isOpenNow)&&const DeepCollectionEquality().equals(other.weekdayHours, _this.weekdayHours)&&(identical(other.photoName, _this.photoName) || other.photoName == _this.photoName)&&(identical(other.websiteUri, _this.websiteUri) || other.websiteUri == _this.websiteUri)&&(identical(other.phoneNumber, _this.phoneNumber) || other.phoneNumber == _this.phoneNumber)&&(identical(other.googleMapsUri, _this.googleMapsUri) || other.googleMapsUri == _this.googleMapsUri));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StudyPlace;
  return Object.hash(runtimeType,_this.id,_this.name,_this.address,_this.category,_this.lat,_this.lng,_this.distanceMeters,_this.googleRating,_this.googleRatingCount,_this.isOpenNow,const DeepCollectionEquality().hash(_this.weekdayHours),_this.photoName,_this.websiteUri,_this.phoneNumber,_this.googleMapsUri);
}

@override
String toString() {
  final _this = this as StudyPlace;
  return 'StudyPlace(id: ${_this.id}, name: ${_this.name}, address: ${_this.address}, category: ${_this.category}, lat: ${_this.lat}, lng: ${_this.lng}, distanceMeters: ${_this.distanceMeters}, googleRating: ${_this.googleRating}, googleRatingCount: ${_this.googleRatingCount}, isOpenNow: ${_this.isOpenNow}, weekdayHours: ${_this.weekdayHours}, photoName: ${_this.photoName}, websiteUri: ${_this.websiteUri}, phoneNumber: ${_this.phoneNumber}, googleMapsUri: ${_this.googleMapsUri})';
}


}

/// @nodoc
abstract mixin class $StudyPlaceCopyWith<$Res>  {
  factory $StudyPlaceCopyWith(StudyPlace value, $Res Function(StudyPlace) _then) = _$StudyPlaceCopyWithImpl;
@useResult
$Res call({
 String id, String name, String address, StudyPlaceCategory category, double lat, double lng, double distanceMeters, double? googleRating, int? googleRatingCount, bool? isOpenNow, List<String> weekdayHours, String? photoName, String? websiteUri, String? phoneNumber, String? googleMapsUri
});




}
/// @nodoc
class _$StudyPlaceCopyWithImpl<$Res>
    implements $StudyPlaceCopyWith<$Res> {
  _$StudyPlaceCopyWithImpl(this._self, this._then);

  final StudyPlace _self;
  final $Res Function(StudyPlace) _then;

/// Create a copy of StudyPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? address = null,Object? category = null,Object? lat = null,Object? lng = null,Object? distanceMeters = null,Object? googleRating = freezed,Object? googleRatingCount = freezed,Object? isOpenNow = freezed,Object? weekdayHours = null,Object? photoName = freezed,Object? websiteUri = freezed,Object? phoneNumber = freezed,Object? googleMapsUri = freezed,}) {
  return _then(StudyPlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as StudyPlaceCategory,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,googleRating: freezed == googleRating ? _self.googleRating : googleRating // ignore: cast_nullable_to_non_nullable
as double?,googleRatingCount: freezed == googleRatingCount ? _self.googleRatingCount : googleRatingCount // ignore: cast_nullable_to_non_nullable
as int?,isOpenNow: freezed == isOpenNow ? _self.isOpenNow : isOpenNow // ignore: cast_nullable_to_non_nullable
as bool?,weekdayHours: null == weekdayHours ? _self.weekdayHours : weekdayHours // ignore: cast_nullable_to_non_nullable
as List<String>,photoName: freezed == photoName ? _self.photoName : photoName // ignore: cast_nullable_to_non_nullable
as String?,websiteUri: freezed == websiteUri ? _self.websiteUri : websiteUri // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,googleMapsUri: freezed == googleMapsUri ? _self.googleMapsUri : googleMapsUri // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StudyPlace].
extension StudyPlacePatterns on StudyPlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StudyPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StudyPlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StudyPlace value)  $default,){
final _that = this;
switch (_that) {
case _StudyPlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StudyPlace value)?  $default,){
final _that = this;
switch (_that) {
case _StudyPlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String address,  StudyPlaceCategory category,  double lat,  double lng,  double distanceMeters,  double? googleRating,  int? googleRatingCount,  bool? isOpenNow,  List<String> weekdayHours,  String? photoName,  String? websiteUri,  String? phoneNumber,  String? googleMapsUri)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StudyPlace() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.category,_that.lat,_that.lng,_that.distanceMeters,_that.googleRating,_that.googleRatingCount,_that.isOpenNow,_that.weekdayHours,_that.photoName,_that.websiteUri,_that.phoneNumber,_that.googleMapsUri);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String address,  StudyPlaceCategory category,  double lat,  double lng,  double distanceMeters,  double? googleRating,  int? googleRatingCount,  bool? isOpenNow,  List<String> weekdayHours,  String? photoName,  String? websiteUri,  String? phoneNumber,  String? googleMapsUri)  $default,) {final _that = this;
switch (_that) {
case _StudyPlace():
return $default(_that.id,_that.name,_that.address,_that.category,_that.lat,_that.lng,_that.distanceMeters,_that.googleRating,_that.googleRatingCount,_that.isOpenNow,_that.weekdayHours,_that.photoName,_that.websiteUri,_that.phoneNumber,_that.googleMapsUri);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String address,  StudyPlaceCategory category,  double lat,  double lng,  double distanceMeters,  double? googleRating,  int? googleRatingCount,  bool? isOpenNow,  List<String> weekdayHours,  String? photoName,  String? websiteUri,  String? phoneNumber,  String? googleMapsUri)?  $default,) {final _that = this;
switch (_that) {
case _StudyPlace() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.category,_that.lat,_that.lng,_that.distanceMeters,_that.googleRating,_that.googleRatingCount,_that.isOpenNow,_that.weekdayHours,_that.photoName,_that.websiteUri,_that.phoneNumber,_that.googleMapsUri);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StudyPlace extends StudyPlace {
  const _StudyPlace({required this.id, required this.name, required this.address, required this.category, required this.lat, required this.lng, this.distanceMeters = 0.0, this.googleRating, this.googleRatingCount, this.isOpenNow,  List<String> weekdayHours = const <String>[], this.photoName, this.websiteUri, this.phoneNumber, this.googleMapsUri}): _weekdayHours = weekdayHours,super._();
  factory _StudyPlace.fromJson(Map<String, dynamic> json) => _$StudyPlaceFromJson(json);

@override final  String id;
@override final  String name;
@override final  String address;
@override final  StudyPlaceCategory category;
@override final  double lat;
@override final  double lng;
@override@JsonKey() final  double distanceMeters;
@override final  double? googleRating;
@override final  int? googleRatingCount;
@override final  bool? isOpenNow;
 final  List<String> _weekdayHours;
@override@JsonKey() List<String> get weekdayHours {
  if (_weekdayHours is EqualUnmodifiableListView) return _weekdayHours;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdayHours);
}

@override final  String? photoName;
@override final  String? websiteUri;
@override final  String? phoneNumber;
@override final  String? googleMapsUri;

/// Create a copy of StudyPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StudyPlaceCopyWith<_StudyPlace> get copyWith => __$StudyPlaceCopyWithImpl<_StudyPlace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StudyPlaceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StudyPlace&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.category, category) || other.category == category)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.googleRating, googleRating) || other.googleRating == googleRating)&&(identical(other.googleRatingCount, googleRatingCount) || other.googleRatingCount == googleRatingCount)&&(identical(other.isOpenNow, isOpenNow) || other.isOpenNow == isOpenNow)&&const DeepCollectionEquality().equals(other.weekdayHours, _weekdayHours)&&(identical(other.photoName, photoName) || other.photoName == photoName)&&(identical(other.websiteUri, websiteUri) || other.websiteUri == websiteUri)&&(identical(other.phoneNumber, phoneNumber) || other.phoneNumber == phoneNumber)&&(identical(other.googleMapsUri, googleMapsUri) || other.googleMapsUri == googleMapsUri));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,address,category,lat,lng,distanceMeters,googleRating,googleRatingCount,isOpenNow,const DeepCollectionEquality().hash(_weekdayHours),photoName,websiteUri,phoneNumber,googleMapsUri);
}

@override
String toString() {
    return 'StudyPlace(id: $id, name: $name, address: $address, category: $category, lat: $lat, lng: $lng, distanceMeters: $distanceMeters, googleRating: $googleRating, googleRatingCount: $googleRatingCount, isOpenNow: $isOpenNow, weekdayHours: $weekdayHours, photoName: $photoName, websiteUri: $websiteUri, phoneNumber: $phoneNumber, googleMapsUri: $googleMapsUri)';
}


}

/// @nodoc
abstract mixin class _$StudyPlaceCopyWith<$Res> implements $StudyPlaceCopyWith<$Res> {
  factory _$StudyPlaceCopyWith(_StudyPlace value, $Res Function(_StudyPlace) _then) = __$StudyPlaceCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String address, StudyPlaceCategory category, double lat, double lng, double distanceMeters, double? googleRating, int? googleRatingCount, bool? isOpenNow, List<String> weekdayHours, String? photoName, String? websiteUri, String? phoneNumber, String? googleMapsUri
});




}
/// @nodoc
class __$StudyPlaceCopyWithImpl<$Res>
    implements _$StudyPlaceCopyWith<$Res> {
  __$StudyPlaceCopyWithImpl(this._self, this._then);

  final _StudyPlace _self;
  final $Res Function(_StudyPlace) _then;

/// Create a copy of StudyPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = null,Object? category = null,Object? lat = null,Object? lng = null,Object? distanceMeters = null,Object? googleRating = freezed,Object? googleRatingCount = freezed,Object? isOpenNow = freezed,Object? weekdayHours = null,Object? photoName = freezed,Object? websiteUri = freezed,Object? phoneNumber = freezed,Object? googleMapsUri = freezed,}) {
  return _then(_StudyPlace(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as StudyPlaceCategory,lat: null == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double,lng: null == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as double,googleRating: freezed == googleRating ? _self.googleRating : googleRating // ignore: cast_nullable_to_non_nullable
as double?,googleRatingCount: freezed == googleRatingCount ? _self.googleRatingCount : googleRatingCount // ignore: cast_nullable_to_non_nullable
as int?,isOpenNow: freezed == isOpenNow ? _self.isOpenNow : isOpenNow // ignore: cast_nullable_to_non_nullable
as bool?,weekdayHours: null == weekdayHours ? _self._weekdayHours : weekdayHours // ignore: cast_nullable_to_non_nullable
as List<String>,photoName: freezed == photoName ? _self.photoName : photoName // ignore: cast_nullable_to_non_nullable
as String?,websiteUri: freezed == websiteUri ? _self.websiteUri : websiteUri // ignore: cast_nullable_to_non_nullable
as String?,phoneNumber: freezed == phoneNumber ? _self.phoneNumber : phoneNumber // ignore: cast_nullable_to_non_nullable
as String?,googleMapsUri: freezed == googleMapsUri ? _self.googleMapsUri : googleMapsUri // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourite_place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FavouritePlace _$FavouritePlaceFromJson(Map<String, dynamic> json) =>
    _FavouritePlace(
      placeId: json['placeId'] as String,
      name: json['name'] as String,
      category: $enumDecode(_$StudyPlaceCategoryEnumMap, json['category']),
      address: json['address'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      googleRating: (json['googleRating'] as num?)?.toDouble(),
      photoName: json['photoName'] as String?,
      googleMapsUri: json['googleMapsUri'] as String?,
      savedAt: DateTime.parse(json['savedAt'] as String),
    );

Map<String, dynamic> _$FavouritePlaceToJson(_FavouritePlace instance) =>
    <String, dynamic>{
      'placeId': instance.placeId,
      'name': instance.name,
      'category': _$StudyPlaceCategoryEnumMap[instance.category]!,
      'address': instance.address,
      'lat': instance.lat,
      'lng': instance.lng,
      'googleRating': instance.googleRating,
      'photoName': instance.photoName,
      'googleMapsUri': instance.googleMapsUri,
      'savedAt': instance.savedAt.toIso8601String(),
    };

const _$StudyPlaceCategoryEnumMap = {
  StudyPlaceCategory.library: 'library',
  StudyPlaceCategory.studyCentre: 'studyCentre',
  StudyPlaceCategory.cafe: 'cafe',
};

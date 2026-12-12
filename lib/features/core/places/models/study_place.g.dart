// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StudyPlace _$StudyPlaceFromJson(Map<String, dynamic> json) => _StudyPlace(
  id: json['id'] as String,
  name: json['name'] as String,
  address: json['address'] as String,
  category: $enumDecode(_$StudyPlaceCategoryEnumMap, json['category']),
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  distanceMeters: (json['distanceMeters'] as num?)?.toDouble() ?? 0.0,
  googleRating: (json['googleRating'] as num?)?.toDouble(),
  googleRatingCount: (json['googleRatingCount'] as num?)?.toInt(),
  isOpenNow: json['isOpenNow'] as bool?,
  weekdayHours:
      (json['weekdayHours'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  photoName: json['photoName'] as String?,
  websiteUri: json['websiteUri'] as String?,
  phoneNumber: json['phoneNumber'] as String?,
  googleMapsUri: json['googleMapsUri'] as String?,
);

Map<String, dynamic> _$StudyPlaceToJson(_StudyPlace instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'category': _$StudyPlaceCategoryEnumMap[instance.category]!,
      'lat': instance.lat,
      'lng': instance.lng,
      'distanceMeters': instance.distanceMeters,
      'googleRating': instance.googleRating,
      'googleRatingCount': instance.googleRatingCount,
      'isOpenNow': instance.isOpenNow,
      'weekdayHours': instance.weekdayHours,
      'photoName': instance.photoName,
      'websiteUri': instance.websiteUri,
      'phoneNumber': instance.phoneNumber,
      'googleMapsUri': instance.googleMapsUri,
    };

const _$StudyPlaceCategoryEnumMap = {
  StudyPlaceCategory.library: 'library',
  StudyPlaceCategory.studyCentre: 'studyCentre',
  StudyPlaceCategory.cafe: 'cafe',
};

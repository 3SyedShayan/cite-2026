// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_location.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserLocation _$UserLocationFromJson(Map<String, dynamic> json) =>
    _UserLocation(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      label: json['label'] as String,
      subtitle: json['subtitle'] as String?,
      isPinnedToNust: json['isPinnedToNust'] as bool? ?? false,
      actualLat: (json['actualLat'] as num?)?.toDouble(),
      actualLng: (json['actualLng'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$UserLocationToJson(_UserLocation instance) =>
    <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
      'label': instance.label,
      'subtitle': instance.subtitle,
      'isPinnedToNust': instance.isPinnedToNust,
      'actualLat': instance.actualLat,
      'actualLng': instance.actualLng,
    };

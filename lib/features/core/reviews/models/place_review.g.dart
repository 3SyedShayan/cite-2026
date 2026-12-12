// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_review.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlaceReview _$PlaceReviewFromJson(Map<String, dynamic> json) => _PlaceReview(
  id: json['id'] as String,
  placeId: json['placeId'] as String,
  placeName: json['placeName'] as String,
  userId: json['userId'] as String,
  userName: json['userName'] as String,
  userPhotoUrl: json['userPhotoUrl'] as String?,
  rating: (json['rating'] as num).toInt(),
  comment: json['comment'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$PlaceReviewToJson(_PlaceReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'placeId': instance.placeId,
      'placeName': instance.placeName,
      'userId': instance.userId,
      'userName': instance.userName,
      'userPhotoUrl': instance.userPhotoUrl,
      'rating': instance.rating,
      'comment': instance.comment,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

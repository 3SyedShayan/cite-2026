import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:detox/features/core/places/models/study_place.dart';

part 'favourite_place.freezed.dart';
part 'favourite_place.g.dart';

@freezed
abstract class FavouritePlace with _$FavouritePlace {
  const FavouritePlace._();

  const factory FavouritePlace({
    required String placeId,
    required String name,
    required StudyPlaceCategory category,
    required String address,
    required double lat,
    required double lng,
    double? googleRating,
    String? photoName,
    String? googleMapsUri,
    required DateTime savedAt,
  }) = _FavouritePlace;

  factory FavouritePlace.fromStudyPlace(
    StudyPlace place, {
    DateTime? savedAt,
  }) {
    return FavouritePlace(
      placeId: place.id,
      name: place.name,
      category: place.category,
      address: place.address,
      lat: place.lat,
      lng: place.lng,
      googleRating: place.googleRating,
      photoName: place.photoName,
      googleMapsUri: place.googleMapsUri,
      savedAt: savedAt ?? DateTime.now(),
    );
  }

  StudyPlace toStudyPlace({required double distanceMeters}) {
    return StudyPlace(
      id: placeId,
      name: name,
      address: address,
      category: category,
      lat: lat,
      lng: lng,
      distanceMeters: distanceMeters,
      googleRating: googleRating,
      photoName: photoName,
      googleMapsUri: googleMapsUri,
    );
  }

  factory FavouritePlace.fromJson(Map<String, dynamic> json) =>
      _$FavouritePlaceFromJson(json);
}

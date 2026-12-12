import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_review.freezed.dart';
part 'place_review.g.dart';

@freezed
abstract class PlaceReview with _$PlaceReview {
  const PlaceReview._();

  const factory PlaceReview({
    required String id,
    required String placeId,
    required String placeName,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required int rating,
    required String comment,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _PlaceReview;

  static String docId(String placeId, String userId) => '${placeId}_$userId';

  factory PlaceReview.fromJson(Map<String, dynamic> json) =>
      _$PlaceReviewFromJson(json);
}

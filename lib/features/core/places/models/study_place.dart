import 'package:freezed_annotation/freezed_annotation.dart';

part 'study_place.freezed.dart';
part 'study_place.g.dart';

enum StudyPlaceCategory {
  library,
  studyCentre,
  cafe;

  String get label => switch (this) {
    StudyPlaceCategory.library => 'Library',
    StudyPlaceCategory.studyCentre => 'Study Centre',
    StudyPlaceCategory.cafe => 'Café',
  };

  String get pluralLabel => switch (this) {
    StudyPlaceCategory.library => 'Libraries',
    StudyPlaceCategory.studyCentre => 'Study Centres',
    StudyPlaceCategory.cafe => 'Cafés',
  };

  String get shortLabel => switch (this) {
    StudyPlaceCategory.library => 'Library',
    StudyPlaceCategory.studyCentre => 'Study',
    StudyPlaceCategory.cafe => 'Café',
  };
}

@freezed
abstract class StudyPlace with _$StudyPlace {
  const StudyPlace._();

  const factory StudyPlace({
    required String id,
    required String name,
    required String address,
    required StudyPlaceCategory category,
    required double lat,
    required double lng,
    @Default(0.0) double distanceMeters,
    double? googleRating,
    int? googleRatingCount,
    bool? isOpenNow,
    @Default(<String>[]) List<String> weekdayHours,
    String? photoName,
    String? websiteUri,
    String? phoneNumber,
    String? googleMapsUri,
  }) = _StudyPlace;

  factory StudyPlace.fromJson(Map<String, dynamic> json) =>
      _$StudyPlaceFromJson(json);
}

import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/places/domain/place_category_classifier.dart';
import 'package:detox/features/core/places/models/study_place.dart';

void main() {
  group('PlaceCategoryClassifier', () {
    test('classifies libraries by primaryType, types, or name', () {
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'library',
          displayName: 'NUST Central Library',
        ),
        StudyPlaceCategory.library,
      );
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'book_store',
          types: ['book_store'],
          displayName: 'Saeed Book Bank',
        ),
        StudyPlaceCategory.library,
      );
    });

    test('classifies study centres, university buildings, and coworking spaces', () {
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'university',
          displayName: 'SEECS Seminar Hall',
        ),
        StudyPlaceCategory.studyCentre,
      );
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'point_of_interest',
          displayName: 'Kickstart Coworking Hub',
        ),
        StudyPlaceCategory.studyCentre,
      );
    });

    test('classifies cafes and coffee shops', () {
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'cafe',
          displayName: 'Concordia 1 Cafe',
        ),
        StudyPlaceCategory.cafe,
      );
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'restaurant',
          displayName: 'Gloria Jeans Coffee',
        ),
        StudyPlaceCategory.cafe,
      );
    });

    test('excludes bars and nightlife venues', () {
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'bar',
          types: ['bar', 'night_club'],
          displayName: 'Midnight Lounge',
        ),
        isNull,
      );
      expect(
        PlaceCategoryClassifier.classify(
          primaryType: 'liquor_store',
          displayName: 'Corner Store',
        ),
        isNull,
      );
    });
  });
}

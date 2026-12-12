import 'package:detox/features/core/places/models/study_place.dart';

/// Classifies Google Places results into study-friendly categories while
/// filtering out nightlife or alcohol-focused venues.
class PlaceCategoryClassifier {
  const PlaceCategoryClassifier._();

  static const Set<String> _excludedPrimaryTypes = {
    'bar',
    'night_club',
    'liquor_store',
    'casino',
    'pub',
    'wine_bar',
  };

  static const Set<String> _studyCentreTypes = {
    'university',
    'school',
    'secondary_school',
    'coworking_space',
    'community_center',
  };

  static const Set<String> _cafeTypes = {
    'cafe',
    'coffee_shop',
    'tea_house',
    'bakery',
  };

  static const List<String> _libraryKeywords = [
    'library',
    'reading room',
    'archive',
  ];

  static const List<String> _studyCentreKeywords = [
    'study',
    'cowork',
    'co-work',
    'academy',
    'institute',
    'learning',
    'campus',
    'seecs',
    'smme',
    's3h',
    'scme',
    'nbs',
    'nice',
    'cips',
    'hub',
    'centre',
    'center',
  ];

  static const List<String> _cafeKeywords = [
    'cafe',
    'café',
    'coffee',
    'tea',
    'roast',
    'espresso',
    'concordia',
    'c1',
    'c2',
  ];

  static StudyPlaceCategory? classify({
    String? primaryType,
    List<String> types = const [],
    String displayName = '',
  }) {
    final normalizedPrimary = primaryType?.toLowerCase().trim();
    final normalizedTypes = types.map((t) => t.toLowerCase().trim()).toSet();
    final normalizedName = displayName.toLowerCase();

    final isExplicitLibraryOrAcademic = normalizedPrimary == 'library' ||
        normalizedTypes.contains('library') ||
        normalizedTypes.contains('university') ||
        _containsAny(normalizedName, _libraryKeywords);

    if (!isExplicitLibraryOrAcademic &&
        (_excludedPrimaryTypes.contains(normalizedPrimary) ||
            normalizedTypes.any(_excludedPrimaryTypes.contains))) {
      return null;
    }

    if (normalizedPrimary == 'library' ||
        normalizedTypes.contains('library') ||
        _containsAny(normalizedName, _libraryKeywords) ||
        (normalizedTypes.contains('book_store') &&
            normalizedName.contains('book'))) {
      return StudyPlaceCategory.library;
    }

    if (_studyCentreTypes.contains(normalizedPrimary) ||
        normalizedTypes.any(_studyCentreTypes.contains) ||
        _containsAny(normalizedName, _studyCentreKeywords)) {
      return StudyPlaceCategory.studyCentre;
    }

    if (_cafeTypes.contains(normalizedPrimary) ||
        normalizedTypes.any(_cafeTypes.contains) ||
        _containsAny(normalizedName, _cafeKeywords)) {
      return StudyPlaceCategory.cafe;
    }

    return null;
  }

  static bool _containsAny(String haystack, List<String> needles) {
    for (final needle in needles) {
      if (haystack.contains(needle)) return true;
    }
    return false;
  }
}

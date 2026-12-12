part of 'places_repo.dart';

class _PlacesParser {
  static List<StudyPlace> parseAndRank({
    required List<Map<String, dynamic>> rawPlaces,
    required double originLat,
    required double originLng,
  }) {
    final byId = <String, StudyPlace>{};

    for (final raw in rawPlaces) {
      final parsed = _parseOne(raw, originLat: originLat, originLng: originLng);
      if (parsed == null) continue;
      byId.putIfAbsent(parsed.id, () => parsed);
    }

    final list = byId.values.toList()
      ..sort((a, b) {
        final cmp = a.distanceMeters.compareTo(b.distanceMeters);
        return cmp != 0 ? cmp : a.name.compareTo(b.name);
      });
    return list;
  }

  static StudyPlace? _parseOne(
    Map<String, dynamic> raw, {
    required double originLat,
    required double originLng,
  }) {
    final id = raw['id']?.toString().trim();
    if (id == null || id.isEmpty) return null;

    final displayNameMap = raw['displayName'];
    final name = displayNameMap is Map
        ? displayNameMap['text']?.toString().trim()
        : null;
    if (name == null || name.isEmpty) return null;

    final locationMap = raw['location'];
    if (locationMap is! Map) return null;
    final lat = (locationMap['latitude'] as num?)?.toDouble();
    final lng = (locationMap['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;

    final primaryType = raw['primaryType']?.toString();
    final rawTypes = raw['types'];
    final types = rawTypes is List
        ? rawTypes.map((e) => e.toString()).toList()
        : const <String>[];

    final category = PlaceCategoryClassifier.classify(
      primaryType: primaryType,
      types: types,
      displayName: name,
    );
    if (category == null) return null;

    final address =
        raw['shortFormattedAddress']?.toString().trim() ??
        raw['formattedAddress']?.toString().trim() ??
        'Sector H-12, Islamabad';

    final openingMap = raw['regularOpeningHours'];
    final isOpenNow = openingMap is Map
        ? openingMap['openNow'] as bool?
        : null;
    final weekdayDescriptions = openingMap is Map &&
            openingMap['weekdayDescriptions'] is List
        ? (openingMap['weekdayDescriptions'] as List)
            .map((e) => e.toString())
            .toList()
        : const <String>[];

    String? photoName;
    final photos = raw['photos'];
    if (photos is List && photos.isNotEmpty) {
      final firstPhoto = photos.first;
      if (firstPhoto is Map) {
        photoName = firstPhoto['name']?.toString();
      }
    }

    final distanceMeters = DistanceCalculator.metersBetween(
      originLat,
      originLng,
      lat,
      lng,
    );

    return StudyPlace(
      id: id,
      name: name,
      address: address,
      category: category,
      lat: lat,
      lng: lng,
      distanceMeters: distanceMeters,
      googleRating: (raw['rating'] as num?)?.toDouble(),
      googleRatingCount: (raw['userRatingCount'] as num?)?.toInt(),
      isOpenNow: isOpenNow,
      weekdayHours: weekdayDescriptions,
      photoName: photoName,
      websiteUri: raw['websiteUri']?.toString(),
      phoneNumber: raw['nationalPhoneNumber']?.toString(),
      googleMapsUri: raw['googleMapsUri']?.toString(),
    );
  }
}

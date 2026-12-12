part of 'places_repo.dart';

class _PlacesApiClient extends BaseApi {
  _PlacesApiClient() : super('https://places.googleapis.com');
}

class _PlacesDataProvider {
  static final _PlacesApiClient _client = _PlacesApiClient();

  static const String _fieldMask =
      'places.id,'
      'places.displayName,'
      'places.formattedAddress,'
      'places.shortFormattedAddress,'
      'places.location,'
      'places.types,'
      'places.primaryType,'
      'places.rating,'
      'places.userRatingCount,'
      'places.regularOpeningHours.openNow,'
      'places.regularOpeningHours.weekdayDescriptions,'
      'places.photos,'
      'places.websiteUri,'
      'places.nationalPhoneNumber,'
      'places.googleMapsUri';

  static List<String> includedTypesFor(StudyPlaceCategory? category) =>
      switch (category) {
        null => const [
          'library',
          'university',
          'cafe',
          'coffee_shop',
          'book_store',
        ],
        StudyPlaceCategory.library => const ['library', 'book_store'],
        StudyPlaceCategory.studyCentre => const [
          'university',
          'community_center',
        ],
        StudyPlaceCategory.cafe => const ['cafe', 'coffee_shop', 'tea_house'],
      };

  static String? supplementalTextQueryFor(StudyPlaceCategory? category) =>
      switch (category) {
        null => 'study centre coworking library',
        StudyPlaceCategory.library => 'library reading room',
        StudyPlaceCategory.studyCentre => 'study centre coworking space study hall',
        StudyPlaceCategory.cafe => null,
      };

  static Future<List<Map<String, dynamic>>> searchNearby({
    required double lat,
    required double lng,
    required double radiusMeters,
    StudyPlaceCategory? category,
  }) async {
    return _executePost(
      '/v1/places:searchNearby',
      body: {
        'includedTypes': includedTypesFor(category),
        'maxResultCount': 20,
        'rankPreference': 'DISTANCE',
        'locationRestriction': {
          'circle': {
            'center': {'latitude': lat, 'longitude': lng},
            'radius': radiusMeters,
          },
        },
      },
    );
  }

  static Future<List<Map<String, dynamic>>> searchText({
    required String query,
    required double lat,
    required double lng,
    required double radiusMeters,
  }) async {
    return _executePost(
      '/v1/places:searchText',
      body: {
        'textQuery': query,
        'maxResultCount': 20,
        'locationBias': {
          'circle': {
            'center': {'latitude': lat, 'longitude': lng},
            'radius': radiusMeters,
          },
        },
      },
    );
  }

  static Future<List<Map<String, dynamic>>> _executePost(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _client.post(
        path,
        headers: {
          'X-Goog-Api-Key': PlacesApiConfig.apiKey,
          'X-Goog-FieldMask': _fieldMask,
        },
        body: body,
        timeout: const Duration(seconds: 20),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpFault.fromResponse(response, StackTrace.current);
      }

      if (response.body.isEmpty) return const [];
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return const [];

      final places = decoded['places'];
      if (places is! List) return const [];

      return places.whereType<Map<String, dynamic>>().toList();
    } on SocketException catch (_, st) {
      throw NetworkFault(
        'No internet connection. Please check your network and try again.',
        st,
      );
    } on TimeoutException catch (_, st) {
      throw NetworkFault(
        'Request timed out while loading study spots. Please try again.',
        st,
      );
    } on http.ClientException catch (e, st) {
      throw HttpFault.fromClientException(e, st);
    } catch (e, st) {
      if (e is Fault) rethrow;
      throw UnknownFault('Failed to fetch study places: $e', st);
    }
  }
}

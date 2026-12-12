import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:detox/features/core/places/domain/distance_calculator.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/domain/place_category_classifier.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/services/cache/cache_service.dart';
import 'package:detox/services/cache/ttl_cache.dart';
import 'package:detox/services/connectivity/connectivity_service.dart';
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/firebase/performance.dart';
import 'package:detox/services/http/api.dart';
import 'package:detox/services/logging/app_log.dart';

part 'places_data_provider.dart';
part 'places_parser.dart';

typedef PlacesFetchResult = ({List<StudyPlace> places, bool isFromCache});

/// Tier A repository coordinating Google Places API (New), TTL cache, and
/// offline SharedPreferences snapshot fallback.
class PlacesRepo {
  static PlacesRepo _instance = PlacesRepo._();
  final bool _isTest;

  PlacesRepo._() : _isTest = false {
    if (!_purgeRegistered) {
      _purgeRegistered = true;
      CacheService.registerPurgeHandler(_clearDiskCache);
    }
  }

  @visibleForTesting
  PlacesRepo.test() : _isTest = true;

  static PlacesRepo get ins => _instance;

  @visibleForTesting
  static set ins(PlacesRepo repo) => _instance = repo;

  static bool _purgeRegistered = false;
  static const String _diskCachePrefix = 'sp_cached_nearby_places_v1';

  final TtlCache<String, List<StudyPlace>> _nearbyCache = TtlCache(
    defaultTtl: const Duration(minutes: 10),
  );

  static String _diskCacheKeyFor(StudyPlaceCategory? category) =>
      '${_diskCachePrefix}_${category?.name ?? 'all'}';

  static Future<void> _clearDiskCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs
          .getKeys()
          .where((k) => k.startsWith(_diskCachePrefix))
          .toList();
      for (final key in keys) {
        await prefs.remove(key);
      }
    } catch (_) {}
  }

  Future<PlacesFetchResult> fetchNearbyStudyPlaces({
    required double lat,
    required double lng,
    StudyPlaceCategory? category,
    double radiusMeters = NustLocationConfig.defaultSearchRadiusMeters,
    bool forceRefresh = false,
  }) async {
    if (_isTest) return (places: const <StudyPlace>[], isFromCache: false);

    final categoryKey = category?.name ?? 'all';

    return AppPerformance.trace<PlacesFetchResult>(
      name: 'places_fetch_nearby_duration',
      attributes: {
        'radius_m': '${radiusMeters.round()}',
        'force_refresh': '$forceRefresh',
        'category': categoryKey,
      },
      action: (trace) async {
        final cacheKey =
            '${lat.toStringAsFixed(4)}_${lng.toStringAsFixed(4)}_${radiusMeters.round()}_$categoryKey';

        if (!forceRefresh) {
          final memHit = _nearbyCache.get(cacheKey);
          if (memHit != null) {
            trace?.setMetric('cache_hit', 1);
            trace?.setMetric('item_count', memHit.length);
            return (places: memHit, isFromCache: true);
          }
        }

        final isOnline = await ConnectivityService.ins.hasInternetConnection();
        if (!isOnline) {
          if (!forceRefresh) {
            final diskCached = await _readDiskCache(
              lat: lat,
              lng: lng,
              category: category,
            );
            if (diskCached.isNotEmpty) {
              trace?.setMetric('offline_cache_hit', 1);
              trace?.setMetric('item_count', diskCached.length);
              return (places: diskCached, isFromCache: true);
            }
          }
          throw NetworkFault(
            forceRefresh
                ? 'You appear to be offline. Connect to the internet to refresh nearby study spots.'
                : 'You appear to be offline. Connect to the internet to load nearby study spots.',
            StackTrace.current,
          );
        }

        if (!PlacesApiConfig.hasApiKey) {
          final diskCached = await _readDiskCache(
            lat: lat,
            lng: lng,
            category: category,
          );
          if (diskCached.isNotEmpty) {
            return (places: diskCached, isFromCache: true);
          }
          throw CustomFault(
            'Google Maps API key is not configured. Launch the app with --dart-define-from-file=.env.local.json.',
            StackTrace.current,
          );
        }

        try {
          final nearbyFuture = _PlacesDataProvider.searchNearby(
            lat: lat,
            lng: lng,
            radiusMeters: radiusMeters,
            category: category,
          );
          final textQuery = _PlacesDataProvider.supplementalTextQueryFor(
            category,
          );
          final Future<List<Map<String, dynamic>>> textFuture = textQuery != null
              ? _PlacesDataProvider.searchText(
                  query: textQuery,
                  lat: lat,
                  lng: lng,
                  radiusMeters: radiusMeters,
                ).catchError((Object e) {
                  'Supplemental study centre search skipped: $e'.appLog(
                    tag: 'PLACES',
                    level: AppLogLevel.warning,
                  );
                  return <Map<String, dynamic>>[];
                })
              : Future<List<Map<String, dynamic>>>.value(const []);

          final results = await Future.wait([nearbyFuture, textFuture]);
          final mergedRaw = <Map<String, dynamic>>[
            ...results[0],
            ...results[1],
          ];

          var parsed = _PlacesParser.parseAndRank(
            rawPlaces: mergedRaw,
            originLat: lat,
            originLng: lng,
          );
          if (category != null) {
            parsed = parsed.where((p) => p.category == category).toList();
          }

          _nearbyCache.set(cacheKey, parsed);
          await _writeDiskCache(parsed, category: category);

          trace?.setMetric('item_count', parsed.length);
          return (places: parsed, isFromCache: false);
        } on Fault catch (f) {
          if (!forceRefresh) {
            final diskCached = await _readDiskCache(
              lat: lat,
              lng: lng,
              category: category,
            );
            if (diskCached.isNotEmpty) {
              'Places fetch failed ($f); serving disk cache'.appLog(
                tag: 'PLACES',
                level: AppLogLevel.warning,
              );
              return (places: diskCached, isFromCache: true);
            }
          }
          rethrow;
        }
      },
    );
  }

  Future<List<StudyPlace>> searchStudyPlacesByText({
    required String query,
    required double lat,
    required double lng,
    double radiusMeters = NustLocationConfig.defaultSearchRadiusMeters,
  }) async {
    if (_isTest) return const <StudyPlace>[];
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const <StudyPlace>[];

    return AppPerformance.trace<List<StudyPlace>>(
      name: 'places_text_search_duration',
      action: (trace) async {
        final isOnline = await ConnectivityService.ins.hasInternetConnection();
        if (!isOnline) {
          throw NetworkFault(
            'You are offline. Connect to the internet to search more study spots.',
            StackTrace.current,
          );
        }
        if (!PlacesApiConfig.hasApiKey) {
          throw CustomFault(
            'Google Maps API key is not configured.',
            StackTrace.current,
          );
        }
        final raw = await _PlacesDataProvider.searchText(
          query: trimmed,
          lat: lat,
          lng: lng,
          radiusMeters: radiusMeters,
        );
        final parsed = _PlacesParser.parseAndRank(
          rawPlaces: raw,
          originLat: lat,
          originLng: lng,
        );
        trace?.setMetric('item_count', parsed.length);
        return parsed;
      },
    );
  }

  Future<List<StudyPlace>> _readDiskCache({
    required double lat,
    required double lng,
    StudyPlaceCategory? category,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var rawJson = prefs.getString(_diskCacheKeyFor(category));
      var filterToCategory = false;

      if ((rawJson == null || rawJson.isEmpty) && category != null) {
        rawJson = prefs.getString(_diskCacheKeyFor(null));
        filterToCategory = true;
      }
      if (rawJson == null || rawJson.isEmpty) return const [];

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];

      var places = decoded
          .whereType<Map<String, dynamic>>()
          .map(StudyPlace.fromJson)
          .map(
            (p) => p.copyWith(
              distanceMeters: DistanceCalculator.metersBetween(
                lat,
                lng,
                p.lat,
                p.lng,
              ),
            ),
          )
          .toList();

      if (filterToCategory && category != null) {
        places = places.where((p) => p.category == category).toList();
      }

      places.sort((a, b) {
        final dist = a.distanceMeters.compareTo(b.distanceMeters);
        return dist != 0 ? dist : a.name.compareTo(b.name);
      });
      return places;
    } catch (e) {
      'Failed reading disk places cache: $e'.appLog(
        tag: 'PLACES',
        level: AppLogLevel.warning,
      );
      return const [];
    }
  }

  Future<void> _writeDiskCache(
    List<StudyPlace> places, {
    StudyPlaceCategory? category,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(places.map((p) => p.toJson()).toList());
      await prefs.setString(_diskCacheKeyFor(category), encoded);
    } catch (_) {}
  }
}

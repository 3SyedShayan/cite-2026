import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/places/domain/distance_calculator.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/models/user_location.dart';
import 'package:detox/features/core/places/repositories/places_repo.dart';
import 'package:detox/features/core/places/services/location_service.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class PlacesCubit extends Cubit<PlacesState> {
  static PlacesCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<PlacesCubit>(context, listen: listen);

  final PlacesRepo _repo;
  final LocationService _locationService;
  final AnalyticsService _analytics;

  PlacesCubit({
    PlacesRepo? repo,
    LocationService? locationService,
    AnalyticsService? analytics,
    SignOutCleanupRegistry? cleanupRegistry,
  }) : _repo = repo ?? PlacesRepo.ins,
       _locationService = locationService ?? LocationService.ins,
       _analytics = analytics ?? AnalyticsService.ins,
       super(PlacesState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
  }

  Future<void> _clearOnSignOut() async {
    if (!isClosed) {
      emit(PlacesState.def());
    }
  }

  Future<void> initializeIfNeeded() async {
    if (state.locationStatus != LocationStatus.initial) return;
    await loadNearbyPlaces();
  }

  Future<void> loadNearbyPlaces({bool forceRefresh = false}) async {
    emit(
      state.copyWith(
        locationStatus: LocationStatus.loading,
        clearLocationError: true,
      ),
    );

    final resolution = await _locationService.resolveCurrentLocation();
    if (isClosed) return;

    if (resolution.status != LocationStatus.ready ||
        resolution.location == null) {
      emit(
        state.copyWith(
          locationStatus: resolution.status,
          locationErrorMessage: resolution.message,
          clearUserLocation: true,
        ),
      );
      return;
    }

    await _fetchForLocation(
      resolution.location!,
      category: state.selectedCategory,
      forceRefresh: forceRefresh,
      usingFallback: false,
    );
  }

  Future<void> useNustFallbackLocation() async {
    final fallback = _locationService.fallbackNustLocation();
    await _fetchForLocation(
      fallback,
      category: state.selectedCategory,
      forceRefresh: false,
      usingFallback: true,
    );
  }

  Future<void> refreshCurrentLocationPlaces({bool forceRefresh = true}) async {
    if (state.isUsingFallbackLocation && state.userLocation != null) {
      await _fetchForLocation(
        state.userLocation!,
        category: state.selectedCategory,
        forceRefresh: forceRefresh,
        usingFallback: true,
      );
      return;
    }
    await loadNearbyPlaces(forceRefresh: forceRefresh);
  }

  Future<void> recheckLocationIfBlocked() async {
    final status = state.locationStatus;
    if (status == LocationStatus.serviceDisabled ||
        status == LocationStatus.permissionDenied ||
        status == LocationStatus.permissionDeniedForever ||
        status == LocationStatus.error) {
      await loadNearbyPlaces(forceRefresh: true);
    }
  }

  void dismissFetchError() {
    if (!state.fetch.isFailed) return;
    emit(
      state.copyWith(
        fetch: state.places.isNotEmpty
            ? state.fetch.toSuccess(data: state.places)
            : state.fetch.toDefault(),
      ),
    );
  }

  Future<void> searchRemote(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setSearchQuery('');
      return;
    }

    final loc = state.userLocation ?? _locationService.fallbackNustLocation();
    emit(
      state.copyWith(
        searchQuery: trimmed,
        isRemoteSearching: true,
        clearLastRemoteSearch: true,
        fetch: state.fetch.toLoading(),
      ),
    );

    try {
      final results = await _repo.searchStudyPlacesByText(
        query: trimmed,
        lat: loc.lat,
        lng: loc.lng,
      );
      if (isClosed) return;

      final merged = _mergeByProximity(
        existing: state.places,
        incoming: results,
        originLat: loc.lat,
        originLng: loc.lng,
      );

      emit(
        state.copyWith(
          places: merged,
          isShowingCachedData: false,
          isRemoteSearching: false,
          lastRemoteSearchQuery: trimmed,
          lastRemoteSearchResultCount: results.length,
          fetch: state.fetch.toSuccess(data: merged),
        ),
      );

      unawaited(
        _analytics.logEvent('places_remote_search', {
          'query_length': trimmed.length,
          'result_count': results.length,
        }),
      );
    } on Fault catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isRemoteSearching: false,
            fetch: state.fetch.toFailed(fault: f),
          ),
        );
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isRemoteSearching: false,
            fetch: state.fetch.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  void setCategory(StudyPlaceCategory? category) {
    final changed = state.selectedCategory != category;
    emit(
      state.copyWith(
        selectedCategory: category,
        clearSelectedCategory: category == null,
        clearSelectedMapPlace: true,
      ),
    );
    if (changed &&
        state.locationStatus == LocationStatus.ready &&
        state.userLocation != null) {
      unawaited(
        _fetchForLocation(
          state.userLocation!,
          category: category,
          forceRefresh: false,
          usingFallback: state.isUsingFallbackLocation,
        ),
      );
    }
  }

  void setSearchQuery(String query) {
    emit(
      state.copyWith(
        searchQuery: query,
        clearSelectedMapPlace: true,
        clearLastRemoteSearch: true,
      ),
    );
  }

  void clearFilters() {
    final hadCategory = state.selectedCategory != null;
    emit(
      state.copyWith(
        clearSelectedCategory: true,
        searchQuery: '',
        clearSelectedMapPlace: true,
        clearLastRemoteSearch: true,
      ),
    );
    if (hadCategory &&
        state.locationStatus == LocationStatus.ready &&
        state.userLocation != null) {
      unawaited(
        _fetchForLocation(
          state.userLocation!,
          category: null,
          forceRefresh: false,
          usingFallback: state.isUsingFallbackLocation,
        ),
      );
    }
  }

  void setViewMode(PlacesViewMode mode) {
    if (state.viewMode == mode) return;
    emit(state.copyWith(viewMode: mode, clearSelectedMapPlace: true));
    unawaited(
      _analytics.logEvent('places_view_mode_changed', {'mode': mode.name}),
    );
  }

  void selectMapPlace(String? placeId) {
    emit(
      state.copyWith(
        selectedMapPlaceId: placeId,
        clearSelectedMapPlace: placeId == null,
      ),
    );
  }

  Future<bool> openLocationSettings() =>
      _locationService.openLocationSettings();

  Future<bool> openAppSettings() => _locationService.openAppSettings();

  Future<void> _fetchForLocation(
    UserLocation location, {
    required StudyPlaceCategory? category,
    required bool forceRefresh,
    bool usingFallback = false,
  }) async {
    emit(
      state.copyWith(
        locationStatus: LocationStatus.ready,
        clearLocationError: true,
        userLocation: location,
        isUsingFallbackLocation: usingFallback,
        fetch: state.fetch.toLoading(),
      ),
    );

    try {
      final result = await _repo.fetchNearbyStudyPlaces(
        lat: location.lat,
        lng: location.lng,
        category: category,
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          places: result.places,
          isShowingCachedData: result.isFromCache,
          fetch: state.fetch.toSuccess(data: result.places),
        ),
      );

      unawaited(
        _analytics.logEvent('places_loaded', {
          'item_count': result.places.length,
          'is_cached': result.isFromCache ? 1 : 0,
          'category': category?.name ?? 'all',
        }),
      );
    } on Fault catch (f) {
      'Failed loading nearby study places: $f'.appLog(
        tag: 'PLACES',
        level: AppLogLevel.error,
      );
      if (!isClosed) {
        emit(state.copyWith(fetch: state.fetch.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            fetch: state.fetch.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  List<StudyPlace> _mergeByProximity({
    required List<StudyPlace> existing,
    required List<StudyPlace> incoming,
    required double originLat,
    required double originLng,
  }) {
    final map = <String, StudyPlace>{
      for (final p in existing) p.id: p,
    };
    for (final p in incoming) {
      map[p.id] = p.copyWith(
        distanceMeters: DistanceCalculator.metersBetween(
          originLat,
          originLng,
          p.lat,
          p.lng,
        ),
      );
    }
    return map.values.toList()
      ..sort((a, b) {
        final cmp = a.distanceMeters.compareTo(b.distanceMeters);
        return cmp != 0 ? cmp : a.name.compareTo(b.name);
      });
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/models/user_location.dart';
import 'package:detox/features/core/places/repositories/places_repo.dart';
import 'package:detox/features/core/places/services/location_service.dart';
import 'package:detox/features/core/places/viewmodel/cubit.dart';

class _MockPlacesRepo extends Mock implements PlacesRepo {}

class _MockLocationService extends Mock implements LocationService {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockPlacesRepo repo;
  late _MockLocationService locationService;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;

  const nustLoc = UserLocation(
    lat: NustLocationConfig.latitude,
    lng: NustLocationConfig.longitude,
    label: NustLocationConfig.label,
    subtitle: NustLocationConfig.subtitle,
    isPinnedToNust: true,
  );

  const samplePlaces = [
    StudyPlace(
      id: 'p1',
      name: 'NUST Central Library',
      address: 'H-12, Islamabad',
      category: StudyPlaceCategory.library,
      lat: 33.6458,
      lng: 72.9905,
      distanceMeters: 250,
    ),
    StudyPlace(
      id: 'p2',
      name: 'SEECS Study Centre',
      address: 'SEECS, NUST H-12',
      category: StudyPlaceCategory.studyCentre,
      lat: 33.6425,
      lng: 72.9910,
      distanceMeters: 420,
    ),
    StudyPlace(
      id: 'p3',
      name: 'Concordia Coffee',
      address: 'C1 NUST, Islamabad',
      category: StudyPlaceCategory.cafe,
      lat: 33.6460,
      lng: 72.9920,
      distanceMeters: 650,
    ),
  ];

  setUp(() {
    repo = _MockPlacesRepo();
    locationService = _MockLocationService();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();

    when(() => locationService.fallbackNustLocation()).thenReturn(nustLoc);
    when(() => locationService.openLocationSettings()).thenAnswer((_) async => true);
    when(() => locationService.openAppSettings()).thenAnswer((_) async => true);
  });

  PlacesCubit createCubit() {
    final cubit = PlacesCubit(
      repo: repo,
      locationService: locationService,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('PlacesCubit', () {
    test('handles serviceDisabled and permissionDenied without fetching API', () async {
      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.serviceDisabled,
          message: 'GPS off',
        ),
      );

      final cubit = createCubit();
      await cubit.loadNearbyPlaces();

      expect(cubit.state.locationStatus, LocationStatus.serviceDisabled);
      expect(cubit.state.locationErrorMessage, 'GPS off');
      verifyNever(
        () => repo.fetchNearbyStudyPlaces(
          lat: any(named: 'lat'),
          lng: any(named: 'lng'),
          category: any(named: 'category'),
          radiusMeters: any(named: 'radiusMeters'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      );

      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.permissionDenied,
          message: 'Denied',
        ),
      );
      await cubit.loadNearbyPlaces();
      expect(cubit.state.locationStatus, LocationStatus.permissionDenied);
    });

    test('loads nearby places at NUST, sends category to API, filters search, and toggles viewMode', () async {
      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.ready,
          location: nustLoc,
        ),
      );
      when(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: any(named: 'category'),
          forceRefresh: false,
        ),
      ).thenAnswer((inv) async {
        final category = inv.namedArguments[#category] as StudyPlaceCategory?;
        final list = category == null
            ? samplePlaces
            : samplePlaces.where((p) => p.category == category).toList();
        return (places: list, isFromCache: true);
      });

      final cubit = createCubit();
      await cubit.initializeIfNeeded();

      expect(cubit.state.locationStatus, LocationStatus.ready);
      expect(cubit.state.userLocation?.label, 'NUST University');
      expect(cubit.state.places.length, 3);
      expect(cubit.state.isShowingCachedData, isTrue);

      cubit.setCategory(StudyPlaceCategory.library);
      await Future<void>.delayed(Duration.zero);
      verify(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: StudyPlaceCategory.library,
          forceRefresh: false,
        ),
      ).called(1);
      expect(cubit.state.filteredPlaces.map((p) => p.id), ['p1']);

      cubit.setCategory(null);
      await Future<void>.delayed(Duration.zero);
      cubit.setSearchQuery('concordia');
      expect(cubit.state.filteredPlaces.map((p) => p.id), ['p3']);

      cubit.clearFilters();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.filteredPlaces.length, 3);

      cubit.setViewMode(PlacesViewMode.map);
      expect(cubit.state.viewMode, PlacesViewMode.map);
      cubit.selectMapPlace('p2');
      expect(cubit.state.selectedMapPlace?.id, 'p2');
    });

    test('useNustFallbackLocation loads NUST spots and preserves list if refresh fails', () async {
      when(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: any(named: 'category'),
          forceRefresh: false,
        ),
      ).thenAnswer((_) async => (places: samplePlaces, isFromCache: false));

      final cubit = createCubit();
      await cubit.useNustFallbackLocation();
      expect(cubit.state.places.length, 3);

      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.ready,
          location: nustLoc,
        ),
      );
      when(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: any(named: 'category'),
          forceRefresh: true,
        ),
      ).thenThrow(NetworkFault('Offline', StackTrace.empty));

      await cubit.loadNearbyPlaces(forceRefresh: true);
      expect(cubit.state.fetch.isFailed, isTrue);
      expect(cubit.state.places.length, 3);

      await cleanupRegistry.runPreSignOut();
      expect(cubit.state.locationStatus, LocationStatus.initial);
      expect(cubit.state.places, isEmpty);
    });

    test('refreshCurrentLocationPlaces stays on NUST fallback without re-probing GPS, and recheckLocationIfBlocked recovers when granted', () async {
      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.permissionDenied,
          message: 'Denied',
        ),
      );
      when(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: any(named: 'category'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => (places: samplePlaces, isFromCache: false));

      final cubit = createCubit();
      await cubit.loadNearbyPlaces();
      expect(cubit.state.locationStatus, LocationStatus.permissionDenied);

      await cubit.useNustFallbackLocation();
      expect(cubit.state.isUsingFallbackLocation, isTrue);
      expect(cubit.state.places.length, 3);

      clearInteractions(locationService);
      await cubit.refreshCurrentLocationPlaces();
      verifyNever(() => locationService.resolveCurrentLocation());
      expect(cubit.state.isUsingFallbackLocation, isTrue);

      // Now simulate blocked state recovering on app resume
      await cubit.loadNearbyPlaces();
      expect(cubit.state.locationStatus, LocationStatus.permissionDenied);

      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.ready,
          location: nustLoc,
        ),
      );
      await cubit.recheckLocationIfBlocked();
      expect(cubit.state.locationStatus, LocationStatus.ready);
      expect(cubit.state.isUsingFallbackLocation, isFalse);
    });

    test('tracks remote search 0-result state and dismissFetchError clears error state', () async {
      when(() => locationService.resolveCurrentLocation()).thenAnswer(
        (_) async => const LocationResolutionResult(
          status: LocationStatus.ready,
          location: nustLoc,
        ),
      );
      when(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: any(named: 'category'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => (places: samplePlaces, isFromCache: false));
      when(
        () => repo.searchStudyPlacesByText(
          query: 'zzzzz',
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
        ),
      ).thenAnswer((_) async => const []);

      final cubit = createCubit();
      await cubit.loadNearbyPlaces();

      await cubit.searchRemote('zzzzz');
      expect(cubit.state.isRemoteSearching, isFalse);
      expect(cubit.state.lastRemoteSearchQuery, 'zzzzz');
      expect(cubit.state.lastRemoteSearchResultCount, 0);

      when(
        () => repo.fetchNearbyStudyPlaces(
          lat: NustLocationConfig.latitude,
          lng: NustLocationConfig.longitude,
          category: any(named: 'category'),
          forceRefresh: true,
        ),
      ).thenThrow(NetworkFault('Offline refresh', StackTrace.empty));

      await cubit.refreshCurrentLocationPlaces();
      expect(cubit.state.fetch.isFailed, isTrue);

      cubit.dismissFetchError();
      expect(cubit.state.fetch.isFailed, isFalse);
      expect(cubit.state.places.length, 3);
    });
  });
}

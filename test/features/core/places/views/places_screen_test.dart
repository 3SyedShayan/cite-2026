import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/favourites/models/favourite_place.dart';
import 'package:detox/features/core/favourites/repositories/favourites_repo.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/places/domain/nust_location_config.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/models/user_location.dart';
import 'package:detox/features/core/places/repositories/places_repo.dart';
import 'package:detox/features/core/places/services/location_service.dart';
import 'package:detox/features/core/places/viewmodel/cubit.dart';
import 'package:detox/features/core/places/views/places/places.dart';
import 'package:detox/features/core/reviews/repositories/reviews_repo.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';
import 'package:detox/router/router.dart';

class _MockPlacesRepo extends Mock implements PlacesRepo {}

class _MockLocationService extends Mock implements LocationService {}

class _MockFavouritesRepo extends Mock implements FavouritesRepo {}

class _MockReviewsRepo extends Mock implements ReviewsRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockPlacesRepo placesRepo;
  late _MockLocationService locationService;
  late _MockFavouritesRepo favRepo;
  late _MockReviewsRepo reviewsRepo;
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
      name: 'Concordia Coffee',
      address: 'C1 NUST, Islamabad',
      category: StudyPlaceCategory.cafe,
      lat: 33.6460,
      lng: 72.9920,
      distanceMeters: 650,
    ),
  ];

  setUp(() {
    placesRepo = _MockPlacesRepo();
    locationService = _MockLocationService();
    favRepo = _MockFavouritesRepo();
    reviewsRepo = _MockReviewsRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();

    when(() => locationService.fallbackNustLocation()).thenReturn(nustLoc);
    when(() => favRepo.observeFavourites(any()))
        .thenAnswer((_) => Stream<List<FavouritePlace>>.value(const []));
  });

  Widget buildHarness({
    required PlacesCubit placesCubit,
    required FavouritesCubit favCubit,
    required ReviewsCubit reviewsCubit,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: placesCubit),
        BlocProvider.value(value: favCubit),
        BlocProvider.value(value: reviewsCubit),
      ],
      child: MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        theme: materialLightTheme,
        home: PlacesScreen(
          customMapBuilder: (_, places, loc) => Center(
            child: Text('CustomMap(${places.length}@${loc.label})'),
          ),
        ),
      ),
    );
  }

  testWidgets('renders nearby places, filters by category & search, and switches to Map', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    when(() => locationService.resolveCurrentLocation()).thenAnswer(
      (_) async => const LocationResolutionResult(
        status: LocationStatus.ready,
        location: nustLoc,
      ),
    );
    when(
      () => placesRepo.fetchNearbyStudyPlaces(
        lat: NustLocationConfig.latitude,
        lng: NustLocationConfig.longitude,
        category: any(named: 'category'),
        forceRefresh: false,
      ),
    ).thenAnswer((inv) async {
      final cat = inv.namedArguments[#category] as StudyPlaceCategory?;
      final filtered = cat == null
          ? samplePlaces
          : samplePlaces.where((p) => p.category == cat).toList();
      return (places: filtered, isFromCache: false);
    });

    final placesCubit = PlacesCubit(
      repo: placesRepo,
      locationService: locationService,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final favCubit = FavouritesCubit(
      repo: favRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final reviewsCubit = ReviewsCubit(
      repo: reviewsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await placesCubit.close();
      await favCubit.close();
      await reviewsCubit.close();
    });

    await tester.pumpWidget(
      buildHarness(
        placesCubit: placesCubit,
        favCubit: favCubit,
        reviewsCubit: reviewsCubit,
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('NUST University'), findsOneWidget);
    expect(find.text('NUST Central Library'), findsOneWidget);
    expect(find.text('Concordia Coffee'), findsOneWidget);

    await tester.tap(find.text('Libraries'));
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    verify(
      () => placesRepo.fetchNearbyStudyPlaces(
        lat: NustLocationConfig.latitude,
        lng: NustLocationConfig.longitude,
        category: StudyPlaceCategory.library,
        forceRefresh: false,
      ),
    ).called(1);
    expect(find.text('NUST Central Library'), findsOneWidget);
    expect(find.text('Concordia Coffee'), findsNothing);

    await tester.tap(find.byTooltip('Map View'));
    await tester.pump();
    await tester.pump(AppProps.normal);

    expect(find.text('CustomMap(1@NUST University)'), findsOneWidget);
  });

  testWidgets('shows location denied error view and allows NUST fallback', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    when(() => locationService.resolveCurrentLocation()).thenAnswer(
      (_) async => const LocationResolutionResult(
        status: LocationStatus.permissionDenied,
        message: 'Permission denied',
      ),
    );
    when(
      () => placesRepo.fetchNearbyStudyPlaces(
        lat: NustLocationConfig.latitude,
        lng: NustLocationConfig.longitude,
        category: any(named: 'category'),
        forceRefresh: false,
      ),
    ).thenAnswer((inv) async {
      final cat = inv.namedArguments[#category] as StudyPlaceCategory?;
      final filtered = cat == null
          ? samplePlaces
          : samplePlaces.where((p) => p.category == cat).toList();
      return (places: filtered, isFromCache: false);
    });

    final placesCubit = PlacesCubit(
      repo: placesRepo,
      locationService: locationService,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final favCubit = FavouritesCubit(
      repo: favRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final reviewsCubit = ReviewsCubit(
      repo: reviewsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await placesCubit.close();
      await favCubit.close();
      await reviewsCubit.close();
    });

    await tester.pumpWidget(
      buildHarness(
        placesCubit: placesCubit,
        favCubit: favCubit,
        reviewsCubit: reviewsCubit,
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Location access needed'), findsOneWidget);
    await tester.ensureVisible(find.text('Explore around NUST University'));
    await tester.tap(find.text('Explore around NUST University'));
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('NUST Central Library'), findsOneWidget);
  });

  testWidgets('shows snackbar and updated empty state when remote search returns 0 results', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    when(() => locationService.resolveCurrentLocation()).thenAnswer(
      (_) async => const LocationResolutionResult(
        status: LocationStatus.ready,
        location: nustLoc,
      ),
    );
    when(
      () => placesRepo.fetchNearbyStudyPlaces(
        lat: NustLocationConfig.latitude,
        lng: NustLocationConfig.longitude,
        category: any(named: 'category'),
        forceRefresh: false,
      ),
    ).thenAnswer((_) async => (places: samplePlaces, isFromCache: false));
    when(
      () => placesRepo.searchStudyPlacesByText(
        query: 'nonexistent',
        lat: NustLocationConfig.latitude,
        lng: NustLocationConfig.longitude,
      ),
    ).thenAnswer((_) async => const []);

    final placesCubit = PlacesCubit(
      repo: placesRepo,
      locationService: locationService,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final favCubit = FavouritesCubit(
      repo: favRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final reviewsCubit = ReviewsCubit(
      repo: reviewsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await placesCubit.close();
      await favCubit.close();
      await reviewsCubit.close();
    });

    await tester.pumpWidget(
      buildHarness(
        placesCubit: placesCubit,
        favCubit: favCubit,
        reviewsCubit: reviewsCubit,
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);

    expect(find.text('No study places found for "nonexistent".'), findsOneWidget);
    expect(find.text('No matching study spots'), findsOneWidget);
    expect(
      find.textContaining('matched "nonexistent" on Google Places'),
      findsOneWidget,
    );
  });
}

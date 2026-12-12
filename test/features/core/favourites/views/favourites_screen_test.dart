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
import 'package:detox/features/core/favourites/views/favourites/favourites.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/repositories/places_repo.dart';
import 'package:detox/features/core/places/services/location_service.dart';
import 'package:detox/features/core/places/viewmodel/cubit.dart';
import 'package:detox/features/core/reviews/repositories/reviews_repo.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';
import 'package:detox/router/router.dart';

class _MockFavouritesRepo extends Mock implements FavouritesRepo {}

class _MockPlacesRepo extends Mock implements PlacesRepo {}

class _MockLocationService extends Mock implements LocationService {}

class _MockReviewsRepo extends Mock implements ReviewsRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockFavouritesRepo favRepo;
  late _MockPlacesRepo placesRepo;
  late _MockLocationService locationService;
  late _MockReviewsRepo reviewsRepo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;
  late StreamController<List<FavouritePlace>> streamController;

  final favPlace = FavouritePlace(
    placeId: 'p1',
    name: 'NUST Central Library',
    category: StudyPlaceCategory.library,
    address: 'Sector H-12, Islamabad',
    lat: 33.6458,
    lng: 72.9905,
    savedAt: DateTime(2026, 12, 12),
  );

  setUp(() {
    favRepo = _MockFavouritesRepo();
    placesRepo = _MockPlacesRepo();
    locationService = _MockLocationService();
    reviewsRepo = _MockReviewsRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();
    streamController = StreamController<List<FavouritePlace>>.broadcast();

    when(() => favRepo.observeFavourites(any()))
        .thenAnswer((_) => streamController.stream);
    when(() => favRepo.removeFavourite(any(), any()))
        .thenAnswer((_) async {});
  });

  tearDown(() async {
    await streamController.close();
  });

  testWidgets('shows saved places and allows removal', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final favCubit = FavouritesCubit(
      repo: favRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final placesCubit = PlacesCubit(
      repo: placesRepo,
      locationService: locationService,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final reviewsCubit = ReviewsCubit(
      repo: reviewsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await favCubit.close();
      await placesCubit.close();
      await reviewsCubit.close();
    });

    await favCubit.startObserving('u1');

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: favCubit),
          BlocProvider.value(value: placesCubit),
          BlocProvider.value(value: reviewsCubit),
        ],
        child: MaterialApp(
          theme: materialLightTheme,
          home: const FavouritesScreen(),
        ),
      ),
    );

    streamController.add([favPlace]);
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('NUST Central Library'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('No favourite places yet'), findsOneWidget);
  });

  testWidgets('shows Retry on fetch error and error snackbar when remove fails', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    when(() => favRepo.removeFavourite(any(), any()))
        .thenThrow(FirebaseFault('Failed to remove', StackTrace.empty));

    final favCubit = FavouritesCubit(
      repo: favRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final placesCubit = PlacesCubit(
      repo: placesRepo,
      locationService: locationService,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final reviewsCubit = ReviewsCubit(
      repo: reviewsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await favCubit.close();
      await placesCubit.close();
      await reviewsCubit.close();
    });

    await favCubit.startObserving('u1');

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: favCubit),
          BlocProvider.value(value: placesCubit),
          BlocProvider.value(value: reviewsCubit),
        ],
        child: MaterialApp(
          scaffoldMessengerKey: scaffoldMessengerKey,
          theme: materialLightTheme,
          home: const FavouritesScreen(),
        ),
      ),
    );

    streamController.addError(
      FirebaseFault('Favourites load error', StackTrace.empty),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Could not load favourites'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    verify(() => favRepo.observeFavourites('u1')).called(2);
    expect(favCubit.state.fetch.isLoading, isTrue);
    streamController.add([favPlace]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));
    expect(favCubit.state.items.length, 1);
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('NUST Central Library'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Failed to remove'), findsOneWidget);
    expect(find.text('NUST Central Library'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/repositories/auth_repo.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/favourites/models/favourite_place.dart';
import 'package:detox/features/core/favourites/repositories/favourites_repo.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/views/place_detail/place_detail.dart';
import 'package:detox/features/core/reviews/models/place_review.dart';
import 'package:detox/features/core/reviews/repositories/reviews_repo.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';

class _MockAuthRepo extends Mock implements AuthRepo {}

class _MockFavouritesRepo extends Mock implements FavouritesRepo {}

class _MockReviewsRepo extends Mock implements ReviewsRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> identifyUser({
    required String uid,
    Map<String, String>? userProperties,
  }) async {}

  @override
  Future<void> clearUser() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockAuthRepo authRepo;
  late _MockFavouritesRepo favRepo;
  late _MockReviewsRepo reviewsRepo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;

  const samplePlace = StudyPlace(
    id: 'place_1',
    name: 'NUST Central Library',
    address: 'Sector H-12, Islamabad',
    category: StudyPlaceCategory.library,
    lat: 33.6458,
    lng: 72.9905,
    distanceMeters: 250,
    googleRating: 4.8,
  );

  final sampleReview = PlaceReview(
    id: 'place_1_u2',
    placeId: 'place_1',
    placeName: 'NUST Central Library',
    userId: 'u2',
    userName: 'Sara',
    rating: 5,
    comment: 'Quiet and clean study halls.',
    createdAt: DateTime(2026, 12, 11),
    updatedAt: DateTime(2026, 12, 11),
  );

  setUpAll(() {
    registerFallbackValue(FavouritePlace.fromStudyPlace(samplePlace));
    registerFallbackValue(sampleReview);
  });

  setUp(() {
    authRepo = _MockAuthRepo();
    favRepo = _MockFavouritesRepo();
    reviewsRepo = _MockReviewsRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();

    when(() => authRepo.currentUser).thenReturn({
      'uid': 'u1',
      'email': 'student@nust.edu.pk',
      'displayName': 'Ali Khan',
    });
    when(() => authRepo.authStateChanges())
        .thenAnswer((_) => const Stream.empty());
    when(() => favRepo.observeFavourites(any()))
        .thenAnswer((_) => Stream<List<FavouritePlace>>.value(const []));
    when(() => favRepo.saveFavourite(any(), any())).thenAnswer((_) async {});
    when(() => reviewsRepo.fetchReviewsForPlace('place_1', forceRefresh: false))
        .thenAnswer((_) async => [sampleReview]);
    when(
      () => reviewsRepo.upsertReview(any(), isEdit: any(named: 'isEdit')),
    ).thenAnswer(
      (inv) async => inv.positionalArguments.first as PlaceReview,
    );
  });

  testWidgets('renders place details, reviews, favourite toggle, and review sheet', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final authCubit = AuthCubit(
      repo: authRepo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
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
      await authCubit.close();
      await favCubit.close();
      await reviewsCubit.close();
    });

    await favCubit.startObserving('u1');

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: favCubit),
          BlocProvider.value(value: reviewsCubit),
        ],
        child: MaterialApp(
          theme: materialLightTheme,
          home: const PlaceDetailScreen(place: samplePlace),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('NUST Central Library'), findsOneWidget);
    expect(find.text('250 m away'), findsOneWidget);
    expect(find.text('Quiet and clean study halls.'), findsOneWidget);

    await tester.tap(find.byTooltip('Save to favourites'));
    await tester.pump();
    await tester.pump(AppProps.normal);
    expect(favCubit.state.isFavourite('place_1'), isTrue);

    await tester.tap(find.text('Write a Review'));
    await tester.pumpAndSettle();

    expect(find.text('Rate & Review'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField),
      'Great Wi-Fi and power outlets!',
    );
    await tester.tap(find.text('Submit Review'));
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Great Wi-Fi and power outlets!'), findsOneWidget);
    expect(find.text('Edit Your Review'), findsOneWidget);
    expect(find.text('Write a Review'), findsNothing);

    await tester.tap(find.text('Edit Your Review'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Review'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField),
      'Updated quietness and fast Wi-Fi!',
    );
    await tester.tap(find.text('Update Review'));
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(reviewsCubit.state.reviewCountFor('place_1'), 2);
    expect(find.text('Updated quietness and fast Wi-Fi!'), findsOneWidget);
  });

  testWidgets('disables review button while loading and shows Edit once user review loads', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final completer = Completer<List<PlaceReview>>();
    when(() => reviewsRepo.fetchReviewsForPlace('place_1', forceRefresh: false))
        .thenAnswer((_) => completer.future);

    final authCubit = AuthCubit(
      repo: authRepo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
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
      await authCubit.close();
      await favCubit.close();
      await reviewsCubit.close();
    });

    await favCubit.startObserving('u1');

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: favCubit),
          BlocProvider.value(value: reviewsCubit),
        ],
        child: MaterialApp(
          theme: materialLightTheme,
          home: const PlaceDetailScreen(place: samplePlace),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Loading Reviews...'), findsOneWidget);
    await tester.tap(
      find.text('Loading Reviews...'),
      warnIfMissed: false,
    );
    await tester.pump();
    expect(find.text('Rate & Review'), findsNothing);

    final ownReview = PlaceReview(
      id: 'place_1_u1',
      placeId: 'place_1',
      placeName: 'NUST Central Library',
      userId: 'u1',
      userName: 'Ali Khan',
      rating: 4,
      comment: 'Already reviewed this spot.',
      createdAt: DateTime(2026, 12, 11),
      updatedAt: DateTime(2026, 12, 11),
    );
    completer.complete([ownReview]);
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Edit Your Review'), findsOneWidget);
    expect(find.text('Write a Review'), findsNothing);
  });

  testWidgets('validates whitespace-only comments and displays inline AppErrorBanner on submit failure', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    when(
      () => reviewsRepo.upsertReview(any(), isEdit: any(named: 'isEdit')),
    ).thenThrow(FirebaseFault('Could not save review', StackTrace.empty));

    final authCubit = AuthCubit(
      repo: authRepo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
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
      await authCubit.close();
      await favCubit.close();
      await reviewsCubit.close();
    });

    await favCubit.startObserving('u1');

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: authCubit),
          BlocProvider.value(value: favCubit),
          BlocProvider.value(value: reviewsCubit),
        ],
        child: MaterialApp(
          theme: materialLightTheme,
          home: const PlaceDetailScreen(place: samplePlace),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(AppProps.normal);
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('Write a Review'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), '     ');
    await tester.tap(find.text('Submit Review'));
    await tester.pump();

    expect(find.text('Please share a short review.'), findsOneWidget);
    verifyNever(
      () => reviewsRepo.upsertReview(any(), isEdit: any(named: 'isEdit')),
    );

    await tester.enterText(
      find.byType(TextFormField),
      'Quiet room with fast Wi-Fi!',
    );
    await tester.tap(find.text('Submit Review'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Could not save review'), findsOneWidget);
    expect(find.text('Rate & Review'), findsOneWidget);
  });
}

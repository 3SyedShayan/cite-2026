import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/favourites/models/favourite_place.dart';
import 'package:detox/features/core/favourites/repositories/favourites_repo.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/places/models/study_place.dart';

class _MockFavouritesRepo extends Mock implements FavouritesRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockFavouritesRepo repo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;
  late StreamController<List<FavouritePlace>> streamController;

  const samplePlace = StudyPlace(
    id: 'place_1',
    name: 'NUST Central Library',
    address: 'Sector H-12, Islamabad',
    category: StudyPlaceCategory.library,
    lat: 33.6458,
    lng: 72.9905,
    distanceMeters: 250,
  );

  setUpAll(() {
    registerFallbackValue(FavouritePlace.fromStudyPlace(samplePlace));
  });

  setUp(() {
    repo = _MockFavouritesRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();
    streamController = StreamController<List<FavouritePlace>>.broadcast();

    when(() => repo.observeFavourites(any()))
        .thenAnswer((_) => streamController.stream);
    when(() => repo.saveFavourite(any(), any())).thenAnswer((_) async {});
    when(() => repo.removeFavourite(any(), any())).thenAnswer((_) async {});
  });

  tearDown(() async {
    await streamController.close();
  });

  FavouritesCubit createCubit() {
    final cubit = FavouritesCubit(
      repo: repo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('FavouritesCubit', () {
    test('observes favourites stream and toggles optimistic save/remove', () async {
      final cubit = createCubit();
      await cubit.startObserving('u1');
      streamController.add(const []);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isFavourite('place_1'), isFalse);

      final saved = await cubit.toggleFavourite(samplePlace);
      expect(saved, isTrue);
      expect(cubit.state.isFavourite('place_1'), isTrue);
      verify(() => repo.saveFavourite('u1', any())).called(1);

      final stillSaved = await cubit.toggleFavourite(samplePlace);
      expect(stillSaved, isFalse);
      expect(cubit.state.isFavourite('place_1'), isFalse);
      verify(() => repo.removeFavourite('u1', 'place_1')).called(1);
    });

    test('rolls back optimistic toggle when Firestore write fails', () async {
      when(() => repo.saveFavourite(any(), any()))
          .thenThrow(FirebaseFault('Write failed', StackTrace.empty));

      final cubit = createCubit();
      await cubit.startObserving('u1');
      streamController.add(const []);
      await Future<void>.delayed(Duration.zero);

      final saved = await cubit.toggleFavourite(samplePlace);
      expect(saved, isFalse);
      expect(cubit.state.isFavourite('place_1'), isFalse);
      expect(cubit.state.toggle.isFailed, isTrue);

      await cleanupRegistry.runPreSignOut();
      expect(cubit.state.items, isEmpty);
    });

    test('retry re-subscribes after stream error and recovers on data', () async {
      final cubit = createCubit();
      await cubit.startObserving('u1');

      streamController.addError(
        FirebaseFault('Stream failed', StackTrace.empty),
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.fetch.isFailed, isTrue);

      await cubit.retry();
      verify(() => repo.observeFavourites('u1')).called(2);
      expect(cubit.state.fetch.isLoading, isTrue);

      streamController.add([FavouritePlace.fromStudyPlace(samplePlace)]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.fetch.isSuccess, isTrue);
      expect(cubit.state.items.length, 1);
    });
  });
}

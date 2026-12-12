import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/reviews/models/place_review.dart';
import 'package:detox/features/core/reviews/repositories/reviews_repo.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';

class _MockReviewsRepo extends Mock implements ReviewsRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockReviewsRepo repo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;
  final now = DateTime(2026, 12, 12, 10, 0);

  const samplePlace = StudyPlace(
    id: 'place_1',
    name: 'NUST Central Library',
    address: 'Sector H-12, Islamabad',
    category: StudyPlaceCategory.library,
    lat: 33.6458,
    lng: 72.9905,
  );

  final review1 = PlaceReview(
    id: 'place_1_u1',
    placeId: 'place_1',
    placeName: 'NUST Central Library',
    userId: 'u1',
    userName: 'Ali',
    rating: 5,
    comment: 'Super quiet halls.',
    createdAt: DateTime(2026, 12, 11),
    updatedAt: DateTime(2026, 12, 11),
  );

  final review2 = PlaceReview(
    id: 'place_1_u2',
    placeId: 'place_1',
    placeName: 'NUST Central Library',
    userId: 'u2',
    userName: 'Sara',
    rating: 3,
    comment: 'Good Wi-Fi, gets busy.',
    createdAt: DateTime(2026, 12, 10),
    updatedAt: DateTime(2026, 12, 10),
  );

  setUpAll(() {
    registerFallbackValue(review1);
  });

  setUp(() {
    repo = _MockReviewsRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();
  });

  ReviewsCubit createCubit() {
    final cubit = ReviewsCubit(
      repo: repo,
      analytics: analytics,
      clock: () => now,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('ReviewsCubit', () {
    test('loads reviews and computes averageRating and userReview', () async {
      when(() => repo.fetchReviewsForPlace('place_1', forceRefresh: false))
          .thenAnswer((_) async => [review1, review2]);

      final cubit = createCubit();
      await cubit.loadReviews('place_1');

      expect(cubit.state.reviewCountFor('place_1'), 2);
      expect(cubit.state.averageRatingFor('place_1'), 4.0);
      expect(cubit.state.userReviewFor('place_1', 'u1')?.id, 'place_1_u1');
    });

    test('validates rating and comment before calling repo', () async {
      final cubit = createCubit();
      final ok = await cubit.submitReview(
        place: samplePlace,
        userId: 'u1',
        userName: 'Ali',
        rating: 5,
        comment: 'ok',
      );
      expect(ok, isFalse);
      expect(cubit.state.submit.isFailed, isTrue);
      verifyNever(() => repo.upsertReview(any(), isEdit: any(named: 'isEdit')));
    });

    test('upserts and deletes review cleanly, and resets on sign-out', () async {
      when(
        () => repo.upsertReview(any(), isEdit: any(named: 'isEdit')),
      ).thenAnswer(
        (inv) async => inv.positionalArguments.first as PlaceReview,
      );
      when(() => repo.deleteReview(placeId: 'place_1', userId: 'u1'))
          .thenAnswer((_) async {});

      final cubit = createCubit();
      final submitted = await cubit.submitReview(
        place: samplePlace,
        userId: 'u1',
        userName: 'Ali',
        rating: 4,
        comment: 'Great seating and outlets.',
      );
      expect(submitted, isTrue);
      expect(cubit.state.reviewCountFor('place_1'), 1);

      final deleted = await cubit.deleteReview(
        placeId: 'place_1',
        userId: 'u1',
      );
      expect(deleted, isTrue);
      expect(cubit.state.reviewCountFor('place_1'), 0);

      when(() => repo.fetchReviewsForPlace('place_1', forceRefresh: false))
          .thenAnswer((_) async => [review1]);
      await cubit.loadReviews('place_1');
      await cleanupRegistry.runPreSignOut();
      expect(cubit.state.reviewsFor('place_1'), isEmpty);
    });

    test('rolls back delete on Fault', () async {
      when(() => repo.fetchReviewsForPlace('place_1', forceRefresh: false))
          .thenAnswer((_) async => [review1]);
      when(() => repo.deleteReview(placeId: 'place_1', userId: 'u1'))
          .thenThrow(FirebaseFault('Delete error', StackTrace.empty));

      final cubit = createCubit();
      await cubit.loadReviews('place_1');
      final deleted = await cubit.deleteReview(
        placeId: 'place_1',
        userId: 'u1',
      );

      expect(deleted, isFalse);
      expect(cubit.state.reviewCountFor('place_1'), 1);
      expect(cubit.state.delete.isFailed, isTrue);
    });
  });
}

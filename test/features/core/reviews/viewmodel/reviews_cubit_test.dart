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

    test('enforces single review per user per place on edit and preserves createdAt', () async {
      when(
        () => repo.upsertReview(any(), isEdit: any(named: 'isEdit')),
      ).thenAnswer(
        (inv) async => inv.positionalArguments.first as PlaceReview,
      );

      final cubit = createCubit();
      await cubit.submitReview(
        place: samplePlace,
        userId: 'u1',
        userName: 'Ali',
        rating: 4,
        comment: 'Initial review comment.',
      );

      final originalCreatedAt = cubit.state.userReviewFor('place_1', 'u1')!.createdAt;

      final edited = await cubit.submitReview(
        place: samplePlace,
        userId: 'u1',
        userName: 'Ali',
        rating: 5,
        comment: 'Updated review comment.',
      );

      expect(edited, isTrue);
      expect(cubit.state.reviewCountFor('place_1'), 1);
      final current = cubit.state.userReviewFor('place_1', 'u1')!;
      expect(current.rating, 5);
      expect(current.comment, 'Updated review comment.');
      expect(current.createdAt, originalCreatedAt);

      verify(() => repo.upsertReview(any(), isEdit: false)).called(1);
      verify(() => repo.upsertReview(any(), isEdit: true)).called(1);
    });

    test('fetches user review directly when place exceeds pageLimit reviews', () async {
      final otherReviews = List<PlaceReview>.generate(
        ReviewsRepo.pageLimit,
        (i) => PlaceReview(
          id: 'place_1_other_$i',
          placeId: 'place_1',
          placeName: 'NUST Central Library',
          userId: 'other_$i',
          userName: 'Student $i',
          rating: 4,
          comment: 'Nice place to focus #$i.',
          createdAt: DateTime(2026, 12, 11),
          updatedAt: DateTime(2026, 12, 11),
        ),
      );

      when(() => repo.fetchReviewsForPlace('place_1', forceRefresh: false))
          .thenAnswer((_) async => otherReviews);
      when(() => repo.fetchUserReviewForPlace(placeId: 'place_1', userId: 'u1'))
          .thenAnswer((_) async => review1);

      final cubit = createCubit();
      await cubit.loadReviews('place_1', userId: 'u1');

      verify(
        () => repo.fetchUserReviewForPlace(placeId: 'place_1', userId: 'u1'),
      ).called(1);
      expect(cubit.state.reviewCountFor('place_1'), ReviewsRepo.pageLimit + 1);
      expect(cubit.state.userReviewFor('place_1', 'u1')?.id, 'place_1_u1');
    });

    test('rejects whitespace-only comments, >500-char comments, and empty IDs', () async {
      final cubit = createCubit();

      final whitespaceOk = await cubit.submitReview(
        place: samplePlace,
        userId: 'u1',
        userName: 'Ali',
        rating: 4,
        comment: '     ',
      );
      expect(whitespaceOk, isFalse);
      expect(cubit.state.submit.isFailed, isTrue);

      final tooLongOk = await cubit.submitReview(
        place: samplePlace,
        userId: 'u1',
        userName: 'Ali',
        rating: 4,
        comment: 'a' * 501,
      );
      expect(tooLongOk, isFalse);
      expect(cubit.state.submit.isFailed, isTrue);

      final emptyUidOk = await cubit.submitReview(
        place: samplePlace,
        userId: '   ',
        userName: 'Ali',
        rating: 4,
        comment: 'Valid comment here.',
      );
      expect(emptyUidOk, isFalse);
      expect(cubit.state.submit.isFailed, isTrue);

      cubit.clearSubmitState();
      expect(cubit.state.submit.isDefault, isTrue);

      verifyNever(() => repo.upsertReview(any(), isEdit: any(named: 'isEdit')));
    });
  });

  group('ReviewsRepo.parseReviewData', () {
    test('safely defaults missing optional fields, invalid dates, and clamps ratings', () {
      final parsed = ReviewsRepo.parseReviewData('p1_u1', {
        'placeId': 'p1',
        'userId': 'u1',
        'rating': 99,
        'placeName': null,
        'userName': null,
        'userPhotoUrl': 'javascript:alert(1)',
        'comment': null,
        'createdAt': 'not-a-date',
        'updatedAt': null,
      });

      expect(parsed, isNotNull);
      expect(parsed!.id, 'p1_u1');
      expect(parsed.placeName, '');
      expect(parsed.userName, 'Student');
      expect(parsed.userPhotoUrl, isNull);
      expect(parsed.comment, '');
      expect(parsed.rating, 5);
    });

    test('clamps 0 rating to 1 and drops docs missing required placeId/userId/rating', () {
      final lowRating = ReviewsRepo.parseReviewData('p1_u2', {
        'placeId': 'p1',
        'userId': 'u2',
        'rating': 0,
      });
      expect(lowRating?.rating, 1);

      expect(
        ReviewsRepo.parseReviewData('bad_1', {'userId': 'u1', 'rating': 4}),
        isNull,
      );
      expect(
        ReviewsRepo.parseReviewData('bad_2', {'placeId': 'p1', 'rating': 4}),
        isNull,
      );
      expect(
        ReviewsRepo.parseReviewData('bad_3', {
          'placeId': 'p1',
          'userId': 'u1',
          'rating': 'invalid',
        }),
        isNull,
      );
      expect(ReviewsRepo.parseReviewData('bad_4', null), isNull);
    });
  });
}

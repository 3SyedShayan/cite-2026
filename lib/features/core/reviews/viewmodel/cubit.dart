import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/reviews/models/place_review.dart';
import 'package:detox/features/core/reviews/repositories/reviews_repo.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class ReviewsCubit extends Cubit<ReviewsState> {
  static ReviewsCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<ReviewsCubit>(context, listen: listen);

  final ReviewsRepo _repo;
  final AnalyticsService _analytics;
  final DateTime Function() _clock;

  ReviewsCubit({
    ReviewsRepo? repo,
    AnalyticsService? analytics,
    DateTime Function()? clock,
    SignOutCleanupRegistry? cleanupRegistry,
  }) : _repo = repo ?? ReviewsRepo.ins,
       _analytics = analytics ?? AnalyticsService.ins,
       _clock = clock ?? DateTime.now,
       super(ReviewsState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
  }

  Future<void> _clearOnSignOut() async {
    if (!isClosed) {
      emit(ReviewsState.def());
    }
  }

  Future<void> loadReviews(
    String placeId, {
    String? userId,
    bool forceRefresh = false,
  }) async {
    final nextFetch = Map<String, BlocState<List<PlaceReview>>>.from(
      state.fetchByPlace,
    );
    final currentFetch = nextFetch[placeId] ?? BlocState<List<PlaceReview>>();
    nextFetch[placeId] = currentFetch.toLoading();
    emit(state.copyWith(fetchByPlace: nextFetch));

    try {
      final fetched = await _repo.fetchReviewsForPlace(
        placeId,
        forceRefresh: forceRefresh,
      );
      if (isClosed) return;

      var reviews = fetched;
      if (userId != null &&
          userId.isNotEmpty &&
          fetched.length >= ReviewsRepo.pageLimit &&
          !fetched.any((r) => r.userId == userId)) {
        try {
          final userReview = await _repo.fetchUserReviewForPlace(
            placeId: placeId,
            userId: userId,
          );
          if (isClosed) return;
          if (userReview != null) {
            reviews = [userReview, ...fetched]
              ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          }
        } catch (e) {
          'Best-effort user review lookup failed for $placeId: $e'.appLog(
            tag: 'REVIEWS',
            level: AppLogLevel.warning,
          );
        }
      }

      final doneFetch = Map<String, BlocState<List<PlaceReview>>>.from(
        state.fetchByPlace,
      );
      doneFetch[placeId] = currentFetch.toSuccess(data: reviews);

      final nextReviews = Map<String, List<PlaceReview>>.from(
        state.reviewsByPlace,
      );
      nextReviews[placeId] = reviews;

      emit(
        state.copyWith(
          fetchByPlace: doneFetch,
          reviewsByPlace: nextReviews,
        ),
      );
    } on Fault catch (f) {
      'Failed loading reviews for $placeId: $f'.appLog(
        tag: 'REVIEWS',
        level: AppLogLevel.error,
      );
      if (!isClosed) {
        final failedFetch = Map<String, BlocState<List<PlaceReview>>>.from(
          state.fetchByPlace,
        );
        failedFetch[placeId] = currentFetch.toFailed(fault: f);
        emit(state.copyWith(fetchByPlace: failedFetch));
      }
    } catch (e, s) {
      if (!isClosed) {
        final failedFetch = Map<String, BlocState<List<PlaceReview>>>.from(
          state.fetchByPlace,
        );
        failedFetch[placeId] = currentFetch.toFailed(
          fault: Fault.fromObjectAndStackTrace(e, s),
        );
        emit(state.copyWith(fetchByPlace: failedFetch));
      }
    }
  }

  static const int minCommentLength = 5;
  static const int maxCommentLength = 500;

  void clearSubmitState() {
    emit(state.copyWith(submit: BlocState<PlaceReview>()));
  }

  Future<bool> submitReview({
    required StudyPlace place,
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required int rating,
    required String comment,
  }) async {
    if (userId.trim().isEmpty || place.id.trim().isEmpty) {
      emit(
        state.copyWith(
          submit: state.submit.toFailed(
            fault: UnknownFault(
              'Invalid review details. Please try again.',
              StackTrace.current,
            ),
          ),
        ),
      );
      return false;
    }

    final trimmedComment = comment.trim();
    if (rating < 1 || rating > 5) {
      emit(
        state.copyWith(
          submit: state.submit.toFailed(
            fault: UnknownFault(
              'Please select a rating between 1 and 5 stars.',
              StackTrace.current,
            ),
          ),
        ),
      );
      return false;
    }

    if (trimmedComment.length < minCommentLength) {
      emit(
        state.copyWith(
          submit: state.submit.toFailed(
            fault: UnknownFault(
              'Please enter a review of at least $minCommentLength characters.',
              StackTrace.current,
            ),
          ),
        ),
      );
      return false;
    }

    if (trimmedComment.length > maxCommentLength) {
      emit(
        state.copyWith(
          submit: state.submit.toFailed(
            fault: UnknownFault(
              'Review cannot exceed $maxCommentLength characters.',
              StackTrace.current,
            ),
          ),
        ),
      );
      return false;
    }

    emit(state.copyWith(submit: state.submit.toLoading()));

    try {
      final now = _clock();
      final existing = state.userReviewFor(place.id, userId);
      final review = PlaceReview(
        id: PlaceReview.docId(place.id, userId),
        placeId: place.id,
        placeName: place.name,
        userId: userId,
        userName: userName.trim().isEmpty ? 'Student' : userName.trim(),
        userPhotoUrl: userPhotoUrl,
        rating: rating,
        comment: trimmedComment,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      final saved = await _repo.upsertReview(
        review,
        isEdit: existing != null,
      );
      if (isClosed) return true;

      final existingList = state.reviewsFor(place.id);
      final updatedList = [
        saved,
        ...existingList.where((r) => r.userId != userId),
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      final nextReviews = Map<String, List<PlaceReview>>.from(
        state.reviewsByPlace,
      );
      nextReviews[place.id] = updatedList;

      emit(
        state.copyWith(
          reviewsByPlace: nextReviews,
          submit: state.submit.toSuccess(data: saved),
        ),
      );

      unawaited(
        _analytics.logEvent('place_review_submitted', {
          'place_id': place.id,
          'rating': rating,
          'is_edit': existing != null ? 1 : 0,
        }),
      );
      return true;
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(submit: state.submit.toFailed(fault: f)));
      }
      return false;
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            submit: state.submit.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
      return false;
    }
  }

  Future<bool> deleteReview({
    required String placeId,
    required String userId,
  }) async {
    final previousMap = Map<String, List<PlaceReview>>.from(
      state.reviewsByPlace,
    );
    final updatedList = state
        .reviewsFor(placeId)
        .where((r) => r.userId != userId)
        .toList();
    final optimisticMap = Map<String, List<PlaceReview>>.from(previousMap);
    optimisticMap[placeId] = updatedList;

    emit(
      state.copyWith(
        reviewsByPlace: optimisticMap,
        delete: state.delete.toLoading(),
      ),
    );

    try {
      await _repo.deleteReview(placeId: placeId, userId: userId);
      if (!isClosed) {
        emit(state.copyWith(delete: state.delete.toSuccess()));
      }
      unawaited(
        _analytics.logEvent('place_review_deleted', {'place_id': placeId}),
      );
      return true;
    } on Fault catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            reviewsByPlace: previousMap,
            delete: state.delete.toFailed(fault: f),
          ),
        );
      }
      return false;
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            reviewsByPlace: previousMap,
            delete: state.delete.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
      return false;
    }
  }
}

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:detox/features/core/reviews/models/place_review.dart';
import 'package:detox/services/cache/ttl_cache.dart';
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/firebase/collections.dart';
import 'package:detox/services/firebase/firestore_write_helper.dart';
import 'package:detox/services/firebase/performance.dart';
import 'package:detox/services/logging/app_log.dart';

/// Tier B consolidated repository for student ratings & reviews (`reviews/{placeId}_{uid}`).
class ReviewsRepo {
  static ReviewsRepo _instance = ReviewsRepo._();
  final bool _isTest;

  ReviewsRepo._() : _isTest = false;

  @visibleForTesting
  ReviewsRepo.test() : _isTest = true;

  static ReviewsRepo get ins => _instance;

  @visibleForTesting
  static set ins(ReviewsRepo repo) => _instance = repo;

  final TtlCache<String, List<PlaceReview>> _placeReviewsCache = TtlCache(
    defaultTtl: const Duration(minutes: 3),
  );

  CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection(Collections.reviews);

  Future<List<PlaceReview>> fetchReviewsForPlace(
    String placeId, {
    bool forceRefresh = false,
  }) async {
    if (_isTest) return const [];

    return AppPerformance.trace<List<PlaceReview>>(
      name: 'reviews_fetch_place_duration',
      attributes: {'force_refresh': '$forceRefresh'},
      action: (trace) async {
        if (!forceRefresh) {
          final cached = _placeReviewsCache.get(placeId);
          if (cached != null) {
            trace?.setMetric('cache_hit', 1);
            trace?.setMetric('item_count', cached.length);
            return cached;
          }
        }

        try {
          QuerySnapshot<Map<String, dynamic>> snap;
          try {
            snap = await _collection
                .where('placeId', isEqualTo: placeId)
                .orderBy('updatedAt', descending: true)
                .limit(50)
                .get();
          } on FirebaseException catch (e) {
            if (e.code != 'failed-precondition') rethrow;
            'Reviews composite index missing; using client-side sort fallback.'
                .appLog(tag: 'REVIEWS', level: AppLogLevel.warning);
            snap = await _collection
                .where('placeId', isEqualTo: placeId)
                .limit(50)
                .get();
          }

          final reviews = snap.docs.map(_fromDoc).toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
          _placeReviewsCache.set(placeId, reviews);
          trace?.setMetric('item_count', reviews.length);
          return reviews;
        } on FirebaseException catch (e, st) {
          throw FirebaseFault.fromFirebase(e, st);
        } catch (e, st) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, st);
        }
      },
    );
  }

  Future<PlaceReview> upsertReview(
    PlaceReview review, {
    bool isEdit = false,
  }) async {
    if (_isTest) return review;
    return AppPerformance.trace<PlaceReview>(
      name: 'reviews_upsert_duration',
      action: (_) async {
        try {
          final docId = PlaceReview.docId(review.placeId, review.userId);
          final safePhotoUrl = _sanitizeHttpUrl(review.userPhotoUrl);
          final canonical = review.copyWith(
            id: docId,
            userPhotoUrl: safePhotoUrl,
          );

          if (isEdit) {
            // Preserve createdAt/userId/placeId on edit to satisfy firestore.rules immutability.
            await runOptimisticWrite(
              () => _collection.doc(docId).update({
                'placeName': canonical.placeName,
                'userName': canonical.userName,
                'userPhotoUrl': canonical.userPhotoUrl,
                'rating': canonical.rating,
                'comment': canonical.comment,
                'updatedAt': Timestamp.fromDate(canonical.updatedAt),
              }),
              tag: 'REVIEWS',
            );
          } else {
            final payload = <String, dynamic>{
              ...canonical.toJson(),
              'createdAt': Timestamp.fromDate(canonical.createdAt),
              'updatedAt': Timestamp.fromDate(canonical.updatedAt),
            };
            await runOptimisticWrite(
              () => _collection.doc(docId).set(payload),
              tag: 'REVIEWS',
            );
          }

          _placeReviewsCache.invalidate(canonical.placeId);
          return canonical;
        } on FirebaseException catch (e, st) {
          throw FirebaseFault.fromFirebase(e, st);
        } catch (e, st) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, st);
        }
      },
    );
  }

  Future<void> deleteReview({
    required String placeId,
    required String userId,
  }) async {
    if (_isTest) return;
    await AppPerformance.trace<void>(
      name: 'reviews_delete_duration',
      action: (_) async {
        try {
          final docId = PlaceReview.docId(placeId, userId);
          await runOptimisticWrite(
            () => _collection.doc(docId).delete(),
            tag: 'REVIEWS',
          );
          _placeReviewsCache.invalidate(placeId);
        } on FirebaseException catch (e, st) {
          throw FirebaseFault.fromFirebase(e, st);
        } catch (e, st) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, st);
        }
      },
    );
  }

  String? _sanitizeHttpUrl(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('https://') || trimmed.startsWith('http://')) {
      return trimmed.length <= 2048 ? trimmed : null;
    }
    return null;
  }

  PlaceReview _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data());
    data['id'] ??= doc.id;
    data['createdAt'] = _parseTimestampIso(data['createdAt']);
    data['updatedAt'] = _parseTimestampIso(
      data['updatedAt'] ?? data['createdAt'],
    );
    return PlaceReview.fromJson(data);
  }

  String _parseTimestampIso(Object? raw) {
    if (raw is Timestamp) return raw.toDate().toIso8601String();
    if (raw is String && raw.isNotEmpty) return raw;
    return DateTime.now().toIso8601String();
  }
}

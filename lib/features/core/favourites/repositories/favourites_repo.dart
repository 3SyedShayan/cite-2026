import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:detox/features/core/favourites/models/favourite_place.dart';
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/firebase/collections.dart';
import 'package:detox/services/firebase/firestore_write_helper.dart';
import 'package:detox/services/firebase/performance.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';

/// Tier B consolidated repository for per-account saved study places.
class FavouritesRepo {
  static FavouritesRepo _instance = FavouritesRepo._();
  final bool _isTest;

  FavouritesRepo._() : _isTest = false;

  @visibleForTesting
  FavouritesRepo.test() : _isTest = true;

  static FavouritesRepo get ins => _instance;

  @visibleForTesting
  static set ins(FavouritesRepo repo) => _instance = repo;

  static final RegExp _placesMediaRegex = RegExp(
    r'^https://places\.googleapis\.com/v1/(.+)/media',
  );

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      FirebaseFirestore.instance
          .collection(Collections.users)
          .doc(uid)
          .collection(Collections.favourites);

  Stream<List<FavouritePlace>> observeFavourites(String uid) {
    if (_isTest) return const Stream.empty();
    return _collection(uid)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snap) {
          SyncStatusTracker.ins.reportSnapshot(
            isFromCache: snap.metadata.isFromCache,
            hasPendingWrites: snap.metadata.hasPendingWrites,
          );
          return snap.docs.map(_fromDoc).toList();
        })
        .handleError((Object e, StackTrace st) {
          SyncStatusTracker.ins.reportError();
          if (e is FirebaseException) {
            throw FirebaseFault.fromFirebase(e, st);
          }
          throw Fault.fromObjectAndStackTrace(e, st);
        });
  }

  Future<void> saveFavourite(String uid, FavouritePlace place) async {
    if (_isTest) return;
    await AppPerformance.trace<void>(
      name: 'favourites_save_duration',
      action: (_) async {
        try {
          // Field keys strictly align with firestore.rules `isValidFavourite`.
          final photoUrl = (place.photoName != null &&
                  place.photoName!.trim().isNotEmpty)
              ? 'https://places.googleapis.com/v1/${place.photoName}/media?maxWidthPx=600'
              : null;

          final payload = <String, dynamic>{
            'placeId': place.placeId,
            'name': place.name,
            'category': place.category.name,
            'address': place.address,
            'lat': place.lat,
            'lng': place.lng,
            'photoUrl': photoUrl,
            'rating': place.googleRating,
            'savedAt': Timestamp.fromDate(place.savedAt),
          };
          await runOptimisticWrite(
            () => _collection(uid).doc(place.placeId).set(payload),
            tag: 'FAVOURITES',
          );
        } on FirebaseException catch (e, st) {
          throw FirebaseFault.fromFirebase(e, st);
        } catch (e, st) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, st);
        }
      },
    );
  }

  Future<void> removeFavourite(String uid, String placeId) async {
    if (_isTest) return;
    await AppPerformance.trace<void>(
      name: 'favourites_remove_duration',
      action: (_) async {
        try {
          await runOptimisticWrite(
            () => _collection(uid).doc(placeId).delete(),
            tag: 'FAVOURITES',
          );
        } on FirebaseException catch (e, st) {
          throw FirebaseFault.fromFirebase(e, st);
        } catch (e, st) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, st);
        }
      },
    );
  }

  FavouritePlace _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data());
    data['placeId'] ??= doc.id;
    data['googleRating'] ??= data['rating'];

    if (data['photoName'] == null && data['photoUrl'] is String) {
      final match = _placesMediaRegex.firstMatch(data['photoUrl'] as String);
      if (match != null) {
        data['photoName'] = match.group(1);
      }
    }

    final rawSavedAt = data['savedAt'];
    if (rawSavedAt is Timestamp) {
      data['savedAt'] = rawSavedAt.toDate().toIso8601String();
    } else if (rawSavedAt == null) {
      data['savedAt'] = DateTime.now().toIso8601String();
    }
    return FavouritePlace.fromJson(data);
  }
}

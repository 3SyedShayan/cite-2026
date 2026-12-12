import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/leaderboard/models/leaderboard_entry.dart';
import 'package:detox/features/core/leaderboard/models/rank_summary.dart';
import 'package:detox/services/firebase/collections.dart';
import 'package:detox/services/firebase/firebase_config.dart';
import 'package:detox/services/firebase/firestore_write_helper.dart';
import 'package:detox/services/firebase/performance.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';

/// Snapshot batch emitted by [LeaderboardRepo.observeTopWeeklyMembers].
class LeaderboardLivePage {
  final List<LeaderboardEntry> entries;
  final DocumentSnapshot? lastDoc;
  final bool hasMore;
  final bool isFromCache;

  const LeaderboardLivePage({
    required this.entries,
    required this.lastDoc,
    required this.hasMore,
    required this.isFromCache,
  });
}

/// Tier B compact repository for single-university membership and weekly rankings.
class LeaderboardRepo {
  static LeaderboardRepo _instance = LeaderboardRepo._();
  final bool _isTest;

  LeaderboardRepo._() : _isTest = false;
  factory LeaderboardRepo() => _instance;

  @visibleForTesting
  LeaderboardRepo.test() : _isTest = true;

  static LeaderboardRepo get ins => _instance;

  @visibleForTesting
  static set ins(LeaderboardRepo repo) => _instance = repo;

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _membersCol(String communityId) =>
      _firestore
          .collection(Collections.communities)
          .doc(communityId)
          .collection(Collections.members);

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(Collections.users).doc(uid);

  /// Atomically joins, switches, or leaves a university community.
  Future<void> switchUniversity({
    required String uid,
    required String? oldCommunityId,
    required String? newCommunityId,
    Map<String, dynamic>? memberPayload,
  }) async {
    if (_isTest) return;
    await AppPerformance.trace<void>(
      name: 'leaderboard_switch_university',
      action: (_) async {
        try {
          final batch = _firestore.batch();

          if (oldCommunityId != null &&
              oldCommunityId.isNotEmpty &&
              oldCommunityId != newCommunityId) {
            batch.delete(_membersCol(oldCommunityId).doc(uid));
          }

          if (newCommunityId != null &&
              newCommunityId.isNotEmpty &&
              memberPayload != null) {
            final payload = Map<String, dynamic>.from(memberPayload)
              ..['joinedAt'] = FieldValue.serverTimestamp()
              ..['updatedAt'] = FieldValue.serverTimestamp();
            batch.set(
              _membersCol(newCommunityId).doc(uid),
              payload,
              SetOptions(merge: true),
            );
          }

          batch.set(
            _userDoc(uid),
            {
              'communityId': newCommunityId,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );

          await runOptimisticWrite(
            () => batch.commit(),
            tag: 'LEADERBOARD_SWITCH',
          );
        } on FirebaseException catch (e, s) {
          throw FirebaseFault.fromFirebase(e, s);
        } catch (e, s) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, s);
        }
      },
    );
  }

  /// Computes exact weekly rank and total university members using 2 `count()` queries.
  Future<RankSummary> fetchRankSummary({
    required String communityId,
    required String uid,
    required String weeklyKey,
    required int myWeeklyPoints,
    required bool isActiveThisWeek,
  }) async {
    if (_isTest) {
      return RankSummary(
        communityId: communityId,
        weeklyKey: weeklyKey,
        myRank: 1,
        totalMembers: 1,
        myWeeklyPoints: myWeeklyPoints,
        isActiveThisWeek: isActiveThisWeek,
      );
    }

    return AppPerformance.trace<RankSummary>(
      name: 'leaderboard_fetch_rank_summary',
      action: (_) async {
        try {
          final members = _membersCol(communityId);
          final totalAgg = await members
              .count()
              .get()
              .timeout(FirebaseConfig.queryTimeout);

          final effectiveWeeklyPoints = isActiveThisWeek ? myWeeklyPoints : 0;
          final higherAgg = await members
              .where('weeklyKey', isEqualTo: weeklyKey)
              .where('weeklyPoints', isGreaterThan: effectiveWeeklyPoints)
              .count()
              .get()
              .timeout(FirebaseConfig.queryTimeout);

          final totalMembers = totalAgg.count ?? 0;
          final higherCount = higherAgg.count ?? 0;
          final safeTotal = totalMembers < 1 ? 1 : totalMembers;

          return RankSummary(
            communityId: communityId,
            weeklyKey: weeklyKey,
            myRank: higherCount + 1,
            totalMembers: safeTotal,
            myWeeklyPoints: effectiveWeeklyPoints,
            isActiveThisWeek: isActiveThisWeek && effectiveWeeklyPoints > 0,
          );
        } on FirebaseException catch (e, s) {
          throw FirebaseFault.fromFirebase(e, s);
        } catch (e, s) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, s);
        }
      },
    );
  }

  /// Streams the live Top-[limit] students for Monday-start [weeklyKey].
  Stream<LeaderboardLivePage> observeTopWeeklyMembers({
    required String communityId,
    required String weeklyKey,
    int limit = 50,
  }) {
    if (_isTest) return const Stream.empty();
    return _membersCol(communityId)
        .where('weeklyKey', isEqualTo: weeklyKey)
        .orderBy('weeklyPoints', descending: true)
        .orderBy('updatedAt', descending: false)
        .limit(limit)
        .snapshots()
        .map((snap) {
          SyncStatusTracker.ins.reportSnapshot(
            isFromCache: snap.metadata.isFromCache,
            hasPendingWrites: snap.metadata.hasPendingWrites,
          );
          final entries = snap.docs
              .map((doc) => _parseEntry(doc.id, doc.data()))
              .toList();
          return LeaderboardLivePage(
            entries: entries,
            lastDoc: snap.docs.isEmpty ? null : snap.docs.last,
            hasMore: snap.docs.length >= limit,
            isFromCache: snap.metadata.isFromCache,
          );
        });
  }

  /// Fetches additional weekly leaderboard rows beyond the live Top-50 window.
  Future<PaginatedList<LeaderboardEntry>> fetchMoreWeeklyMembers({
    required String communityId,
    required String weeklyKey,
    required DocumentSnapshot cursor,
    int limit = 30,
  }) async {
    if (_isTest) return const PaginatedList<LeaderboardEntry>.def();
    return AppPerformance.trace<PaginatedList<LeaderboardEntry>>(
      name: 'leaderboard_fetch_more',
      action: (trace) async {
        try {
          final snapshot = await _membersCol(communityId)
              .where('weeklyKey', isEqualTo: weeklyKey)
              .orderBy('weeklyPoints', descending: true)
              .orderBy('updatedAt', descending: false)
              .startAfterDocument(cursor)
              .limit(limit)
              .get()
              .timeout(FirebaseConfig.queryTimeout);

          final items = snapshot.docs
              .map((doc) => _parseEntry(doc.id, doc.data()))
              .toList();
          trace?.setMetric('item_count', items.length);

          return PaginatedList<LeaderboardEntry>(
            items: items,
            hasMore: snapshot.docs.length >= limit,
            cursor: snapshot.docs.isEmpty ? cursor : snapshot.docs.last,
          );
        } on FirebaseException catch (e, s) {
          throw FirebaseFault.fromFirebase(e, s);
        } catch (e, s) {
          if (e is Fault) rethrow;
          throw Fault.fromObjectAndStackTrace(e, s);
        }
      },
    );
  }

  LeaderboardEntry _parseEntry(String uid, Map<String, dynamic> raw) {
    final normalized = Map<String, dynamic>.from(raw);
    normalized['uid'] ??= uid;
    final updatedAt = normalized['updatedAt'];
    if (updatedAt is Timestamp) {
      normalized['updatedAt'] = updatedAt.toDate().toIso8601String();
    }
    return LeaderboardEntry.fromJson(normalized);
  }
}

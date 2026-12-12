part of 'rewards_repo.dart';

class _RewardsDataProvider {
  static FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  static DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(Collections.users).doc(uid);

  static CollectionReference<Map<String, dynamic>> _eventsCol(String uid) =>
      _userDoc(uid).collection(Collections.pointEvents);

  static DocumentReference<Map<String, dynamic>> _sessionDoc(
    String uid,
    String sessionId,
  ) => _userDoc(uid).collection(Collections.sessions).doc(sessionId);

  static DocumentReference<Map<String, dynamic>> _memberDoc(
    String communityId,
    String uid,
  ) => _firestore
      .collection(Collections.communities)
      .doc(communityId)
      .collection(Collections.members)
      .doc(uid);

  static Stream<Map<String, dynamic>?> observeUserDoc(String uid) {
    return _userDoc(uid).snapshots().map((snap) {
      SyncStatusTracker.ins.reportSnapshot(
        isFromCache: snap.metadata.isFromCache,
        hasPendingWrites: snap.metadata.hasPendingWrites,
      );
      if (!snap.exists) return null;
      return snap.data();
    });
  }

  static Future<void> commitPlan({
    required String uid,
    required RewardPlan plan,
  }) async {
    try {
      final events = plan.events;
      final profile = plan.updatedProfile;
      final levelInfo = LevelCalculator.fromTotalPoints(profile.totalPoints);
      final topBadgeId = BadgeEvaluator.selectTopBadgeId(profile.unlockedBadges);

      // Chunk extra point_events if a large starter backfill approaches the 500-op ceiling.
      const maxEventsInFinalBatch = 400;
      if (events.length > maxEventsInFinalBatch) {
        final overflowCount = events.length - maxEventsInFinalBatch;
        for (var i = 0; i < overflowCount; i += maxEventsInFinalBatch) {
          final end = (i + maxEventsInFinalBatch < overflowCount)
              ? i + maxEventsInFinalBatch
              : overflowCount;
          final chunkBatch = _firestore.batch();
          for (var j = i; j < end; j++) {
            final ev = events[j];
            chunkBatch.set(
              _eventsCol(uid).doc(ev.id),
              _RewardsParser.serializeEvent(ev),
            );
          }
          await runOptimisticWrite(
            () => chunkBatch.commit(),
            tag: 'REWARDS_BACKFILL',
          );
        }
      }

      final batch = _firestore.batch();
      final tailStart = events.length > maxEventsInFinalBatch
          ? events.length - maxEventsInFinalBatch
          : 0;
      for (var i = tailStart; i < events.length; i++) {
        final ev = events[i];
        batch.set(
          _eventsCol(uid).doc(ev.id),
          _RewardsParser.serializeEvent(ev),
        );
      }

      batch.set(
        _userDoc(uid),
        _RewardsParser.serializeProfileUpdate(profile),
        SetOptions(merge: true),
      );

      if (plan.sessionId != null && plan.sessionPointsAwarded > 0) {
        batch.set(
          _sessionDoc(uid, plan.sessionId!),
          {'pointsAwarded': plan.sessionPointsAwarded},
          SetOptions(merge: true),
        );
      }

      final communityId = profile.communityId;
      if (communityId != null && communityId.isNotEmpty) {
        batch.set(
          _memberDoc(communityId, uid),
          {
            'uid': uid,
            'displayName': profile.displayName ?? 'Student',
            'photoUrl': profile.photoUrl,
            'totalPoints': profile.totalPoints,
            'weeklyPoints': profile.weeklyPoints,
            'weeklyKey': profile.weeklyKey,
            'level': levelInfo.level,
            'rankTitle': levelInfo.rankTitle,
            'currentStreak': profile.currentStreak,
            'topBadgeId': topBadgeId,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      await runOptimisticWrite(() => batch.commit(), tag: 'REWARDS_GRANT');
    } on FirebaseException catch (e, s) {
      throw FirebaseFault.fromFirebase(e, s);
    } catch (e, s) {
      if (e is Fault) rethrow;
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  static Future<PaginatedList<PointEvent>> fetchEventsPage({
    required String uid,
    required int limit,
    DocumentSnapshot? cursor,
  }) async {
    try {
      var query = _eventsCol(uid)
          .orderBy('createdAt', descending: true)
          .limit(limit);
      if (cursor != null) {
        query = query.startAfterDocument(cursor);
      }

      final snapshot = await query.get().timeout(FirebaseConfig.queryTimeout);
      final items = snapshot.docs
          .map((doc) => _RewardsParser.parseEvent(doc.id, doc.data()))
          .toList();

      return PaginatedList<PointEvent>(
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
  }
}

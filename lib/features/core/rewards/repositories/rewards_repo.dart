import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/domain/badge_evaluator.dart';
import 'package:detox/features/core/rewards/domain/level_calculator.dart';
import 'package:detox/features/core/rewards/domain/points_calculator.dart';
import 'package:detox/features/core/rewards/models/point_event.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';
import 'package:detox/services/firebase/collections.dart';
import 'package:detox/services/firebase/firebase_config.dart';
import 'package:detox/services/firebase/firestore_write_helper.dart';
import 'package:detox/services/firebase/performance.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';

part 'rewards_data_provider.dart';
part 'rewards_parser.dart';

/// Tier A repository facade for user rewards, XP ledger, and profile sync.
class RewardsRepo {
  static RewardsRepo _instance = RewardsRepo._();
  final bool _isTest;

  RewardsRepo._() : _isTest = false;
  factory RewardsRepo() => _instance;

  @visibleForTesting
  RewardsRepo.test() : _isTest = true;

  static RewardsRepo get ins => _instance;

  @visibleForTesting
  static set ins(RewardsRepo repo) => _instance = repo;

  /// Streams reward profile fields from `users/{uid}`.
  Stream<RewardProfile?> observeProfile(String uid) {
    if (_isTest) return const Stream.empty();
    return _RewardsDataProvider.observeUserDoc(uid).map((raw) {
      if (raw == null) return null;
      return _RewardsParser.parseProfile(uid, raw);
    });
  }

  /// Atomically persists XP events, updated `users/{uid}`, optional session
  /// `pointsAwarded`, and optional single-university leaderboard member row.
  Future<void> commitRewardPlan({
    required String uid,
    required RewardPlan plan,
  }) async {
    if (_isTest || !plan.hasChanges) return;
    await AppPerformance.trace<void>(
      name: 'rewards_commit_grant',
      attributes: {'event_count': '${plan.events.length}'},
      action: (_) => _RewardsDataProvider.commitPlan(uid: uid, plan: plan),
    );
  }

  /// Fetches a cursor-paginated page of `users/{uid}/point_events`.
  Future<PaginatedList<PointEvent>> fetchPointEventsPage({
    required String uid,
    int limit = 20,
    DocumentSnapshot? cursor,
  }) async {
    if (_isTest) return const PaginatedList<PointEvent>.def();
    return AppPerformance.trace<PaginatedList<PointEvent>>(
      name: 'rewards_fetch_history_page',
      action: (trace) async {
        final page = await _RewardsDataProvider.fetchEventsPage(
          uid: uid,
          limit: limit,
          cursor: cursor,
        );
        trace?.setMetric('item_count', page.items.length);
        return page;
      },
    );
  }
}

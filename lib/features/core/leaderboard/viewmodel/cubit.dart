import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/models/auth_user.dart';
import 'package:detox/features/core/leaderboard/models/leaderboard_entry.dart';
import 'package:detox/features/core/leaderboard/models/rank_summary.dart';
import 'package:detox/features/core/leaderboard/repositories/leaderboard_repo.dart';
import 'package:detox/features/core/rewards/domain/badge_evaluator.dart';
import 'package:detox/features/core/rewards/domain/level_calculator.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class LeaderboardCubit extends Cubit<LeaderboardState> {
  static LeaderboardCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<LeaderboardCubit>(context, listen: listen);

  static LeaderboardCubit? maybeOf(
    BuildContext context, [
    bool listen = false,
  ]) {
    try {
      return BlocProvider.of<LeaderboardCubit>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  static const int _liveTopLimit = 50;
  static const int _pageSize = 30;

  final LeaderboardRepo _repo;
  final DateTime Function() _clock;
  final AnalyticsService _analytics;

  StreamSubscription<LeaderboardLivePage>? _liveSub;
  String? _uid;
  int _myWeeklyPoints = 0;
  bool _isActiveThisWeek = false;

  LeaderboardCubit({
    LeaderboardRepo? repo,
    DateTime Function()? clock,
    AnalyticsService? analytics,
    SignOutCleanupRegistry? cleanupRegistry,
  }) : _repo = repo ?? LeaderboardRepo.ins,
       _clock = clock ?? DateTime.now,
       _analytics = analytics ?? AnalyticsService.ins,
       super(LeaderboardState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
  }

  Future<void> _clearOnSignOut() async {
    await detachLiveLeaderboard();
    _uid = null;
    _myWeeklyPoints = 0;
    _isActiveThisWeek = false;
    if (!isClosed) {
      emit(LeaderboardState.def());
    }
  }

  /// Syncs university membership and weekly XP from [RewardsCubit], refreshing
  /// the lightweight `count()` rank summary when relevant fields change.
  Future<void> syncCommunity({
    required String uid,
    required String? communityId,
    required int totalWeeklyPoints,
    required String? profileWeeklyKey,
  }) async {
    final currentWeek = WeekKeyCalculator.fromDate(_clock());
    final activeThisWeek =
        profileWeeklyKey == currentWeek && totalWeeklyPoints > 0;
    final effectiveWeekly = activeThisWeek ? totalWeeklyPoints : 0;

    final communityChanged =
        _uid != uid || state.communityId != communityId || state.weeklyKey != currentWeek;
    final pointsChanged =
        _myWeeklyPoints != effectiveWeekly || _isActiveThisWeek != activeThisWeek;

    _uid = uid;
    _myWeeklyPoints = effectiveWeekly;
    _isActiveThisWeek = activeThisWeek;

    if (communityId == null || communityId.isEmpty) {
      if (state.isLiveAttached) {
        await detachLiveLeaderboard();
      }
      if (!isClosed &&
          (state.communityId != null || state.rankSummary != null)) {
        emit(
          state.copyWith(
            clearCommunityId: true,
            weeklyKey: currentWeek,
            clearRankSummary: true,
            topEntries: const [],
            clearTopCursor: true,
            hasMoreAfterTop: false,
            extraEntries: const PaginatedList<LeaderboardEntry>.def(),
          ),
        );
      }
      return;
    }

    if (communityChanged && !isClosed) {
      emit(
        state.copyWith(
          communityId: communityId,
          weeklyKey: currentWeek,
        ),
      );
    }

    if (communityChanged || pointsChanged || state.rankSummary == null) {
      await refreshRankSummary();
      if (communityChanged && state.isLiveAttached) {
        await attachLiveLeaderboard();
      }
    }
  }

  /// Joins, switches, or leaves a university from the Rank Card picker or Settings dropdown.
  Future<void> selectUniversity({
    required String uid,
    required String? newCommunityId,
    RewardProfile? profile,
    AuthUser? authUser,
  }) async {
    final oldCommunityId = state.communityId;
    if (oldCommunityId == newCommunityId) return;

    _uid = uid;
    final currentWeek = WeekKeyCalculator.fromDate(_clock());
    final isSameWeek = profile?.weeklyKey == currentWeek;
    final weeklyPts = isSameWeek ? (profile?.weeklyPoints ?? 0) : 0;
    final totalPts = profile?.totalPoints ?? 0;
    final levelInfo = LevelCalculator.fromTotalPoints(totalPts);
    final topBadgeId = BadgeEvaluator.selectTopBadgeId(
      profile?.unlockedBadges ?? const [],
    );

    final normalizedNewId = (newCommunityId == null || newCommunityId.isEmpty)
        ? null
        : newCommunityId;

    Map<String, dynamic>? memberPayload;
    if (normalizedNewId != null) {
      memberPayload = {
        'uid': uid,
        'displayName':
            profile?.displayName ?? authUser?.displayName ?? 'Student',
        'photoUrl': profile?.photoUrl ?? authUser?.photoUrl,
        'totalPoints': totalPts,
        'weeklyPoints': weeklyPts,
        'weeklyKey': currentWeek,
        'level': levelInfo.level,
        'rankTitle': levelInfo.rankTitle,
        'currentStreak': profile?.currentStreak ?? 0,
        'topBadgeId': topBadgeId,
      };
    }

    emit(
      state.copyWith(switchUniversity: state.switchUniversity.toLoading()),
    );

    try {
      await _repo.switchUniversity(
        uid: uid,
        oldCommunityId: oldCommunityId,
        newCommunityId: normalizedNewId,
        memberPayload: memberPayload,
      );

      unawaited(
        _analytics.logEvent('university_changed', {
          'community_id': normalizedNewId ?? 'none',
        }),
      );

      _myWeeklyPoints = weeklyPts;
      _isActiveThisWeek = weeklyPts > 0;

      if (!isClosed) {
        emit(
          state.copyWith(
            communityId: normalizedNewId,
            clearCommunityId: normalizedNewId == null,
            weeklyKey: currentWeek,
            clearRankSummary: normalizedNewId == null,
            topEntries: const [],
            clearTopCursor: true,
            hasMoreAfterTop: false,
            extraEntries: const PaginatedList<LeaderboardEntry>.def(),
            switchUniversity: state.switchUniversity.toSuccess(),
          ),
        );
      }

      if (normalizedNewId != null) {
        await refreshRankSummary();
        if (state.isLiveAttached) {
          await attachLiveLeaderboard();
        }
      } else if (state.isLiveAttached) {
        await detachLiveLeaderboard();
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(
          state.copyWith(
            switchUniversity: state.switchUniversity.toFailed(fault: f),
          ),
        );
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            switchUniversity: state.switchUniversity.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  /// Refreshes the lightweight `count()` summary shown on [UniversityRankCard].
  Future<void> refreshRankSummary() async {
    final uid = _uid;
    final communityId = state.communityId;
    if (uid == null || uid.isEmpty || communityId == null || communityId.isEmpty) {
      return;
    }

    final currentWeek = WeekKeyCalculator.fromDate(_clock());
    emit(state.copyWith(fetchRank: state.fetchRank.toLoading()));

    try {
      final summary = await _repo.fetchRankSummary(
        communityId: communityId,
        uid: uid,
        weeklyKey: currentWeek,
        myWeeklyPoints: _myWeeklyPoints,
        isActiveThisWeek: _isActiveThisWeek,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            weeklyKey: currentWeek,
            rankSummary: summary,
            fetchRank: state.fetchRank.toSuccess(data: summary),
          ),
        );
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(fetchRank: state.fetchRank.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            fetchRank: state.fetchRank.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  /// Attaches the bounded Top-50 live stream while [LeaderboardScreen] is open.
  Future<void> attachLiveLeaderboard() async {
    final communityId = state.communityId;
    if (communityId == null || communityId.isEmpty) return;

    await _liveSub?.cancel();
    if (isClosed) return;

    final currentWeek = WeekKeyCalculator.fromDate(_clock());
    emit(
      state.copyWith(
        weeklyKey: currentWeek,
        isLiveAttached: true,
        fetchBoard: state.fetchBoard.toLoading(),
        extraEntries: const PaginatedList<LeaderboardEntry>.def(),
      ),
    );

    _liveSub = _repo
        .observeTopWeeklyMembers(
          communityId: communityId,
          weeklyKey: currentWeek,
          limit: _liveTopLimit,
        )
        .listen(
          (page) {
            if (isClosed) return;
            emit(
              state.copyWith(
                topEntries: page.entries,
                topCursor: page.lastDoc,
                clearTopCursor: page.lastDoc == null,
                hasMoreAfterTop: page.hasMore,
                isFromCache: page.isFromCache,
                fetchBoard: state.fetchBoard.toSuccess(data: page.entries),
              ),
            );
          },
          onError: (Object e, StackTrace s) {
            'Error observing live leaderboard: $e\n$s'.appLog(
              tag: 'LEADERBOARD',
              level: AppLogLevel.error,
            );
            if (!isClosed) {
              final fault =
                  e is Fault ? e : Fault.fromObjectAndStackTrace(e, s);
              emit(
                state.copyWith(
                  fetchBoard: state.fetchBoard.toFailed(fault: fault),
                ),
              );
            }
          },
        );
  }

  /// Cancels the live leaderboard listener when leaving [LeaderboardScreen].
  Future<void> detachLiveLeaderboard() async {
    await _liveSub?.cancel();
    _liveSub = null;
    if (!isClosed && state.isLiveAttached) {
      emit(state.copyWith(isLiveAttached: false));
    }
  }

  /// Fetches additional static cursor pages beyond the Top-50 live window.
  Future<void> loadMoreEntries() async {
    final communityId = state.communityId;
    if (communityId == null || communityId.isEmpty) return;
    if (!state.hasMoreAfterTop ||
        state.extraEntries.isLoadingMore ||
        state.fetchBoard.isLoading) {
      return;
    }

    final cursor = state.extraEntries.cursor ?? state.topCursor;
    if (cursor == null) return;

    emit(state.copyWith(extraEntries: state.extraEntries.toLoadingMore()));

    try {
      final page = await _repo.fetchMoreWeeklyMembers(
        communityId: communityId,
        weeklyKey: state.weeklyKey,
        cursor: cursor,
        limit: _pageSize,
      );
      if (isClosed) return;

      emit(
        state.copyWith(
          extraEntries: state.extraEntries.withAppended(
            newItems: page.items,
            nextCursor: page.cursor,
            hasMore: page.hasMore,
          ),
          hasMoreAfterTop: page.hasMore,
        ),
      );
    } catch (e, s) {
      'Failed loading more leaderboard entries: $e\n$s'.appLog(
        tag: 'LEADERBOARD',
        level: AppLogLevel.error,
      );
      if (!isClosed) {
        emit(state.copyWith(extraEntries: state.extraEntries.toFailedMore()));
      }
    }
  }

  @override
  Future<void> close() {
    unawaited(_liveSub?.cancel());
    return super.close();
  }
}

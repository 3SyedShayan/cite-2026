import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/badge_evaluator.dart';
import 'package:detox/features/core/rewards/domain/level_calculator.dart';
import 'package:detox/features/core/rewards/domain/points_calculator.dart';
import 'package:detox/features/core/rewards/domain/quest_evaluator.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';
import 'package:detox/features/core/rewards/models/badge_progress.dart';
import 'package:detox/features/core/rewards/models/daily_quest.dart';
import 'package:detox/features/core/rewards/models/level_info.dart';
import 'package:detox/features/core/rewards/models/point_event.dart';
import 'package:detox/features/core/rewards/models/reward_grant_result.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';
import 'package:detox/features/core/rewards/repositories/rewards_repo.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class RewardsCubit extends Cubit<RewardsState> {
  static RewardsCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<RewardsCubit>(context, listen: listen);

  static RewardsCubit? maybeOf(BuildContext context, [bool listen = false]) {
    try {
      return BlocProvider.of<RewardsCubit>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  final RewardsRepo _repo;
  final DateTime Function() _clock;
  final AnalyticsService _analytics;

  StreamSubscription<RewardProfile?>? _profileSub;
  String? _uid;
  List<FocusSessionRecord> _latestSessions = const [];
  int _latestDailyGoalMinutes = 60;
  final Set<String> _processedSessionIds = <String>{};
  bool _backfillAttempted = false;

  RewardsCubit({
    RewardsRepo? repo,
    DateTime Function()? clock,
    AnalyticsService? analytics,
    SignOutCleanupRegistry? cleanupRegistry,
  }) : _repo = repo ?? RewardsRepo.ins,
       _clock = clock ?? DateTime.now,
       _analytics = analytics ?? AnalyticsService.ins,
       super(RewardsState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
  }

  Future<void> _clearOnSignOut() async {
    await _profileSub?.cancel();
    _profileSub = null;
    _uid = null;
    _latestSessions = const [];
    _latestDailyGoalMinutes = 60;
    _processedSessionIds.clear();
    _backfillAttempted = false;
    if (!isClosed) {
      emit(RewardsState.def());
    }
  }

  /// Observes `users/{uid}` reward profile changes in real time.
  Future<void> startObserving(String uid) async {
    if (_uid == uid && _profileSub != null) return;
    _uid = uid;
    await _profileSub?.cancel();
    if (isClosed) return;

    emit(state.copyWith(fetch: state.fetch.toLoading()));

    _profileSub = _repo.observeProfile(uid).listen(
      (remoteProfile) {
        if (isClosed) return;
        final resolved = remoteProfile ?? RewardProfile(uid: uid);
        _emitEvaluatedProfile(resolved, markFetchSuccess: true);
        unawaited(_maybeRunStarterBackfill(resolved));
      },
      onError: (Object e, StackTrace s) {
        'Error observing rewards profile: $e\n$s'.appLog(
          tag: 'REWARDS',
          level: AppLogLevel.error,
        );
        if (!isClosed) {
          final fault = e is Fault ? e : Fault.fromObjectAndStackTrace(e, s);
          emit(state.copyWith(fetch: state.fetch.toFailed(fault: fault)));
        }
      },
    );
  }

  /// Updates evaluated badges & daily quests when focus sessions or daily goal change.
  void syncFromFocusSessions({
    required List<FocusSessionRecord> sessions,
    required int dailyGoalMinutes,
  }) {
    _latestSessions = sessions;
    _latestDailyGoalMinutes = dailyGoalMinutes;

    final profile = state.profile ?? RewardProfile(uid: _uid ?? '');
    _emitEvaluatedProfile(profile);

    if (state.profile != null) {
      unawaited(_maybeRunStarterBackfill(state.profile!));
    }
  }

  /// Evaluates and commits XP, quests, badges, and leaderboard sync for [session].
  Future<void> onFocusSessionCompleted({
    required FocusSessionRecord session,
    required List<FocusSessionRecord> allSessions,
    required int dailyGoalMinutes,
    bool isDebugSession = false,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    if (_processedSessionIds.contains(session.id)) return;
    _processedSessionIds.add(session.id);

    _latestSessions = allSessions;
    _latestDailyGoalMinutes = dailyGoalMinutes;

    final baseProfile = state.profile ?? RewardProfile(uid: uid);
    final now = _clock();
    final plan = PointsCalculator.planFocusCompletion(
      profile: baseProfile,
      session: session,
      allSessions: allSessions,
      dailyGoalMinutes: dailyGoalMinutes,
      now: now,
      isDebugSession: isDebugSession,
    );

    await _applyAndCommitPlan(uid: uid, plan: plan, emitCelebration: true);
  }

  /// Grants a test XP boost strictly in debug builds.
  Future<void> simulateDebugReward({int points = 100}) async {
    if (!kDebugMode) return;
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;

    final baseProfile = state.profile ?? RewardProfile(uid: uid);
    final plan = PointsCalculator.planDebugGrant(
      profile: baseProfile,
      points: points,
      now: _clock(),
    );
    await _applyAndCommitPlan(uid: uid, plan: plan, emitCelebration: true);
  }

  /// Loads initial or refreshed paginated XP history from `users/{uid}/point_events`.
  Future<void> loadHistory({bool refresh = false}) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;

    if (refresh || state.history.isEmpty) {
      emit(state.copyWith(fetchHistory: state.fetchHistory.toLoading()));
    }

    try {
      final page = await _repo.fetchPointEventsPage(uid: uid, limit: 20);
      if (isClosed) return;
      emit(
        state.copyWith(
          fetchHistory: state.fetchHistory.toSuccess(data: page),
          history: page,
        ),
      );
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(fetchHistory: state.fetchHistory.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            fetchHistory: state.fetchHistory.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  /// Loads the next cursor page of XP history events.
  Future<void> loadMoreHistory() async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    if (!state.history.hasMore ||
        state.history.isLoadingMore ||
        state.fetchHistory.isLoading) {
      return;
    }

    emit(state.copyWith(history: state.history.toLoadingMore()));

    try {
      final page = await _repo.fetchPointEventsPage(
        uid: uid,
        limit: 20,
        cursor: state.history.cursor,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          history: state.history.withAppended(
            newItems: page.items,
            nextCursor: page.cursor,
            hasMore: page.hasMore,
          ),
        ),
      );
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(history: state.history.toFailedMore()));
      }
    }
  }

  void acknowledgeCelebration() {
    if (!isClosed && state.pendingCelebration != null) {
      emit(state.copyWith(clearPendingCelebration: true));
    }
  }

  Future<void> _maybeRunStarterBackfill(RewardProfile profile) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;
    if (_backfillAttempted) return;
    if (profile.totalPoints > 0 || _latestSessions.isEmpty) return;

    _backfillAttempted = true;
    final plan = PointsCalculator.planBackfill(
      profile: profile,
      allSessions: _latestSessions,
      dailyGoalMinutes: _latestDailyGoalMinutes,
      now: _clock(),
    );
    if (!plan.hasChanges) return;

    await _applyAndCommitPlan(uid: uid, plan: plan, emitCelebration: false);
  }

  Future<void> _applyAndCommitPlan({
    required String uid,
    required RewardPlan plan,
    required bool emitCelebration,
  }) async {
    if (!isClosed) {
      emit(state.copyWith(grant: state.grant.toLoading()));
    }

    final updated = plan.updatedProfile;
    _emitEvaluatedProfile(
      updated,
      grantState: state.grant.toSuccess(data: plan.result),
      pendingCelebration:
          emitCelebration &&
                  (plan.result.pointsAwarded > 0 ||
                      plan.result.hasModalCelebration)
              ? plan.result
              : null,
    );

    try {
      await _repo.commitRewardPlan(uid: uid, plan: plan);
      _logAnalytics(plan.result);
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(grant: state.grant.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            grant: state.grant.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  void _emitEvaluatedProfile(
    RewardProfile profile, {
    bool markFetchSuccess = false,
    BlocState<RewardGrantResult>? grantState,
    RewardGrantResult? pendingCelebration,
  }) {
    if (isClosed) return;
    final now = _clock();
    final levelInfo = LevelCalculator.fromTotalPoints(profile.totalPoints);
    final badges = BadgeEvaluator.evaluateAll(
      profile: profile,
      sessions: _latestSessions,
      dailyGoalMinutes: _latestDailyGoalMinutes,
      asOf: now,
    );
    final quests = QuestEvaluator.evaluateForToday(
      profile: profile,
      sessions: _latestSessions,
      dailyGoalMinutes: _latestDailyGoalMinutes,
      now: now,
      minValidMinutes: PointsCalculator.minValidSessionMinutes,
    );

    emit(
      state.copyWith(
        profile: profile,
        levelInfo: levelInfo,
        badges: badges,
        dailyQuests: quests,
        fetch: markFetchSuccess
            ? state.fetch.toSuccess(data: profile)
            : state.fetch,
        grant: grantState ?? state.grant,
        pendingCelebration: pendingCelebration ?? state.pendingCelebration,
      ),
    );
  }

  void _logAnalytics(RewardGrantResult result) {
    if (result.pointsAwarded > 0) {
      unawaited(
        _analytics.logEvent('points_awarded', {
          'points': result.pointsAwarded,
          'event_count': result.events.length,
        }),
      );
    }
    if (result.leveledUp) {
      unawaited(
        _analytics.logEvent('level_up', {
          'new_level': result.newLevelInfo.level,
          'rank_title': result.newLevelInfo.rankTitle,
        }),
      );
    }
    for (final badge in result.newlyUnlockedBadges) {
      unawaited(
        _analytics.logEvent('badge_unlocked', {
          'badge_id': badge.id,
          'tier': badge.tier.name,
        }),
      );
    }
    for (final quest in result.completedQuests) {
      unawaited(
        _analytics.logEvent('daily_quest_completed', {'quest_id': quest.id}),
      );
    }
  }

  @override
  Future<void> close() {
    unawaited(_profileSub?.cancel());
    return super.close();
  }
}

import 'dart:math';

import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/badge_catalog.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';
import 'package:detox/features/core/rewards/models/badge_progress.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';

/// Evaluates badge progress and newly earned badges from user activity.
abstract class BadgeEvaluator {
  /// Evaluates every badge in [BadgeCatalog.all] for [profile] and [sessions].
  static List<BadgeProgress> evaluateAll({
    required RewardProfile profile,
    required List<FocusSessionRecord> sessions,
    required int dailyGoalMinutes,
    int favouritePlacesCount = 0,
    int reviewsCount = 0,
    DateTime? asOf,
  }) {
    final unlockedSet = profile.unlockedBadges.toSet();
    final streakStats = StreakCalculator.fromSessions(sessions, asOf: asOf);

    final sessionMinutesSum = sessions.fold<int>(
      0,
      (sum, s) => sum + s.completedMinutes,
    );
    final totalSessions = max(profile.totalSessionsCompleted, sessions.length);
    final totalMinutes = max(profile.totalFocusedMinutes, sessionMinutesSum);
    final maxSingleMinutes = sessions.fold<int>(
      0,
      (m, s) => max(m, s.completedMinutes),
    );
    final bestStreak = max(profile.longestStreak, streakStats.best);

    final goalStats = _computeGoalStats(sessions, dailyGoalMinutes);
    final hasEarlyBird = sessions.any(
      (s) => s.completedAt.toLocal().hour < 8,
    );
    final hasNightOwl = sessions.any(
      (s) => s.completedAt.toLocal().hour >= 22,
    );

    return BadgeCatalog.all.map((badge) {
      final currentValue = switch (badge.id) {
        'first_session' || 'sessions_10' || 'sessions_100' => totalSessions,
        'deep_work_60' => maxSingleMinutes,
        'minutes_600' || 'minutes_3000' => totalMinutes,
        'streak_3' || 'streak_7' || 'streak_14' || 'streak_30' => bestStreak,
        'goal_hit_1' => goalStats.totalGoalDays,
        'goal_streak_7' => goalStats.bestGoalStreak,
        'early_bird' => hasEarlyBird ? 1 : 0,
        'night_owl' => hasNightOwl ? 1 : 0,
        'fav_places_3' => favouritePlacesCount,
        'reviews_3' => reviewsCount,
        _ => 0,
      };

      final isUnlocked =
          unlockedSet.contains(badge.id) || currentValue >= badge.targetValue;

      return BadgeProgress(
        definition: badge,
        currentValue: currentValue,
        isUnlocked: isUnlocked,
        unlockedAt: profile.badgeUnlockedAt[badge.id],
      );
    }).toList();
  }

  /// Returns only badges eligible now that are not yet in [profile.unlockedBadges].
  static List<BadgeDefinition> findNewlyUnlocked({
    required RewardProfile profile,
    required List<FocusSessionRecord> sessions,
    required int dailyGoalMinutes,
    int favouritePlacesCount = 0,
    int reviewsCount = 0,
    DateTime? asOf,
  }) {
    final alreadyUnlocked = profile.unlockedBadges.toSet();
    final evaluated = evaluateAll(
      profile: profile,
      sessions: sessions,
      dailyGoalMinutes: dailyGoalMinutes,
      favouritePlacesCount: favouritePlacesCount,
      reviewsCount: reviewsCount,
      asOf: asOf,
    );

    return [
      for (final item in evaluated)
        if (item.isUnlocked && !alreadyUnlocked.contains(item.definition.id))
          item.definition,
    ];
  }

  /// Returns the highest-tier unlocked badge ID for leaderboard display.
  static String? selectTopBadgeId(List<String> unlockedBadgeIds) {
    BadgeDefinition? best;
    for (final id in unlockedBadgeIds) {
      final def = BadgeCatalog.byId(id);
      if (def == null) continue;
      if (best == null || def.tier.rankWeight >= best.tier.rankWeight) {
        best = def;
      }
    }
    return best?.id;
  }

  static ({int totalGoalDays, int bestGoalStreak}) _computeGoalStats(
    List<FocusSessionRecord> sessions,
    int dailyGoalMinutes,
  ) {
    final goal = dailyGoalMinutes <= 0 ? 60 : dailyGoalMinutes;
    final minutesByDay = <DateTime, int>{};

    for (final session in sessions) {
      if (session.completedMinutes <= 0) continue;
      final day = StreakCalculator.parseDateKey(session.dateKey);
      if (day == null) continue;
      minutesByDay[day] = (minutesByDay[day] ?? 0) + session.completedMinutes;
    }

    final goalDays = <DateTime>[
      for (final entry in minutesByDay.entries)
        if (entry.value >= goal) entry.key,
    ]..sort();

    if (goalDays.isEmpty) {
      return (totalGoalDays: 0, bestGoalStreak: 0);
    }

    var bestRun = 0;
    var run = 0;
    DateTime? previous;
    for (final day in goalDays) {
      if (previous != null &&
          day == DateTime(previous.year, previous.month, previous.day + 1)) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > bestRun) bestRun = run;
      previous = day;
    }

    return (totalGoalDays: goalDays.length, bestGoalStreak: bestRun);
  }
}

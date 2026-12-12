import 'dart:math';

import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/badge_evaluator.dart';
import 'package:detox/features/core/rewards/domain/level_calculator.dart';
import 'package:detox/features/core/rewards/domain/quest_evaluator.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';
import 'package:detox/features/core/rewards/models/daily_quest.dart';
import 'package:detox/features/core/rewards/models/point_event.dart';
import 'package:detox/features/core/rewards/models/reward_grant_result.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';

/// Output of planning an atomic reward grant before persistence.
class RewardPlan {
  final List<PointEvent> events;
  final RewardProfile updatedProfile;
  final RewardGrantResult result;
  final String? sessionId;
  final int sessionPointsAwarded;

  const RewardPlan({
    required this.events,
    required this.updatedProfile,
    required this.result,
    this.sessionId,
    this.sessionPointsAwarded = 0,
  });

  bool get hasChanges => events.isNotEmpty || sessionId != null;
}

/// Pure XP, bonus, quest, and badge planner using deterministic event IDs.
abstract class PointsCalculator {
  static const int minValidSessionMinutes = 5;
  static const int fullCompletionBonusXp = 10;
  static const int firstSessionOfDayXp = 10;
  static const int dailyGoalReachedXp = 30;
  static const int streakXpPerDay = 5;
  static const int maxStreakBonusDays = 7;

  /// Plans all XP events, quests, badges, and level transitions for [session].
  static RewardPlan planFocusCompletion({
    required RewardProfile profile,
    required FocusSessionRecord session,
    required List<FocusSessionRecord> allSessions,
    required int dailyGoalMinutes,
    required DateTime now,
    bool isDebugSession = false,
  }) {
    final sessionsWithCurrent = allSessions.any((s) => s.id == session.id)
        ? allSessions
        : [session, ...allSessions];

    final previousLevel = LevelCalculator.fromTotalPoints(
      profile.totalPoints,
    ).level;
    final currentWeekKey = WeekKeyCalculator.fromDate(now);
    final baseWeeklyPoints = profile.weeklyKey == currentWeekKey
        ? profile.weeklyPoints
        : 0;

    final streakStats = StreakCalculator.fromSessions(
      sessionsWithCurrent,
      asOf: now,
    );

    final events = <PointEvent>[];
    final todayKey = session.dateKey;
    final minValid = isDebugSession ? 1 : minValidSessionMinutes;
    final isValidDuration = session.completedMinutes >= minValid;

    var sessionXp = 0;
    var lastFirstDate = profile.lastFirstSessionDate;
    var lastGoalDate = profile.lastDailyGoalDate;
    var lastStreakDate = profile.lastStreakBonusDate;
    final awardedQuestsToday = profile.questDateKey == todayKey
        ? [...profile.awardedQuestIdsToday]
        : <String>[];

    if (isValidDuration) {
      final completedFull = session.completedMinutes >= session.plannedMinutes;
      sessionXp =
          session.completedMinutes + (completedFull ? fullCompletionBonusXp : 0);

      events.add(
        PointEvent(
          id: 'focus_${session.id}',
          type: PointEventType.session,
          points: sessionXp,
          title: 'Focus Session (${session.completedMinutes}m)',
          description: completedFull
              ? '${session.completedMinutes} XP + $fullCompletionBonusXp full-focus bonus'
              : '${session.completedMinutes} XP for focused study',
          dateKey: todayKey,
          referenceId: session.id,
          createdAt: now,
        ),
      );

      if (lastFirstDate != todayKey) {
        lastFirstDate = todayKey;
        events.add(
          PointEvent(
            id: 'first_$todayKey',
            type: PointEventType.firstOfDay,
            points: firstSessionOfDayXp,
            title: 'Early Spark',
            description: 'First focus session of the day',
            dateKey: todayKey,
            referenceId: todayKey,
            createdAt: now.add(const Duration(milliseconds: 1)),
          ),
        );
      }

      final todayMinutes = sessionsWithCurrent
          .where((s) => s.dateKey == todayKey)
          .fold<int>(0, (sum, s) => sum + s.completedMinutes);
      final effectiveGoal = dailyGoalMinutes <= 0 ? 60 : dailyGoalMinutes;
      if (todayMinutes >= effectiveGoal && lastGoalDate != todayKey) {
        lastGoalDate = todayKey;
        events.add(
          PointEvent(
            id: 'goal_$todayKey',
            type: PointEventType.dailyGoal,
            points: dailyGoalReachedXp,
            title: 'Daily Goal Reached',
            description: 'Hit your $effectiveGoal min daily study goal',
            dateKey: todayKey,
            referenceId: todayKey,
            createdAt: now.add(const Duration(milliseconds: 2)),
          ),
        );
      }

      if (streakStats.current > 0 && lastStreakDate != todayKey) {
        lastStreakDate = todayKey;
        final cappedDays = min(streakStats.current, maxStreakBonusDays);
        final streakBonus = cappedDays * streakXpPerDay;
        events.add(
          PointEvent(
            id: 'streak_$todayKey',
            type: PointEventType.streak,
            points: streakBonus,
            title: 'Streak Bonus (${streakStats.current}d)',
            description: '$cappedDays x $streakXpPerDay XP daily consistency bonus',
            dateKey: todayKey,
            referenceId: todayKey,
            createdAt: now.add(const Duration(milliseconds: 3)),
          ),
        );
      }
    }

    // Evaluate daily quests
    final quests = QuestEvaluator.evaluateForToday(
      profile: profile.copyWith(
        questDateKey: todayKey,
        awardedQuestIdsToday: awardedQuestsToday,
      ),
      sessions: sessionsWithCurrent,
      dailyGoalMinutes: dailyGoalMinutes,
      now: now,
      minValidMinutes: minValid,
    );

    final completedQuests = <DailyQuest>[];
    for (var i = 0; i < quests.length; i++) {
      final quest = quests[i];
      if (quest.isCompleted && !awardedQuestsToday.contains(quest.id)) {
        awardedQuestsToday.add(quest.id);
        completedQuests.add(quest.copyWith(isAwarded: true));
        events.add(
          PointEvent(
            id: 'quest_${quest.id}_$todayKey',
            type: PointEventType.quest,
            points: quest.bonusXp,
            title: 'Quest: ${quest.title}',
            description: quest.subtitle,
            dateKey: todayKey,
            referenceId: quest.id,
            createdAt: now.add(Duration(milliseconds: 10 + i)),
          ),
        );
      }
    }

    // Evaluate newly unlocked badges
    final totalSessionsCompleted = max(
      profile.totalSessionsCompleted + 1,
      sessionsWithCurrent.length,
    );
    final totalFocusedMinutes = max(
      profile.totalFocusedMinutes + session.completedMinutes,
      sessionsWithCurrent.fold<int>(0, (sum, s) => sum + s.completedMinutes),
    );

    final provisionalProfile = profile.copyWith(
      totalSessionsCompleted: totalSessionsCompleted,
      totalFocusedMinutes: totalFocusedMinutes,
      currentStreak: streakStats.current,
      longestStreak: max(profile.longestStreak, streakStats.best),
      lastStudyDate: todayKey,
    );

    final newBadges = BadgeEvaluator.findNewlyUnlocked(
      profile: provisionalProfile,
      sessions: sessionsWithCurrent,
      dailyGoalMinutes: dailyGoalMinutes,
      asOf: now,
    );

    final updatedBadges = [...profile.unlockedBadges];
    final updatedBadgeTimestamps = Map<String, DateTime>.from(
      profile.badgeUnlockedAt,
    );

    for (var i = 0; i < newBadges.length; i++) {
      final badge = newBadges[i];
      if (!updatedBadges.contains(badge.id)) {
        updatedBadges.add(badge.id);
        updatedBadgeTimestamps[badge.id] = now;
        events.add(
          PointEvent(
            id: 'badge_${badge.id}',
            type: PointEventType.badge,
            points: badge.tier.bonusXp,
            title: 'Badge: ${badge.name}',
            description: '${badge.tier.label} achievement unlocked',
            dateKey: todayKey,
            referenceId: badge.id,
            createdAt: now.add(Duration(milliseconds: 30 + i)),
          ),
        );
      }
    }

    final earnedXp = events.fold<int>(0, (sum, e) => sum + e.points);
    final newTotalPoints = profile.totalPoints + earnedXp;
    final newWeeklyPoints = baseWeeklyPoints + earnedXp;
    final newLevelInfo = LevelCalculator.fromTotalPoints(newTotalPoints);

    final updatedProfile = provisionalProfile.copyWith(
      totalPoints: newTotalPoints,
      weeklyPoints: newWeeklyPoints,
      weeklyKey: currentWeekKey,
      level: newLevelInfo.level,
      unlockedBadges: updatedBadges,
      badgeUnlockedAt: updatedBadgeTimestamps,
      lastFirstSessionDate: lastFirstDate,
      lastDailyGoalDate: lastGoalDate,
      lastStreakBonusDate: lastStreakDate,
      questDateKey: todayKey,
      awardedQuestIdsToday: awardedQuestsToday,
    );

    return RewardPlan(
      events: events,
      updatedProfile: updatedProfile,
      sessionId: session.id,
      sessionPointsAwarded: sessionXp,
      result: RewardGrantResult(
        events: events,
        pointsAwarded: earnedXp,
        previousLevel: previousLevel,
        newLevelInfo: newLevelInfo,
        newlyUnlockedBadges: newBadges,
        completedQuests: completedQuests,
        sessionMinutes: session.completedMinutes,
      ),
    );
  }

  /// One-time idempotent backfill for users who logged sessions before rewards shipped.
  static RewardPlan planBackfill({
    required RewardProfile profile,
    required List<FocusSessionRecord> allSessions,
    required int dailyGoalMinutes,
    required DateTime now,
  }) {
    if (profile.totalPoints > 0 || allSessions.isEmpty) {
      final levelInfo = LevelCalculator.fromTotalPoints(profile.totalPoints);
      return RewardPlan(
        events: const [],
        updatedProfile: profile,
        result: RewardGrantResult(
          events: const [],
          pointsAwarded: 0,
          previousLevel: levelInfo.level,
          newLevelInfo: levelInfo,
          newlyUnlockedBadges: const [],
          completedQuests: const [],
        ),
      );
    }

    final currentWeekKey = WeekKeyCalculator.fromDate(now);
    final todayKey = StreakCalculator.formatDateKey(now);
    final events = <PointEvent>[];
    var weeklyXp = 0;

    for (final session in allSessions) {
      if (session.completedMinutes <= 0) continue;
      final completedFull = session.completedMinutes >= session.plannedMinutes;
      final xp =
          session.completedMinutes + (completedFull ? fullCompletionBonusXp : 0);
      events.add(
        PointEvent(
          id: 'focus_${session.id}',
          type: PointEventType.session,
          points: xp,
          title: 'Focus Session (${session.completedMinutes}m)',
          description: 'Starter backfill from past session',
          dateKey: session.dateKey,
          referenceId: session.id,
          createdAt: session.completedAt,
        ),
      );

      final parsedDay = StreakCalculator.parseDateKey(session.dateKey);
      if (parsedDay != null &&
          WeekKeyCalculator.fromDate(parsedDay) == currentWeekKey) {
        weeklyXp += xp;
      }
    }

    final streakStats = StreakCalculator.fromSessions(allSessions, asOf: now);
    final totalMinutes = allSessions.fold<int>(
      0,
      (sum, s) => sum + s.completedMinutes,
    );

    final provisional = profile.copyWith(
      totalSessionsCompleted: allSessions.length,
      totalFocusedMinutes: totalMinutes,
      currentStreak: streakStats.current,
      longestStreak: streakStats.best,
      lastStudyDate: streakStats.lastCompletedDay != null
          ? StreakCalculator.formatDateKey(streakStats.lastCompletedDay!)
          : profile.lastStudyDate,
    );

    final unlockedBadges = BadgeEvaluator.findNewlyUnlocked(
      profile: provisional,
      sessions: allSessions,
      dailyGoalMinutes: dailyGoalMinutes,
      asOf: now,
    );

    final badgeIds = [...profile.unlockedBadges];
    final badgeTimestamps = Map<String, DateTime>.from(profile.badgeUnlockedAt);
    for (final badge in unlockedBadges) {
      if (!badgeIds.contains(badge.id)) {
        badgeIds.add(badge.id);
        badgeTimestamps[badge.id] = now;
        events.add(
          PointEvent(
            id: 'badge_${badge.id}',
            type: PointEventType.badge,
            points: badge.tier.bonusXp,
            title: 'Badge: ${badge.name}',
            description: '${badge.tier.label} achievement unlocked',
            dateKey: todayKey,
            referenceId: badge.id,
            createdAt: now,
          ),
        );
        weeklyXp += badge.tier.bonusXp;
      }
    }

    final totalEarned = events.fold<int>(0, (sum, e) => sum + e.points);
    final levelInfo = LevelCalculator.fromTotalPoints(totalEarned);
    final updatedProfile = provisional.copyWith(
      totalPoints: totalEarned,
      weeklyPoints: weeklyXp,
      weeklyKey: currentWeekKey,
      level: levelInfo.level,
      unlockedBadges: badgeIds,
      badgeUnlockedAt: badgeTimestamps,
    );

    return RewardPlan(
      events: events,
      updatedProfile: updatedProfile,
      result: RewardGrantResult(
        events: events,
        pointsAwarded: totalEarned,
        previousLevel: 1,
        newLevelInfo: levelInfo,
        newlyUnlockedBadges: unlockedBadges,
        completedQuests: const [],
      ),
    );
  }

  /// Plans a `kDebugMode`-only XP boost for QA and demos.
  static RewardPlan planDebugGrant({
    required RewardProfile profile,
    required int points,
    required DateTime now,
  }) {
    final previousLevel = LevelCalculator.fromTotalPoints(
      profile.totalPoints,
    ).level;
    final currentWeekKey = WeekKeyCalculator.fromDate(now);
    final baseWeekly = profile.weeklyKey == currentWeekKey
        ? profile.weeklyPoints
        : 0;
    final todayKey = StreakCalculator.formatDateKey(now);

    final event = PointEvent(
      id: 'debug_${now.millisecondsSinceEpoch}',
      type: PointEventType.debug,
      points: points,
      title: 'Debug XP Boost',
      description: 'Test reward granted in debug mode',
      dateKey: todayKey,
      referenceId: 'debug',
      createdAt: now,
    );

    final newTotal = profile.totalPoints + points;
    final newWeekly = baseWeekly + points;
    final newLevelInfo = LevelCalculator.fromTotalPoints(newTotal);

    return RewardPlan(
      events: [event],
      updatedProfile: profile.copyWith(
        totalPoints: newTotal,
        weeklyPoints: newWeekly,
        weeklyKey: currentWeekKey,
        level: newLevelInfo.level,
      ),
      result: RewardGrantResult(
        events: [event],
        pointsAwarded: points,
        previousLevel: previousLevel,
        newLevelInfo: newLevelInfo,
        newlyUnlockedBadges: const <BadgeDefinition>[],
        completedQuests: const <DailyQuest>[],
      ),
    );
  }
}

extension on DailyQuest {
  DailyQuest copyWith({bool? isAwarded}) {
    return DailyQuest(
      id: id,
      title: title,
      subtitle: subtitle,
      bonusXp: bonusXp,
      currentValue: currentValue,
      targetValue: targetValue,
      isCompleted: isCompleted,
      isAwarded: isAwarded ?? this.isAwarded,
    );
  }
}

import 'dart:math';

import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/quest_catalog.dart';
import 'package:detox/features/core/rewards/models/daily_quest.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';

/// Evaluates daily quest completion from today's focus sessions.
abstract class QuestEvaluator {
  /// Returns evaluated [DailyQuest] items for local date [now].
  static List<DailyQuest> evaluateForToday({
    required RewardProfile profile,
    required List<FocusSessionRecord> sessions,
    required int dailyGoalMinutes,
    required DateTime now,
    int minValidMinutes = 5,
  }) {
    final todayKey = StreakCalculator.formatDateKey(now);
    final todaySessions = sessions.where((s) => s.dateKey == todayKey).toList();
    final validTodaySessions = todaySessions
        .where((s) => s.completedMinutes >= minValidMinutes)
        .toList();

    final todayMinutes = todaySessions.fold<int>(
      0,
      (sum, s) => sum + s.completedMinutes,
    );
    final maxMinutesToday = todaySessions.fold<int>(
      0,
      (m, s) => max(m, s.completedMinutes),
    );
    final goal = dailyGoalMinutes <= 0 ? 60 : dailyGoalMinutes;
    final goalPercent = ((todayMinutes / goal) * 100).floor().clamp(0, 100);

    final awardedToday = profile.questDateKey == todayKey
        ? profile.awardedQuestIdsToday.toSet()
        : <String>{};

    return QuestCatalog.forDate(now).map((template) {
      final current = switch (template.id) {
        'double_focus' => validTodaySessions.length,
        'goal_getter' => goalPercent,
        'deep_session' => maxMinutesToday,
        'keep_flame' => validTodaySessions.length,
        _ => 0,
      };
      final completed = current >= template.targetValue;
      return DailyQuest(
        id: template.id,
        title: template.title,
        subtitle: template.subtitle,
        bonusXp: template.bonusXp,
        currentValue: current,
        targetValue: template.targetValue,
        isCompleted: completed,
        isAwarded: awardedToday.contains(template.id),
      );
    }).toList();
  }
}

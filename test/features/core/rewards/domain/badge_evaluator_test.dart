import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/badge_evaluator.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';

void main() {
  group('BadgeEvaluator', () {
    test('detects deep_work_60, early_bird, night_owl, and goal_hit_1', () {
      final early = FocusSessionRecord(
        id: 's1',
        plannedMinutes: 60,
        completedMinutes: 60,
        dateKey: '2026-12-09',
        startedAt: DateTime(2026, 12, 9, 6, 30),
        completedAt: DateTime(2026, 12, 9, 7, 30),
      );
      final late = FocusSessionRecord(
        id: 's2',
        plannedMinutes: 25,
        completedMinutes: 25,
        dateKey: '2026-12-09',
        startedAt: DateTime(2026, 12, 9, 22, 0),
        completedAt: DateTime(2026, 12, 9, 22, 25),
      );

      final unlocked = BadgeEvaluator.findNewlyUnlocked(
        profile: const RewardProfile(uid: 'u1'),
        sessions: [early, late],
        dailyGoalMinutes: 60,
        asOf: DateTime(2026, 12, 9, 23, 0),
      ).map((b) => b.id).toSet();

      expect(unlocked, containsAll([
        'first_session',
        'deep_work_60',
        'goal_hit_1',
        'early_bird',
        'night_owl',
      ]));
    });

    test('selectTopBadgeId prefers highest tier unlocked badge', () {
      expect(
        BadgeEvaluator.selectTopBadgeId(['first_session', 'sessions_10']),
        'sessions_10', // silver > bronze
      );
      expect(
        BadgeEvaluator.selectTopBadgeId([
          'first_session',
          'streak_30',
          'sessions_100',
        ]),
        'streak_30', // platinum > gold > bronze
      );
    });
  });
}

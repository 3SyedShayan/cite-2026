import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/points_calculator.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';

void main() {
  group('PointsCalculator', () {
    final now = DateTime(2026, 12, 9, 10, 0); // Wednesday

    FocusSessionRecord makeSession({
      required String id,
      int planned = 25,
      int completed = 25,
      String dateKey = '2026-12-09',
      DateTime? completedAt,
    }) {
      final end = completedAt ?? now;
      return FocusSessionRecord(
        id: id,
        plannedMinutes: planned,
        completedMinutes: completed,
        dateKey: dateKey,
        startedAt: end.subtract(Duration(minutes: completed)),
        completedAt: end,
      );
    }

    test('awards session XP, full bonus, first-of-day, streak, quest, and badge', () {
      const profile = RewardProfile(uid: 'u1');
      final session = makeSession(id: 'fs_1', planned: 25, completed: 25);

      final plan = PointsCalculator.planFocusCompletion(
        profile: profile,
        session: session,
        allSessions: [session],
        dailyGoalMinutes: 60,
        now: now,
      );

      final ids = plan.events.map((e) => e.id).toList();
      expect(ids, contains('focus_fs_1')); // 25 + 10 = 35
      expect(ids, contains('first_2026-12-09')); // +10
      expect(ids, contains('streak_2026-12-09')); // +5 (1d streak)
      expect(ids, contains('badge_first_session')); // +25

      expect(plan.sessionPointsAwarded, 35);
      expect(plan.updatedProfile.totalPoints, plan.result.pointsAwarded);
      expect(plan.updatedProfile.weeklyKey, WeekKeyCalculator.fromDate(now));
      expect(plan.updatedProfile.weeklyPoints, plan.result.pointsAwarded);
      expect(plan.updatedProfile.unlockedBadges, contains('first_session'));
    });

    test('ignores sub-5-minute sessions in release mode', () {
      const profile = RewardProfile(uid: 'u1');
      final shortSession = makeSession(id: 'fs_short', planned: 25, completed: 3);

      final plan = PointsCalculator.planFocusCompletion(
        profile: profile,
        session: shortSession,
        allSessions: [shortSession],
        dailyGoalMinutes: 60,
        now: now,
        isDebugSession: false,
      );

      expect(plan.events.where((e) => e.id == 'focus_fs_short'), isEmpty);
      expect(plan.sessionPointsAwarded, 0);
    });

    test('caps daily streak bonus at 7 days (+35 XP)', () {
      final sessions = List.generate(10, (i) {
        final day = DateTime(2026, 12, 9 - i, 12, 0);
        final key =
            '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
        return makeSession(id: 's_$i', dateKey: key, completedAt: day);
      });

      const profile = RewardProfile(
        uid: 'u1',
        totalPoints: 500,
        lastFirstSessionDate: '2026-12-09',
        unlockedBadges: ['first_session', 'sessions_10', 'streak_3', 'streak_7'],
      );

      final plan = PointsCalculator.planFocusCompletion(
        profile: profile,
        session: sessions.first,
        allSessions: sessions,
        dailyGoalMinutes: 120,
        now: now,
      );

      final streakEvent = plan.events.firstWhere(
        (e) => e.id == 'streak_2026-12-09',
      );
      expect(streakEvent.points, 35);
    });

    test('resets weeklyPoints when entering a new Monday-start week', () {
      const profile = RewardProfile(
        uid: 'u1',
        totalPoints: 300,
        weeklyPoints: 200,
        weeklyKey: '2026-W49',
        lastFirstSessionDate: '2026-12-09',
        lastStreakBonusDate: '2026-12-09',
        unlockedBadges: ['first_session'],
      );
      final session = makeSession(id: 'fs_new_week', planned: 25, completed: 25);

      final plan = PointsCalculator.planFocusCompletion(
        profile: profile,
        session: session,
        allSessions: [session],
        dailyGoalMinutes: 60,
        now: now, // 2026-W50
      );

      expect(plan.updatedProfile.weeklyKey, '2026-W50');
      expect(plan.updatedProfile.weeklyPoints, plan.result.pointsAwarded);
      expect(plan.updatedProfile.totalPoints, 300 + plan.result.pointsAwarded);
    });

    test('planBackfill computes totalPoints and scopes weeklyPoints to current week', () {
      final oldSession = makeSession(
        id: 'old_1',
        planned: 25,
        completed: 25,
        dateKey: '2026-12-01',
        completedAt: DateTime(2026, 12, 1, 10, 0),
      );
      final thisWeekSession = makeSession(
        id: 'cur_1',
        planned: 25,
        completed: 25,
        dateKey: '2026-12-08',
        completedAt: DateTime(2026, 12, 8, 10, 0),
      );

      final plan = PointsCalculator.planBackfill(
        profile: const RewardProfile(uid: 'u1'),
        allSessions: [thisWeekSession, oldSession],
        dailyGoalMinutes: 60,
        now: now,
      );

      // Each 25/25 session = 35 XP (total 70) + first_session badge (25 XP) = 95
      expect(plan.updatedProfile.totalPoints, 95);
      // Only this week's session (35) + badge unlocked today (25) = 60
      expect(plan.updatedProfile.weeklyPoints, 60);
      expect(plan.updatedProfile.weeklyKey, WeekKeyCalculator.fromDate(now));
    });
  });
}

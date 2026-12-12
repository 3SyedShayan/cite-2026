import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';

void main() {
  group('StreakCalculator', () {
    final today = DateTime(2026, 12, 12, 14, 30);

    test('returns zeros when no completed days exist', () {
      final stats = StreakCalculator.calculateStreak(
        completedDays: const {},
        asOf: today,
      );

      expect(stats.current, 0);
      expect(stats.best, 0);
      expect(stats.lastCompletedDay, isNull);
      expect(StreakCalculator.shouldShowStreakFlame(stats.current), isFalse);
    });

    test('returns current and best = 1 for single completion today', () {
      final stats = StreakCalculator.calculateStreak(
        completedDays: {DateTime(2026, 12, 12)},
        asOf: today,
      );

      expect(stats.current, 1);
      expect(stats.best, 1);
      expect(StreakCalculator.shouldShowStreakFlame(stats.current), isFalse);
    });

    test('counts consecutive days anchored on today', () {
      final stats = StreakCalculator.calculateStreak(
        completedDays: {
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 11),
          DateTime(2026, 12, 12),
        },
        asOf: today,
      );

      expect(stats.current, 3);
      expect(stats.best, 3);
      expect(StreakCalculator.shouldShowStreakFlame(stats.current), isTrue);
    });

    test('keeps streak active when anchored on yesterday', () {
      final stats = StreakCalculator.calculateStreak(
        completedDays: {
          DateTime(2026, 12, 10),
          DateTime(2026, 12, 11),
        },
        asOf: today,
      );

      expect(stats.current, 2);
      expect(stats.best, 2);
    });

    test('resets current streak when last completion was two or more days ago', () {
      final stats = StreakCalculator.calculateStreak(
        completedDays: {
          DateTime(2026, 12, 6),
          DateTime(2026, 12, 7),
          DateTime(2026, 12, 8),
          DateTime(2026, 12, 10),
        },
        asOf: today,
      );

      expect(stats.current, 0);
      expect(stats.best, 3);
      expect(stats.lastCompletedDay, DateTime(2026, 12, 10));
    });

    test('deduplicates multiple sessions on the same local calendar day', () {
      final sessions = [
        FocusSessionRecord(
          id: '1',
          plannedMinutes: 25,
          completedMinutes: 25,
          dateKey: '2026-12-11',
          startedAt: DateTime(2026, 12, 11, 9, 0),
          completedAt: DateTime(2026, 12, 11, 9, 25),
        ),
        FocusSessionRecord(
          id: '2',
          plannedMinutes: 25,
          completedMinutes: 25,
          dateKey: '2026-12-12',
          startedAt: DateTime(2026, 12, 12, 9, 0),
          completedAt: DateTime(2026, 12, 12, 9, 25),
        ),
        FocusSessionRecord(
          id: '3',
          plannedMinutes: 45,
          completedMinutes: 45,
          dateKey: '2026-12-12',
          startedAt: DateTime(2026, 12, 12, 11, 0),
          completedAt: DateTime(2026, 12, 12, 11, 45),
        ),
      ];

      final stats = StreakCalculator.fromSessions(sessions, asOf: today);
      expect(stats.current, 2);
      expect(stats.best, 2);
    });
  });
}

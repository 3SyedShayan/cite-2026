import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/support/home_widgets/domain/motivation_quotes.dart';

void main() {
  group('MotivationQuotes', () {
    test('catalog entries are non-empty and concise', () {
      expect(MotivationQuotes.catalog, isNotEmpty);
      for (final quote in MotivationQuotes.catalog) {
        expect(quote.text.trim(), isNotEmpty);
        expect(quote.author.trim(), isNotEmpty);
        expect(quote.text.length, lessThanOrEqualTo(95));
      }
    });

    test('quoteFor is deterministic for the same day and wraps safely', () {
      final morning = DateTime(2026, 12, 12, 8, 30);
      final evening = DateTime(2026, 12, 12, 22, 15);
      expect(
        MotivationQuotes.quoteFor(now: morning),
        MotivationQuotes.quoteFor(now: evening),
      );

      final len = MotivationQuotes.catalog.length;
      expect(
        MotivationQuotes.quoteFor(now: morning, offset: len),
        MotivationQuotes.quoteFor(now: morning, offset: 0),
      );
      expect(
        MotivationQuotes.quoteFor(now: morning, offset: -1),
        MotivationQuotes.quoteFor(now: morning, offset: len - 1),
      );
    });

    test('buildNudge covers all motivational states', () {
      final midday = DateTime(2026, 12, 12, 14, 0);
      final night = DateTime(2026, 12, 12, 20, 0);

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: false,
          todayMinutes: 0,
          dailyGoalMinutes: 60,
          currentStreak: 0,
          hasActiveSession: false,
          activeSessionPaused: false,
          now: midday,
        ),
        'Sign in to track streaks & daily focus',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 25,
          dailyGoalMinutes: 60,
          currentStreak: 3,
          hasActiveSession: true,
          activeSessionPaused: true,
          now: midday,
        ),
        'Focus timer paused — jump back in',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 25,
          dailyGoalMinutes: 60,
          currentStreak: 3,
          hasActiveSession: true,
          activeSessionPaused: false,
          now: midday,
        ),
        'Stay locked in — focus session active',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 60,
          dailyGoalMinutes: 60,
          currentStreak: 4,
          hasActiveSession: false,
          activeSessionPaused: false,
          now: midday,
        ),
        'Daily goal crushed! Keep the momentum',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 0,
          dailyGoalMinutes: 60,
          currentStreak: 5,
          hasActiveSession: false,
          activeSessionPaused: false,
          now: night,
        ),
        'Protect your 5d streak tonight',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 0,
          dailyGoalMinutes: 60,
          currentStreak: 0,
          hasActiveSession: false,
          activeSessionPaused: false,
          now: midday,
        ),
        'Start a 25m block before scrolling',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 50,
          dailyGoalMinutes: 60,
          currentStreak: 2,
          hasActiveSession: false,
          activeSessionPaused: false,
          now: midday,
        ),
        'Only 10m left to hit today\'s goal',
      );

      expect(
        MotivationQuotes.buildNudge(
          isSignedIn: true,
          todayMinutes: 25,
          dailyGoalMinutes: 60,
          currentStreak: 2,
          hasActiveSession: false,
          activeSessionPaused: false,
          now: midday,
        ),
        '35m to go — one session closer',
      );
    });
  });
}

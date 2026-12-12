import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/focus/models/active_focus_session.dart';

void main() {
  group('ActiveFocusSession', () {
    final startedAt = DateTime(2026, 12, 12, 10, 0, 0);
    final targetEndAt = DateTime(2026, 12, 12, 10, 25, 0);

    test('computes remaining, elapsed, progress, and expiration while running', () {
      final session = ActiveFocusSession(
        sessionId: 's1',
        plannedMinutes: 25,
        durationSeconds: 1500,
        startedAt: startedAt,
        targetEndAt: targetEndAt,
      );

      final midpoint = DateTime(2026, 12, 12, 10, 10, 0);
      expect(session.remainingDuration(midpoint), const Duration(minutes: 15));
      expect(session.elapsedDuration(midpoint), const Duration(minutes: 10));
      expect(session.progress(midpoint), closeTo(0.4, 0.0001));
      expect(session.isExpiredAt(midpoint), isFalse);

      expect(session.isExpiredAt(targetEndAt), isTrue);
      expect(
        session.isExpiredAt(targetEndAt.add(const Duration(seconds: 5))),
        isTrue,
      );
      expect(
        session.remainingDuration(targetEndAt.add(const Duration(seconds: 5))),
        Duration.zero,
      );
    });

    test('computes remaining, elapsed, and progress while paused', () {
      final session = ActiveFocusSession(
        sessionId: 's2',
        plannedMinutes: 25,
        durationSeconds: 1500,
        startedAt: startedAt,
        targetEndAt: null,
        remainingSecondsWhenPaused: 900,
        isPaused: true,
      );

      final later = DateTime(2026, 12, 12, 11, 0, 0);
      expect(session.remainingDuration(later), const Duration(minutes: 15));
      expect(session.elapsedDuration(later), const Duration(minutes: 10));
      expect(session.progress(later), closeTo(0.4, 0.0001));
      expect(session.isExpiredAt(later), isFalse);
    });

    test('returns zero remaining and 1.0 progress when completed', () {
      final session = ActiveFocusSession(
        sessionId: 's3',
        plannedMinutes: 25,
        durationSeconds: 1500,
        startedAt: startedAt,
        targetEndAt: targetEndAt,
        hasCompleted: true,
      );

      expect(session.remainingDuration(startedAt), Duration.zero);
      expect(session.progress(startedAt), 1.0);
      expect(session.isExpiredAt(targetEndAt), isFalse);
    });

    test('formatCountdown formats MM:SS, H:MM:SS, and rounds partial seconds up', () {
      expect(ActiveFocusSession.formatCountdown(Duration.zero), '00:00');
      expect(
        ActiveFocusSession.formatCountdown(const Duration(milliseconds: 1)),
        '00:01',
      );
      expect(
        ActiveFocusSession.formatCountdown(const Duration(minutes: 25)),
        '25:00',
      );
      expect(
        ActiveFocusSession.formatCountdown(
          const Duration(hours: 1, minutes: 5, seconds: 9),
        ),
        '1:05:09',
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:detox/services/notifications/local.dart';

void main() {
  setUpAll(() {
    tz.initializeTimeZones();
  });

  group('LocalNotificationHandler.nextInstanceOfTime', () {
    test('schedules later today when target time is after now', () {
      final loc = tz.getLocation('UTC');
      final now = tz.TZDateTime(loc, 2026, 12, 12, 8, 30);

      final next = LocalNotificationHandler.nextInstanceOfTime(
        hour: 9,
        minute: 15,
        now: now,
        location: loc,
      );

      expect(next, tz.TZDateTime(loc, 2026, 12, 12, 9, 15));
    });

    test('schedules tomorrow when target time is before now', () {
      final loc = tz.getLocation('UTC');
      final now = tz.TZDateTime(loc, 2026, 12, 12, 14, 0);

      final next = LocalNotificationHandler.nextInstanceOfTime(
        hour: 9,
        minute: 0,
        now: now,
        location: loc,
      );

      expect(next, tz.TZDateTime(loc, 2026, 12, 13, 9, 0));
    });

    test('schedules tomorrow when target time equals now', () {
      final loc = tz.getLocation('UTC');
      final now = tz.TZDateTime(loc, 2026, 12, 12, 9, 0);

      final next = LocalNotificationHandler.nextInstanceOfTime(
        hour: 9,
        minute: 0,
        now: now,
        location: loc,
      );

      expect(next, tz.TZDateTime(loc, 2026, 12, 13, 9, 0));
    });

    test('rolls over month and year boundaries cleanly', () {
      final loc = tz.getLocation('UTC');
      final now = tz.TZDateTime(loc, 2026, 12, 31, 23, 30);

      final next = LocalNotificationHandler.nextInstanceOfTime(
        hour: 9,
        minute: 0,
        now: now,
        location: loc,
      );

      expect(next, tz.TZDateTime(loc, 2027, 1, 1, 9, 0));
    });

    test('preserves local wall-clock hour across DST spring-forward', () {
      final ny = tz.getLocation('America/New_York');
      // 2026-03-08 is DST spring-forward in America/New_York (02:00 -> 03:00).
      final now = tz.TZDateTime(ny, 2026, 3, 7, 10, 0);

      final next = LocalNotificationHandler.nextInstanceOfTime(
        hour: 9,
        minute: 0,
        now: now,
        location: ny,
      );

      expect(next.year, 2026);
      expect(next.month, 3);
      expect(next.day, 8);
      expect(next.hour, 9);
      expect(next.minute, 0);
    });
  });
}

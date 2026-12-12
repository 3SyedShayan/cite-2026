import 'package:flutter_test/flutter_test.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';

void main() {
  group('WeekKeyCalculator', () {
    test('aligns Monday through Sunday to the same Monday-start ISO week', () {
      // 2026-12-07 is Monday, 2026-12-13 is Sunday
      final monday = DateTime(2026, 12, 7, 9, 0);
      final wednesday = DateTime(2026, 12, 9, 14, 30);
      final sunday = DateTime(2026, 12, 13, 23, 59);
      final nextMonday = DateTime(2026, 12, 14, 0, 1);

      final monKey = WeekKeyCalculator.fromDate(monday);
      expect(WeekKeyCalculator.fromDate(wednesday), monKey);
      expect(WeekKeyCalculator.fromDate(sunday), monKey);
      expect(WeekKeyCalculator.fromDate(nextMonday), isNot(monKey));
    });

    test('computes Monday start and Sunday end correctly', () {
      final saturday = DateTime(2026, 12, 12);
      final start = WeekKeyCalculator.startOfWeekMonday(saturday);
      final end = WeekKeyCalculator.endOfWeekSunday(saturday);

      expect(start, DateTime(2026, 12, 7));
      expect(start.weekday, DateTime.monday);
      expect(end, DateTime(2026, 12, 13));
      expect(end.weekday, DateTime.sunday);
      expect(WeekKeyCalculator.weekRangeLabel(saturday), 'Mon Dec 7 – Sun Dec 13');
    });

    test('handles year-boundary ISO weeks properly', () {
      // 2026-01-01 is Thursday (Week 1 of 2026), 2025-12-29 is Monday of same ISO week
      final dec29 = DateTime(2025, 12, 29);
      final jan1 = DateTime(2026, 1, 1);
      expect(WeekKeyCalculator.fromDate(dec29), '2026-W01');
      expect(WeekKeyCalculator.fromDate(jan1), '2026-W01');
    });
  });
}

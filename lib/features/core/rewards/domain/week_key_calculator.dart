import 'package:intl/intl.dart';

/// Computes Monday-start ISO week keys (`YYYY-Www`) and display ranges.
abstract class WeekKeyCalculator {
  /// Returns the Monday-start local ISO week key (`YYYY-Www`) for [date].
  static String fromDate(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    // Thursday of the same Monday-start ISO week determines the ISO week-year.
    final thursday = local.add(Duration(days: DateTime.thursday - local.weekday));
    final firstJan = DateTime(thursday.year, 1, 1);
    final dayOfYear = thursday.difference(firstJan).inDays + 1;
    final weekNumber = ((dayOfYear - 1) ~/ 7) + 1;
    final paddedWeek = weekNumber.toString().padLeft(2, '0');
    return '${thursday.year}-W$paddedWeek';
  }

  /// Returns local midnight of the Monday that starts [date]'s week.
  static DateTime startOfWeekMonday(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return local.subtract(Duration(days: local.weekday - DateTime.monday));
  }

  /// Returns local midnight of the Sunday that ends [date]'s week.
  static DateTime endOfWeekSunday(DateTime date) {
    return startOfWeekMonday(date).add(const Duration(days: 6));
  }

  /// Formats a human-readable Monday–Sunday label, e.g. `Mon Dec 7 – Sun Dec 13`.
  static String weekRangeLabel(DateTime date) {
    final start = startOfWeekMonday(date);
    final end = endOfWeekSunday(date);
    final fmt = DateFormat('EEE MMM d');
    return '${fmt.format(start)} – ${fmt.format(end)}';
  }
}

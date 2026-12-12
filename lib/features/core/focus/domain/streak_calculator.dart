import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/focus/models/streak_stats.dart';

/// Computes daily study streaks using local calendar date keys (`YYYY-MM-DD`).
abstract class StreakCalculator {
  /// Shown only while part of an active running streak strictly longer than 1 day.
  static bool shouldShowStreakFlame(int currentStreak) => currentStreak > 1;

  /// Formats [date] as a local `YYYY-MM-DD` calendar key.
  static String formatDateKey(DateTime date) {
    final local = date.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `YYYY-MM-DD` key into a normalized local midnight [DateTime].
  static DateTime? parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  /// Derives [StreakStats] from completed [sessions] as of [asOf].
  static StreakStats fromSessions(
    List<FocusSessionRecord> sessions, {
    DateTime? asOf,
  }) {
    final completedDays = <DateTime>{};
    for (final session in sessions) {
      if (session.completedMinutes <= 0) continue;
      final parsed = parseDateKey(session.dateKey);
      if (parsed != null) {
        completedDays.add(parsed);
      }
    }
    return calculateStreak(
      completedDays: completedDays,
      asOf: asOf ?? DateTime.now(),
    );
  }

  /// Calculates current and best consecutive local-calendar-day streaks.
  static StreakStats calculateStreak({
    required Set<DateTime> completedDays,
    required DateTime asOf,
  }) {
    if (completedDays.isEmpty) {
      return const StreakStats(current: 0, best: 0, lastCompletedDay: null);
    }

    final normalizedDays = {
      for (final d in completedDays) DateTime(d.year, d.month, d.day),
    };
    final sorted = normalizedDays.toList()..sort();

    var best = 0;
    var run = 0;
    DateTime? previous;

    for (final day in sorted) {
      if (previous != null &&
          day == DateTime(previous.year, previous.month, previous.day + 1)) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = day;
    }

    final localAsOf = asOf.toLocal();
    final currentDay = DateTime(localAsOf.year, localAsOf.month, localAsOf.day);
    final previousDay = DateTime(
      currentDay.year,
      currentDay.month,
      currentDay.day - 1,
    );

    DateTime? anchor;
    if (normalizedDays.contains(currentDay)) {
      anchor = currentDay;
    } else if (normalizedDays.contains(previousDay)) {
      anchor = previousDay;
    } else {
      anchor = null;
    }

    var current = 0;
    if (anchor != null) {
      var cursor = anchor;
      while (normalizedDays.contains(cursor)) {
        current += 1;
        cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
      }
    }

    return StreakStats(
      current: current,
      best: best,
      lastCompletedDay: sorted.last,
    );
  }
}

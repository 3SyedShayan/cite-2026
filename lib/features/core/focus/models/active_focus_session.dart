import 'package:freezed_annotation/freezed_annotation.dart';

part 'active_focus_session.freezed.dart';
part 'active_focus_session.g.dart';

/// Device-local wall-clock countdown session for an active study focus block.
@freezed
abstract class ActiveFocusSession with _$ActiveFocusSession {
  const ActiveFocusSession._();

  const factory ActiveFocusSession({
    required String sessionId,
    required int plannedMinutes,
    required int durationSeconds,
    required DateTime startedAt,
    DateTime? targetEndAt,
    int? remainingSecondsWhenPaused,
    @Default(false) bool isPaused,
    @Default(false) bool hasCompleted,
  }) = _ActiveFocusSession;

  factory ActiveFocusSession.fromJson(Map<String, dynamic> json) =>
      _$ActiveFocusSessionFromJson(json);

  /// Remaining countdown duration at [now].
  Duration remainingDuration(DateTime now) {
    if (durationSeconds <= 0 || hasCompleted) return Duration.zero;
    if (isPaused) {
      final secs = (remainingSecondsWhenPaused ?? 0).clamp(0, durationSeconds);
      return Duration(seconds: secs);
    }
    final end = targetEndAt;
    if (end == null) return Duration.zero;
    final diff = end.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  /// Elapsed study time at [now].
  Duration elapsedDuration(DateTime now) {
    if (durationSeconds <= 0) return Duration.zero;
    final total = Duration(seconds: durationSeconds);
    final elapsed = total - remainingDuration(now);
    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// True when a running countdown timer has reached or passed [targetEndAt].
  bool isExpiredAt(DateTime now) {
    if (durationSeconds <= 0 || isPaused || hasCompleted) return false;
    final end = targetEndAt;
    if (end == null) return false;
    return !now.isBefore(end);
  }

  /// Normalized completion progress in `[0.0, 1.0]`.
  double progress(DateTime now) {
    if (durationSeconds <= 0) return 0.0;
    if (hasCompleted) return 1.0;
    final totalMs = durationSeconds * 1000;
    final remainingMs = remainingDuration(now).inMilliseconds;
    return (1.0 - (remainingMs / totalMs)).clamp(0.0, 1.0);
  }

  /// Formats [duration] as `MM:SS` or `H:MM:SS`, rounding partial seconds up
  /// so `00:00` only displays when time has fully elapsed.
  static String formatCountdown(Duration duration) {
    if (duration <= Duration.zero) return '00:00';
    final totalSeconds = (duration.inMilliseconds + 999) ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mm:$ss';
    return '$mm:$ss';
  }

  /// Formats a local calendar date key `YYYY-MM-DD`.
  static String formatLocalDateKey(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}

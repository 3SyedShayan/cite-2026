import 'package:freezed_annotation/freezed_annotation.dart';

part 'focus_session_record.freezed.dart';
part 'focus_session_record.g.dart';

/// Persisted completed focus session stored under `users/{uid}/sessions/{id}`.
@freezed
abstract class FocusSessionRecord with _$FocusSessionRecord {
  const FocusSessionRecord._();

  const factory FocusSessionRecord({
    required String id,
    required int plannedMinutes,
    required int completedMinutes,
    @Default(0) int pointsAwarded,
    required String dateKey,
    required DateTime startedAt,
    required DateTime completedAt,
  }) = _FocusSessionRecord;

  factory FocusSessionRecord.fromJson(Map<String, dynamic> json) =>
      _$FocusSessionRecordFromJson(json);
}

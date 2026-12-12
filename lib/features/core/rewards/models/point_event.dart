import 'package:freezed_annotation/freezed_annotation.dart';

part 'point_event.freezed.dart';
part 'point_event.g.dart';

/// Source category for an awarded [PointEvent].
enum PointEventType {
  session,
  firstOfDay,
  dailyGoal,
  streak,
  quest,
  badge,
  debug,
}

/// Immutable XP transaction stored under `users/{uid}/point_events/{id}`.
@freezed
abstract class PointEvent with _$PointEvent {
  const PointEvent._();

  const factory PointEvent({
    required String id,
    required PointEventType type,
    required int points,
    required String title,
    String? description,
    required String dateKey,
    String? referenceId,
    required DateTime createdAt,
  }) = _PointEvent;

  factory PointEvent.fromJson(Map<String, dynamic> json) =>
      _$PointEventFromJson(json);
}

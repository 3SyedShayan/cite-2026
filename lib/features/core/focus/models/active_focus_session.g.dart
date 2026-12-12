// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'active_focus_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ActiveFocusSession _$ActiveFocusSessionFromJson(Map<String, dynamic> json) =>
    _ActiveFocusSession(
      sessionId: json['sessionId'] as String,
      plannedMinutes: (json['plannedMinutes'] as num).toInt(),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      startedAt: DateTime.parse(json['startedAt'] as String),
      targetEndAt: json['targetEndAt'] == null
          ? null
          : DateTime.parse(json['targetEndAt'] as String),
      remainingSecondsWhenPaused: (json['remainingSecondsWhenPaused'] as num?)
          ?.toInt(),
      isPaused: json['isPaused'] as bool? ?? false,
      hasCompleted: json['hasCompleted'] as bool? ?? false,
    );

Map<String, dynamic> _$ActiveFocusSessionToJson(_ActiveFocusSession instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'plannedMinutes': instance.plannedMinutes,
      'durationSeconds': instance.durationSeconds,
      'startedAt': instance.startedAt.toIso8601String(),
      'targetEndAt': instance.targetEndAt?.toIso8601String(),
      'remainingSecondsWhenPaused': instance.remainingSecondsWhenPaused,
      'isPaused': instance.isPaused,
      'hasCompleted': instance.hasCompleted,
    };

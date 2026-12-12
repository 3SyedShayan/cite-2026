// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'focus_session_record.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FocusSessionRecord _$FocusSessionRecordFromJson(Map<String, dynamic> json) =>
    _FocusSessionRecord(
      id: json['id'] as String,
      plannedMinutes: (json['plannedMinutes'] as num).toInt(),
      completedMinutes: (json['completedMinutes'] as num).toInt(),
      pointsAwarded: (json['pointsAwarded'] as num?)?.toInt() ?? 0,
      dateKey: json['dateKey'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: DateTime.parse(json['completedAt'] as String),
    );

Map<String, dynamic> _$FocusSessionRecordToJson(_FocusSessionRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plannedMinutes': instance.plannedMinutes,
      'completedMinutes': instance.completedMinutes,
      'pointsAwarded': instance.pointsAwarded,
      'dateKey': instance.dateKey,
      'startedAt': instance.startedAt.toIso8601String(),
      'completedAt': instance.completedAt.toIso8601String(),
    };

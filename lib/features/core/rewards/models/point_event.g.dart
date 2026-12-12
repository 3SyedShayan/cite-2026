// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'point_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PointEvent _$PointEventFromJson(Map<String, dynamic> json) => _PointEvent(
  id: json['id'] as String,
  type: $enumDecode(_$PointEventTypeEnumMap, json['type']),
  points: (json['points'] as num).toInt(),
  title: json['title'] as String,
  description: json['description'] as String?,
  dateKey: json['dateKey'] as String,
  referenceId: json['referenceId'] as String?,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$PointEventToJson(_PointEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$PointEventTypeEnumMap[instance.type]!,
      'points': instance.points,
      'title': instance.title,
      'description': instance.description,
      'dateKey': instance.dateKey,
      'referenceId': instance.referenceId,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$PointEventTypeEnumMap = {
  PointEventType.session: 'session',
  PointEventType.firstOfDay: 'firstOfDay',
  PointEventType.dailyGoal: 'dailyGoal',
  PointEventType.streak: 'streak',
  PointEventType.quest: 'quest',
  PointEventType.badge: 'badge',
  PointEventType.debug: 'debug',
};

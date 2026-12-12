// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  themeMode: json['themeMode'] as String? ?? 'system',
  dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 60,
  remindersEnabled: json['remindersEnabled'] as bool? ?? false,
  weekStartMonday: json['weekStartMonday'] as bool? ?? false,
  progressRange: json['progressRange'] as String? ?? '1m',
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'themeMode': instance.themeMode,
      'dailyGoalMinutes': instance.dailyGoalMinutes,
      'remindersEnabled': instance.remindersEnabled,
      'weekStartMonday': instance.weekStartMonday,
      'progressRange': instance.progressRange,
    };

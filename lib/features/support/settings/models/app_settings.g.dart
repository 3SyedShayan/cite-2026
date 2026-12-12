// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  themeMode: json['themeMode'] as String? ?? 'system',
  dailyGoalMinutes: (json['dailyGoalMinutes'] as num?)?.toInt() ?? 60,
  focusAlertsEnabled: json['focusAlertsEnabled'] as bool? ?? true,
  dailyGoalReminderEnabled: json['dailyGoalReminderEnabled'] as bool? ?? false,
  dailyGoalReminderHour: (json['dailyGoalReminderHour'] as num?)?.toInt() ?? 9,
  dailyGoalReminderMinute:
      (json['dailyGoalReminderMinute'] as num?)?.toInt() ?? 0,
  weekStartMonday: json['weekStartMonday'] as bool? ?? false,
  progressRange: json['progressRange'] as String? ?? '1m',
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'themeMode': instance.themeMode,
      'dailyGoalMinutes': instance.dailyGoalMinutes,
      'focusAlertsEnabled': instance.focusAlertsEnabled,
      'dailyGoalReminderEnabled': instance.dailyGoalReminderEnabled,
      'dailyGoalReminderHour': instance.dailyGoalReminderHour,
      'dailyGoalReminderMinute': instance.dailyGoalReminderMinute,
      'weekStartMonday': instance.weekStartMonday,
      'progressRange': instance.progressRange,
    };

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

/// User preferences & study goal configuration for Detox.
@freezed
abstract class AppSettings with _$AppSettings {
  const AppSettings._();

  const factory AppSettings({
    @Default('system') String themeMode,
    @Default(60) int dailyGoalMinutes,
    @Default(true) bool focusAlertsEnabled,
    @Default(false) bool dailyGoalReminderEnabled,
    @Default(9) int dailyGoalReminderHour,
    @Default(0) int dailyGoalReminderMinute,
    @Default(false) bool weekStartMonday,
    @Default('1m') String progressRange,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}

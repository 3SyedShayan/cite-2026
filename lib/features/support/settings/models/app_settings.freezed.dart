// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

 String get themeMode; int get dailyGoalMinutes; bool get focusAlertsEnabled; bool get dailyGoalReminderEnabled; int get dailyGoalReminderHour; int get dailyGoalReminderMinute; bool get weekStartMonday; String get progressRange;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.dailyGoalMinutes, _this.dailyGoalMinutes) || other.dailyGoalMinutes == _this.dailyGoalMinutes)&&(identical(other.focusAlertsEnabled, _this.focusAlertsEnabled) || other.focusAlertsEnabled == _this.focusAlertsEnabled)&&(identical(other.dailyGoalReminderEnabled, _this.dailyGoalReminderEnabled) || other.dailyGoalReminderEnabled == _this.dailyGoalReminderEnabled)&&(identical(other.dailyGoalReminderHour, _this.dailyGoalReminderHour) || other.dailyGoalReminderHour == _this.dailyGoalReminderHour)&&(identical(other.dailyGoalReminderMinute, _this.dailyGoalReminderMinute) || other.dailyGoalReminderMinute == _this.dailyGoalReminderMinute)&&(identical(other.weekStartMonday, _this.weekStartMonday) || other.weekStartMonday == _this.weekStartMonday)&&(identical(other.progressRange, _this.progressRange) || other.progressRange == _this.progressRange));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppSettings;
  return Object.hash(runtimeType,_this.themeMode,_this.dailyGoalMinutes,_this.focusAlertsEnabled,_this.dailyGoalReminderEnabled,_this.dailyGoalReminderHour,_this.dailyGoalReminderMinute,_this.weekStartMonday,_this.progressRange);
}

@override
String toString() {
  final _this = this as AppSettings;
  return 'AppSettings(themeMode: ${_this.themeMode}, dailyGoalMinutes: ${_this.dailyGoalMinutes}, focusAlertsEnabled: ${_this.focusAlertsEnabled}, dailyGoalReminderEnabled: ${_this.dailyGoalReminderEnabled}, dailyGoalReminderHour: ${_this.dailyGoalReminderHour}, dailyGoalReminderMinute: ${_this.dailyGoalReminderMinute}, weekStartMonday: ${_this.weekStartMonday}, progressRange: ${_this.progressRange})';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String themeMode, int dailyGoalMinutes, bool focusAlertsEnabled, bool dailyGoalReminderEnabled, int dailyGoalReminderHour, int dailyGoalReminderMinute, bool weekStartMonday, String progressRange
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? dailyGoalMinutes = null,Object? focusAlertsEnabled = null,Object? dailyGoalReminderEnabled = null,Object? dailyGoalReminderHour = null,Object? dailyGoalReminderMinute = null,Object? weekStartMonday = null,Object? progressRange = null,}) {
  return _then(AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,dailyGoalMinutes: null == dailyGoalMinutes ? _self.dailyGoalMinutes : dailyGoalMinutes // ignore: cast_nullable_to_non_nullable
as int,focusAlertsEnabled: null == focusAlertsEnabled ? _self.focusAlertsEnabled : focusAlertsEnabled // ignore: cast_nullable_to_non_nullable
as bool,dailyGoalReminderEnabled: null == dailyGoalReminderEnabled ? _self.dailyGoalReminderEnabled : dailyGoalReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,dailyGoalReminderHour: null == dailyGoalReminderHour ? _self.dailyGoalReminderHour : dailyGoalReminderHour // ignore: cast_nullable_to_non_nullable
as int,dailyGoalReminderMinute: null == dailyGoalReminderMinute ? _self.dailyGoalReminderMinute : dailyGoalReminderMinute // ignore: cast_nullable_to_non_nullable
as int,weekStartMonday: null == weekStartMonday ? _self.weekStartMonday : weekStartMonday // ignore: cast_nullable_to_non_nullable
as bool,progressRange: null == progressRange ? _self.progressRange : progressRange // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String themeMode,  int dailyGoalMinutes,  bool focusAlertsEnabled,  bool dailyGoalReminderEnabled,  int dailyGoalReminderHour,  int dailyGoalReminderMinute,  bool weekStartMonday,  String progressRange)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.dailyGoalMinutes,_that.focusAlertsEnabled,_that.dailyGoalReminderEnabled,_that.dailyGoalReminderHour,_that.dailyGoalReminderMinute,_that.weekStartMonday,_that.progressRange);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String themeMode,  int dailyGoalMinutes,  bool focusAlertsEnabled,  bool dailyGoalReminderEnabled,  int dailyGoalReminderHour,  int dailyGoalReminderMinute,  bool weekStartMonday,  String progressRange)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.themeMode,_that.dailyGoalMinutes,_that.focusAlertsEnabled,_that.dailyGoalReminderEnabled,_that.dailyGoalReminderHour,_that.dailyGoalReminderMinute,_that.weekStartMonday,_that.progressRange);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String themeMode,  int dailyGoalMinutes,  bool focusAlertsEnabled,  bool dailyGoalReminderEnabled,  int dailyGoalReminderHour,  int dailyGoalReminderMinute,  bool weekStartMonday,  String progressRange)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.dailyGoalMinutes,_that.focusAlertsEnabled,_that.dailyGoalReminderEnabled,_that.dailyGoalReminderHour,_that.dailyGoalReminderMinute,_that.weekStartMonday,_that.progressRange);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings extends AppSettings {
  const _AppSettings({this.themeMode = 'system', this.dailyGoalMinutes = 60, this.focusAlertsEnabled = true, this.dailyGoalReminderEnabled = false, this.dailyGoalReminderHour = 9, this.dailyGoalReminderMinute = 0, this.weekStartMonday = false, this.progressRange = '1m'}): super._();
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

@override@JsonKey() final  String themeMode;
@override@JsonKey() final  int dailyGoalMinutes;
@override@JsonKey() final  bool focusAlertsEnabled;
@override@JsonKey() final  bool dailyGoalReminderEnabled;
@override@JsonKey() final  int dailyGoalReminderHour;
@override@JsonKey() final  int dailyGoalReminderMinute;
@override@JsonKey() final  bool weekStartMonday;
@override@JsonKey() final  String progressRange;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.dailyGoalMinutes, dailyGoalMinutes) || other.dailyGoalMinutes == dailyGoalMinutes)&&(identical(other.focusAlertsEnabled, focusAlertsEnabled) || other.focusAlertsEnabled == focusAlertsEnabled)&&(identical(other.dailyGoalReminderEnabled, dailyGoalReminderEnabled) || other.dailyGoalReminderEnabled == dailyGoalReminderEnabled)&&(identical(other.dailyGoalReminderHour, dailyGoalReminderHour) || other.dailyGoalReminderHour == dailyGoalReminderHour)&&(identical(other.dailyGoalReminderMinute, dailyGoalReminderMinute) || other.dailyGoalReminderMinute == dailyGoalReminderMinute)&&(identical(other.weekStartMonday, weekStartMonday) || other.weekStartMonday == weekStartMonday)&&(identical(other.progressRange, progressRange) || other.progressRange == progressRange));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,themeMode,dailyGoalMinutes,focusAlertsEnabled,dailyGoalReminderEnabled,dailyGoalReminderHour,dailyGoalReminderMinute,weekStartMonday,progressRange);
}

@override
String toString() {
    return 'AppSettings(themeMode: $themeMode, dailyGoalMinutes: $dailyGoalMinutes, focusAlertsEnabled: $focusAlertsEnabled, dailyGoalReminderEnabled: $dailyGoalReminderEnabled, dailyGoalReminderHour: $dailyGoalReminderHour, dailyGoalReminderMinute: $dailyGoalReminderMinute, weekStartMonday: $weekStartMonday, progressRange: $progressRange)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String themeMode, int dailyGoalMinutes, bool focusAlertsEnabled, bool dailyGoalReminderEnabled, int dailyGoalReminderHour, int dailyGoalReminderMinute, bool weekStartMonday, String progressRange
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? dailyGoalMinutes = null,Object? focusAlertsEnabled = null,Object? dailyGoalReminderEnabled = null,Object? dailyGoalReminderHour = null,Object? dailyGoalReminderMinute = null,Object? weekStartMonday = null,Object? progressRange = null,}) {
  return _then(_AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,dailyGoalMinutes: null == dailyGoalMinutes ? _self.dailyGoalMinutes : dailyGoalMinutes // ignore: cast_nullable_to_non_nullable
as int,focusAlertsEnabled: null == focusAlertsEnabled ? _self.focusAlertsEnabled : focusAlertsEnabled // ignore: cast_nullable_to_non_nullable
as bool,dailyGoalReminderEnabled: null == dailyGoalReminderEnabled ? _self.dailyGoalReminderEnabled : dailyGoalReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,dailyGoalReminderHour: null == dailyGoalReminderHour ? _self.dailyGoalReminderHour : dailyGoalReminderHour // ignore: cast_nullable_to_non_nullable
as int,dailyGoalReminderMinute: null == dailyGoalReminderMinute ? _self.dailyGoalReminderMinute : dailyGoalReminderMinute // ignore: cast_nullable_to_non_nullable
as int,weekStartMonday: null == weekStartMonday ? _self.weekStartMonday : weekStartMonday // ignore: cast_nullable_to_non_nullable
as bool,progressRange: null == progressRange ? _self.progressRange : progressRange // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/support/settings/models/app_settings.dart';
import 'package:detox/features/support/settings/repositories/settings_repo.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';
import 'package:detox/services/logging/app_log.dart';
import 'package:detox/services/notifications/local.dart';

part 'state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  static SettingsCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<SettingsCubit>(context, listen: listen);

  final SettingsRepo _repo;
  final LocalNotificationHandler _notifications;
  final AnalyticsService _analytics;
  StreamSubscription<Map<String, dynamic>?>? _sub;
  String? _currentUid;
  Future<AppSettings>? _loadLocalFuture;

  SettingsCubit({
    SettingsRepo? repo,
    LocalNotificationHandler? notifications,
    AnalyticsService? analytics,
    SignOutCleanupRegistry? cleanupRegistry,
  })  : _repo = repo ?? SettingsRepo.ins,
        _notifications = notifications ?? LocalNotificationHandler.ins,
        _analytics = analytics ?? AnalyticsService.ins,
        super(SettingsState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
    unawaited(loadLocal());
  }

  Future<void> _clearOnSignOut() async {
    await _sub?.cancel();
    _sub = null;
    _currentUid = null;
    _loadLocalFuture = null;
    await _notifications.cancelDailyGoalReminder();
    if (!isClosed) {
      emit(SettingsState.def());
    }
    try {
      await _repo.clearLocalPreferences();
    } catch (_) {}
    if (!isClosed) {
      await loadLocal();
    }
  }

  Future<AppSettings> loadLocal() {
    return _loadLocalFuture ??= _loadLocal();
  }

  Future<AppSettings> _loadLocal() async {
    try {
      final local = await _repo.loadLocalPreferences();
      final updated = state.settings.copyWith(
        themeMode: local['themeMode'] as String? ?? state.settings.themeMode,
        dailyGoalMinutes:
            (local['dailyGoalMinutes'] as num?)?.toInt() ??
            state.settings.dailyGoalMinutes,
        focusAlertsEnabled:
            local['focusAlertsEnabled'] as bool? ??
            state.settings.focusAlertsEnabled,
        dailyGoalReminderEnabled:
            local['dailyGoalReminderEnabled'] as bool? ??
            state.settings.dailyGoalReminderEnabled,
        dailyGoalReminderHour:
            ((local['dailyGoalReminderHour'] as num?)?.toInt() ??
                    state.settings.dailyGoalReminderHour)
                .clamp(0, 23),
        dailyGoalReminderMinute:
            ((local['dailyGoalReminderMinute'] as num?)?.toInt() ??
                    state.settings.dailyGoalReminderMinute)
                .clamp(0, 59),
        weekStartMonday:
            local['weekStartMonday'] as bool? ?? state.settings.weekStartMonday,
        progressRange:
            local['progressRange'] as String? ?? state.settings.progressRange,
      );
      if (updated.dailyGoalReminderEnabled) {
        unawaited(
          _notifications.scheduleDailyGoalReminder(
            hour: updated.dailyGoalReminderHour,
            minute: updated.dailyGoalReminderMinute,
          ),
        );
      }
      if (!isClosed) {
        emit(state.copyWith(settings: updated));
      }
      return updated;
    } catch (_) {
      return state.settings;
    }
  }

  Future<AppSettings> startObserving(String uid) async {
    await loadLocal();
    if (_currentUid == uid && _sub != null) return state.settings;
    _currentUid = uid;
    await _sub?.cancel();

    final firstSnapshot = Completer<AppSettings>();

    _sub = _repo.observeSettings(uid).listen(
      (remoteData) {
        if (remoteData != null) {
          final parsed = AppSettings.fromJson(remoteData);
          final updated = state.settings.copyWith(
            dailyGoalMinutes: parsed.dailyGoalMinutes,
            weekStartMonday: parsed.weekStartMonday,
          );
          if (!isClosed) {
            emit(
              state.copyWith(
                settings: updated,
                fetch: state.fetch.toSuccess(data: updated),
              ),
            );
          }
          unawaited(
            _repo.updateLocalPreferences({
              'dailyGoalMinutes': updated.dailyGoalMinutes,
              'weekStartMonday': updated.weekStartMonday,
            }),
          );
          if (!firstSnapshot.isCompleted) {
            firstSnapshot.complete(updated);
          }
        } else if (!firstSnapshot.isCompleted) {
          firstSnapshot.complete(state.settings);
        }
      },
      onError: (Object e, StackTrace s) {
        'Error in observeSettings: $e\n$s'.appLog(
          tag: 'SETTINGS',
          level: AppLogLevel.error,
        );
        SyncStatusTracker.ins.reportError();
        if (!firstSnapshot.isCompleted) {
          firstSnapshot.complete(state.settings);
        }
      },
      onDone: () {
        if (!firstSnapshot.isCompleted) {
          firstSnapshot.complete(state.settings);
        }
      },
    );

    return firstSnapshot.future.timeout(
      const Duration(seconds: 2),
      onTimeout: () => state.settings,
    );
  }

  Map<String, dynamic> _toLocalPrefsMap(AppSettings s) => {
    'themeMode': s.themeMode,
    'dailyGoalMinutes': s.dailyGoalMinutes,
    'focusAlertsEnabled': s.focusAlertsEnabled,
    'dailyGoalReminderEnabled': s.dailyGoalReminderEnabled,
    'dailyGoalReminderHour': s.dailyGoalReminderHour,
    'dailyGoalReminderMinute': s.dailyGoalReminderMinute,
    'weekStartMonday': s.weekStartMonday,
    'progressRange': s.progressRange,
  };

  Future<void> _updateLocalOnlySettings(AppSettings newSettings) async {
    await loadLocal();
    if (isClosed) return;
    emit(state.copyWith(settings: newSettings));
    try {
      await _repo.updateLocalPreferences(_toLocalPrefsMap(newSettings));
    } catch (e, s) {
      'Failed to persist local preferences: $e\n$s'.appLog(
        tag: 'SETTINGS',
        level: AppLogLevel.error,
      );
    }
  }

  Future<void> _updateRemoteAndLocal(
    AppSettings newSettings, [
    String? uid,
  ]) async {
    await loadLocal();
    if (isClosed) return;
    emit(
      state.copyWith(
        settings: newSettings,
        update: state.update.toLoading(),
      ),
    );
    try {
      final targetUid = uid ?? _currentUid;
      if (targetUid != null) {
        await _repo.updateSettings(targetUid, newSettings.toJson());
      }
      await _repo.updateLocalPreferences(_toLocalPrefsMap(newSettings));
      if (!isClosed) {
        emit(state.copyWith(update: state.update.toSuccess()));
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(update: state.update.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            update: state.update.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  Future<void> setThemeMode(String mode) async {
    final normalized = switch (mode) {
      'light' || 'dark' || 'system' => mode,
      _ => 'system',
    };
    final updated = state.settings.copyWith(themeMode: normalized);
    await _updateLocalOnlySettings(updated);
  }

  Future<void> setDailyGoalMinutes(int minutes, [String? uid]) async {
    final clamped = minutes.clamp(10, 600);
    final updated = state.settings.copyWith(dailyGoalMinutes: clamped);
    await _updateRemoteAndLocal(updated, uid);
  }

  Future<void> toggleWeekStartMonday(bool val, [String? uid]) async {
    final updated = state.settings.copyWith(weekStartMonday: val);
    await _updateRemoteAndLocal(updated, uid);
  }

  Future<void> setProgressRange(String rangeKey) async {
    final updated = state.settings.copyWith(progressRange: rangeKey);
    await _updateLocalOnlySettings(updated);
  }

  Future<void> toggleFocusAlerts(bool enabled) async {
    final updated = state.settings.copyWith(focusAlertsEnabled: enabled);
    await _updateLocalOnlySettings(updated);
    unawaited(
      _analytics.logEvent('focus_alerts_toggled', {'enabled': enabled}),
    );
  }

  Future<bool> setDailyGoalReminder({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    final nextHour = (hour ?? state.settings.dailyGoalReminderHour).clamp(0, 23);
    final nextMinute = (minute ?? state.settings.dailyGoalReminderMinute).clamp(
      0,
      59,
    );
    final updated = state.settings.copyWith(
      dailyGoalReminderEnabled: enabled,
      dailyGoalReminderHour: nextHour,
      dailyGoalReminderMinute: nextMinute,
    );
    await _updateLocalOnlySettings(updated);

    bool result = true;
    if (enabled) {
      result = await _notifications.scheduleDailyGoalReminder(
        hour: nextHour,
        minute: nextMinute,
      );
    } else {
      await _notifications.cancelDailyGoalReminder();
    }

    unawaited(
      _analytics.logEvent('daily_goal_reminder_updated', {
        'enabled': enabled,
        'hour': nextHour,
        'minute': nextMinute,
      }),
    );
    return result;
  }

  @override
  Future<void> close() {
    unawaited(_sub?.cancel());
    return super.close();
  }
}

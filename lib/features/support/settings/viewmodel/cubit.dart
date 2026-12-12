import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/features/support/settings/models/app_settings.dart';
import 'package:detox/features/support/settings/repositories/settings_repo.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  static SettingsCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<SettingsCubit>(context, listen: listen);

  final SettingsRepo _repo;
  StreamSubscription<Map<String, dynamic>?>? _sub;
  String? _currentUid;
  Future<AppSettings>? _loadLocalFuture;

  SettingsCubit({
    SettingsRepo? repo,
    SignOutCleanupRegistry? cleanupRegistry,
  })  : _repo = repo ?? SettingsRepo.ins,
        super(SettingsState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
    unawaited(loadLocal());
  }

  Future<void> _clearOnSignOut() async {
    await _sub?.cancel();
    _sub = null;
    _currentUid = null;
    _loadLocalFuture = null;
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
        remindersEnabled:
            local['remindersEnabled'] as bool? ??
            state.settings.remindersEnabled,
        weekStartMonday:
            local['weekStartMonday'] as bool? ?? state.settings.weekStartMonday,
        progressRange:
            local['progressRange'] as String? ?? state.settings.progressRange,
      );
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

  Future<void> _updateLocalOnlySettings(AppSettings newSettings) async {
    await loadLocal();
    if (isClosed) return;
    emit(state.copyWith(settings: newSettings));
    try {
      await _repo.updateLocalPreferences({
        'themeMode': newSettings.themeMode,
        'dailyGoalMinutes': newSettings.dailyGoalMinutes,
        'remindersEnabled': newSettings.remindersEnabled,
        'weekStartMonday': newSettings.weekStartMonday,
        'progressRange': newSettings.progressRange,
      });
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
      await _repo.updateLocalPreferences({
        'themeMode': newSettings.themeMode,
        'dailyGoalMinutes': newSettings.dailyGoalMinutes,
        'remindersEnabled': newSettings.remindersEnabled,
        'weekStartMonday': newSettings.weekStartMonday,
        'progressRange': newSettings.progressRange,
      });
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

  Future<void> toggleReminders(bool val) async {
    final updated = state.settings.copyWith(remindersEnabled: val);
    await _updateLocalOnlySettings(updated);
  }

  @override
  Future<void> close() {
    unawaited(_sub?.cancel());
    return super.close();
  }
}

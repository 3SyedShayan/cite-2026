import 'dart:async';
import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/focus/domain/debug_focus_config.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/models/active_focus_session.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/focus/models/streak_stats.dart';
import 'package:detox/features/core/focus/repositories/focus_repo.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';
import 'package:detox/services/logging/app_log.dart';
import 'package:detox/services/notifications/local.dart';

part 'state.dart';

class FocusCubit extends Cubit<FocusState> {
  static FocusCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<FocusCubit>(context, listen: listen);

  static FocusCubit? maybeOf(BuildContext context, [bool listen = false]) {
    try {
      return BlocProvider.of<FocusCubit>(context, listen: listen);
    } catch (_) {
      return null;
    }
  }

  static const List<int> presetMinutes = [25, 45, 60];

  final FocusRepo _repo;
  final LocalNotificationHandler _notifications;
  final DateTime Function() _clock;
  final AnalyticsService _analytics;
  final bool enableTicker;

  Timer? _ticker;
  StreamSubscription<List<Map<String, dynamic>>>? _sessionsSub;
  Future<void>? _restoreFuture;
  String? _uid;
  bool _focusAlertsEnabled = true;

  bool get focusAlertsEnabled => _focusAlertsEnabled;

  FocusCubit({
    FocusRepo? repo,
    LocalNotificationHandler? notifications,
    DateTime Function()? clock,
    AnalyticsService? analytics,
    this.enableTicker = true,
    SignOutCleanupRegistry? cleanupRegistry,
  })  : _repo = repo ?? FocusRepo.ins,
        _notifications = notifications ?? LocalNotificationHandler.ins,
        _clock = clock ?? DateTime.now,
        _analytics = analytics ?? AnalyticsService.ins,
        super(FocusState.def()) {
    (cleanupRegistry ?? SignOutCleanupRegistry.ins).register(_clearOnSignOut);
  }

  Future<void> _clearOnSignOut() async {
    _stopTicker();
    await _sessionsSub?.cancel();
    _sessionsSub = null;
    _uid = null;
    _restoreFuture = null;
    await _notifications.cancelOngoingFocus();
    await _notifications.cancelFocusCompletion();
    await _repo.clearActiveSession();
    if (!isClosed) {
      emit(FocusState.def());
    }
  }

  /// Starts observing completed sessions for [uid] and restores any local active timer.
  Future<void> startObserving(String uid) async {
    await restoreActiveSession();
    if (_uid == uid && _sessionsSub != null) return;
    _uid = uid;
    await _sessionsSub?.cancel();
    if (isClosed) return;

    emit(state.copyWith(fetch: state.fetch.toLoading()));

    _sessionsSub = _repo.observeSessions(uid).listen(
      (rawList) {
        final records = <FocusSessionRecord>[];
        for (final raw in rawList) {
          try {
            records.add(FocusSessionRecord.fromJson(raw));
          } catch (e, s) {
            'Skipping malformed focus session record: $e\n$s'.appLog(
              tag: 'FOCUS',
              level: AppLogLevel.warning,
            );
          }
        }
        if (!isClosed) {
          emit(
            state.copyWith(
              sessions: records,
              fetch: state.fetch.toSuccess(data: records),
            ),
          );
        }
      },
      onError: (Object e, StackTrace s) {
        'Error observing focus sessions: $e\n$s'.appLog(
          tag: 'FOCUS',
          level: AppLogLevel.error,
        );
        SyncStatusTracker.ins.reportError();
        if (!isClosed) {
          final fault = e is Fault ? e : Fault.fromObjectAndStackTrace(e, s);
          emit(state.copyWith(fetch: state.fetch.toFailed(fault: fault)));
        }
      },
    );
  }

  /// Restores any persisted wall-clock active session and reconciles expiration.
  Future<void> restoreActiveSession({bool force = false}) {
    if (!force && _restoreFuture != null) return _restoreFuture!;
    return _restoreFuture = _doRestore();
  }

  Future<void> _doRestore() async {
    final raw = await _repo.loadActiveSession();
    if (raw == null) {
      _stopTicker();
      if (!isClosed && state.activeSession != null) {
        emit(state.copyWith(clearActiveSession: true, clearTickNow: true));
      }
      return;
    }

    ActiveFocusSession session;
    try {
      session = ActiveFocusSession.fromJson(raw);
    } catch (e, s) {
      'Corrupt active focus session cleared: $e\n$s'.appLog(
        tag: 'FOCUS',
        level: AppLogLevel.error,
      );
      await _repo.clearActiveSession();
      return;
    }

    final now = _clock();
    if (session.isExpiredAt(now)) {
      session = session.copyWith(hasCompleted: true);
      await _repo.saveActiveSession(session.toJson());
    }

    if (!isClosed) {
      emit(state.copyWith(activeSession: session, tickNow: now));
    }

    await _notifications.showOngoingFocus(
      plannedMinutes: session.plannedMinutes,
      startedAt: session.startedAt,
      targetEndAt: session.targetEndAt,
      isPaused: session.isPaused,
      pausedRemainingLabel: session.isPaused
          ? ActiveFocusSession.formatCountdown(
              Duration(seconds: session.remainingSecondsWhenPaused ?? 0),
            )
          : null,
      hasCompleted: session.hasCompleted,
    );

    if (!session.isPaused && !session.hasCompleted) {
      if (_focusAlertsEnabled && session.targetEndAt != null) {
        await _notifications.scheduleFocusCompletion(
          sessionId: session.sessionId,
          plannedMinutes: session.plannedMinutes,
          scheduledAt: session.targetEndAt!,
        );
      } else {
        await _notifications.cancelFocusCompletion();
      }
      _startTicker();
    } else {
      _stopTicker();
    }
  }

  /// Syncs the user's focus completion alert preference with any running timer.
  Future<void> setFocusAlertsEnabled(bool enabled) async {
    _focusAlertsEnabled = enabled;
    final current = state.activeSession;
    if (current != null &&
        !current.isPaused &&
        !current.hasCompleted &&
        current.targetEndAt != null) {
      if (enabled) {
        await _notifications.scheduleFocusCompletion(
          sessionId: current.sessionId,
          plannedMinutes: current.plannedMinutes,
          scheduledAt: current.targetEndAt!,
        );
      } else {
        await _notifications.cancelFocusCompletion();
      }
    }
  }

  void selectPresetMinutes(int minutes) {
    if (state.hasActiveSession) return;
    emit(
      state.copyWith(
        selectedMinutes: minutes,
        isDebugDurationSelected: false,
      ),
    );
  }

  void selectDebugPreset() {
    if (!kEnableDebugFocusTimer || state.hasActiveSession) return;
    emit(state.copyWith(isDebugDurationSelected: true));
  }

  /// Starts a new wall-clock focus session with the selected duration.
  Future<void> startSession() async {
    if (state.hasActiveSession) return;

    await _notifications.requestPermissions();
    _stopTicker();
    await _notifications.cancelFocusCompletion();
    await _notifications.cancelOngoingFocus();

    final now = _clock();
    final isDebug = kEnableDebugFocusTimer && state.isDebugDurationSelected;
    final durationSeconds =
        isDebug ? kDebugFocusDurationSeconds : state.selectedMinutes * 60;
    final plannedMinutes = isDebug ? 1 : state.selectedMinutes;
    final targetEndAt = now.add(Duration(seconds: durationSeconds));

    final session = ActiveFocusSession(
      sessionId: _generateSessionId(now),
      plannedMinutes: plannedMinutes,
      durationSeconds: durationSeconds,
      startedAt: now,
      targetEndAt: targetEndAt,
      remainingSecondsWhenPaused: null,
      isPaused: false,
      hasCompleted: false,
    );

    await _repo.saveActiveSession(session.toJson());
    await _notifications.showOngoingFocus(
      plannedMinutes: plannedMinutes,
      startedAt: now,
      targetEndAt: targetEndAt,
    );
    if (_focusAlertsEnabled) {
      await _notifications.scheduleFocusCompletion(
        sessionId: session.sessionId,
        plannedMinutes: plannedMinutes,
        scheduledAt: targetEndAt,
      );
    }

    if (!isClosed) {
      emit(state.copyWith(activeSession: session, tickNow: now));
    }
    _startTicker();
  }

  /// Pauses a running session and cancels its scheduled completion notification.
  Future<void> pauseTimer() async {
    final current = state.activeSession;
    if (current == null || current.isPaused || current.hasCompleted) return;

    final now = _clock();
    final rem = current.remainingDuration(now);
    final remSecs = (rem.inMilliseconds + 999) ~/ 1000;
    if (remSecs <= 0) {
      await _handleForegroundExpired(current, now);
      return;
    }

    _stopTicker();
    final paused = current.copyWith(
      isPaused: true,
      targetEndAt: null,
      remainingSecondsWhenPaused: remSecs,
    );

    await _notifications.cancelFocusCompletion();
    await _notifications.showOngoingFocus(
      plannedMinutes: paused.plannedMinutes,
      startedAt: paused.startedAt,
      isPaused: true,
      pausedRemainingLabel: ActiveFocusSession.formatCountdown(
        Duration(seconds: remSecs),
      ),
    );
    await _repo.saveActiveSession(paused.toJson());

    if (!isClosed) {
      emit(state.copyWith(activeSession: paused, tickNow: now));
    }
  }

  /// Resumes a paused session and reschedules its completion notification.
  Future<void> resumeTimer() async {
    final current = state.activeSession;
    if (current == null || !current.isPaused || current.hasCompleted) return;

    final remSecs = current.remainingSecondsWhenPaused ?? 0;
    if (remSecs <= 0) return;

    final now = _clock();
    final nextEnd = now.add(Duration(seconds: remSecs));
    final resumed = current.copyWith(
      isPaused: false,
      targetEndAt: nextEnd,
      remainingSecondsWhenPaused: null,
    );

    await _notifications.showOngoingFocus(
      plannedMinutes: resumed.plannedMinutes,
      startedAt: resumed.startedAt,
      targetEndAt: nextEnd,
    );
    if (_focusAlertsEnabled) {
      await _notifications.scheduleFocusCompletion(
        sessionId: resumed.sessionId,
        plannedMinutes: resumed.plannedMinutes,
        scheduledAt: nextEnd,
      );
    }
    await _repo.saveActiveSession(resumed.toJson());

    if (!isClosed) {
      emit(state.copyWith(activeSession: resumed, tickNow: now));
    }
    _startTicker();
  }

  /// Completes the active session, logs it to Firestore, and clears the timer.
  Future<void> completeSession() async {
    final current = state.activeSession;
    if (current == null) return;

    _stopTicker();
    final now = _clock();
    final elapsed = current.elapsedDuration(now);
    final completedMinutes = current.hasCompleted
        ? max(1, current.plannedMinutes)
        : max(1, (elapsed.inSeconds / 60).round());

    final record = FocusSessionRecord(
      id: current.sessionId,
      plannedMinutes: current.plannedMinutes,
      completedMinutes: completedMinutes,
      dateKey: ActiveFocusSession.formatLocalDateKey(now),
      startedAt: current.startedAt,
      completedAt: now,
    );

    if (!isClosed) {
      emit(state.copyWith(complete: state.complete.toLoading()));
    }

    try {
      await _notifications.cancelOngoingFocus();
      await _notifications.cancelFocusCompletion();
      await _repo.clearActiveSession();

      final uid = _uid;
      if (uid != null && uid.isNotEmpty) {
        await _repo.logCompletedSession(uid, record.toJson());
      }

      unawaited(
        _analytics.logEvent('focus_session_completed', {
          'planned_minutes': record.plannedMinutes,
          'completed_minutes': record.completedMinutes,
        }),
      );

      if (!isClosed) {
        final alreadyListed = state.sessions.any((s) => s.id == record.id);
        final updatedSessions =
            alreadyListed ? state.sessions : [record, ...state.sessions];
        emit(
          state.copyWith(
            clearActiveSession: true,
            clearTickNow: true,
            sessions: updatedSessions,
            complete: state.complete.toSuccess(data: record),
          ),
        );
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(complete: state.complete.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            complete: state.complete.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  /// Discards the active session without logging it.
  Future<void> resetTimer() async {
    _stopTicker();
    await _notifications.cancelOngoingFocus();
    await _notifications.cancelFocusCompletion();
    await _repo.clearActiveSession();
    if (!isClosed) {
      emit(state.copyWith(clearActiveSession: true, clearTickNow: true));
    }
  }

  void onAppPaused() {
    _stopTicker();
  }

  Future<void> onAppResumed() async {
    await restoreActiveSession(force: true);
  }

  void _startTicker() {
    if (!enableTicker) return;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_onTick());
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _onTick() async {
    if (isClosed) {
      _stopTicker();
      return;
    }
    final current = state.activeSession;
    if (current == null || current.isPaused || current.hasCompleted) {
      _stopTicker();
      return;
    }
    final now = _clock();
    if (current.isExpiredAt(now)) {
      await _handleForegroundExpired(current, now);
      return;
    }
    if (!isClosed) {
      emit(state.copyWith(tickNow: now));
    }
  }

  Future<void> _handleForegroundExpired(
    ActiveFocusSession current,
    DateTime now,
  ) async {
    _stopTicker();
    final completed = current.copyWith(hasCompleted: true);
    await _repo.saveActiveSession(completed.toJson());
    await _notifications.cancelFocusCompletion();
    await _notifications.showOngoingFocus(
      plannedMinutes: completed.plannedMinutes,
      startedAt: completed.startedAt,
      targetEndAt: completed.targetEndAt,
      hasCompleted: true,
    );
    if (_focusAlertsEnabled) {
      await _notifications.triggerFocusCompletionNow(
        sessionId: completed.sessionId,
        plannedMinutes: completed.plannedMinutes,
      );
    }
    if (!isClosed) {
      emit(state.copyWith(activeSession: completed, tickNow: now));
    }
  }

  String _generateSessionId(DateTime now) {
    final rnd = Random.secure();
    final suffix = List.generate(
      6,
      (_) => rnd.nextInt(36).toRadixString(36),
    ).join();
    return 'fs_${now.millisecondsSinceEpoch}_$suffix';
  }

  @override
  Future<void> close() {
    _stopTicker();
    unawaited(_sessionsSub?.cancel());
    return super.close();
  }
}

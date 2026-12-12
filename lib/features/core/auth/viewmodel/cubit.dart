import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/models/auth_user.dart';
import 'package:detox/features/core/auth/repositories/auth_repo.dart';
import 'package:detox/services/firebase/crash/crashlytics.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';
import 'package:detox/services/logging/app_log.dart';

part 'state.dart';

class AuthCubit extends Cubit<AuthState> {
  static AuthCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<AuthCubit>(context, listen: listen);

  final AuthRepo _repo;
  final SignOutCleanupRegistry _cleanupRegistry;
  final AnalyticsService _analytics;
  StreamSubscription<Map<String, dynamic>?>? _sub;
  StreamSubscription<FirestoreSyncStatus>? _syncSub;

  AuthCubit({
    AuthRepo? repo,
    SignOutCleanupRegistry? cleanupRegistry,
    AnalyticsService? analytics,
  })  : _repo = repo ?? AuthRepo.ins,
        _cleanupRegistry = cleanupRegistry ?? SignOutCleanupRegistry.ins,
        _analytics = analytics ?? AnalyticsService.ins,
        super(AuthState.def()) {
    _init();
  }

  SyncState _mapSyncStatus(FirestoreSyncStatus status) => switch (status) {
    FirestoreSyncStatus.connecting => SyncState.connecting,
    FirestoreSyncStatus.synced => SyncState.synced,
    FirestoreSyncStatus.offline => SyncState.offline,
  };

  void _init() {
    _syncSub = SyncStatusTracker.ins.stream.listen((status) {
      if (!isClosed && state.user != null) {
        emit(state.copyWith(syncState: _mapSyncStatus(status)));
      }
    });

    final current = _repo.currentUser;
    if (current != null) {
      final user = AuthUser.fromJson(current);
      emit(
        state.copyWith(
          user: user,
          syncState: _mapSyncStatus(SyncStatusTracker.ins.current),
        ),
      );
      unawaited(EnhancedCrashlytics.ins.setUserContext(userId: user.uid));
      unawaited(_analytics.identifyUser(uid: user.uid));
    }

    _sub = _repo.authStateChanges().listen((userData) {
      if (isClosed) return;
      if (userData != null) {
        final user = AuthUser.fromJson(userData);
        emit(
          state.copyWith(
            user: user,
            syncState: _mapSyncStatus(SyncStatusTracker.ins.current),
          ),
        );
        unawaited(EnhancedCrashlytics.ins.setUserContext(userId: user.uid));
        unawaited(_analytics.identifyUser(uid: user.uid));
      } else {
        emit(
          state.copyWith(
            clearUser: true,
            syncState: SyncState.offline,
          ),
        );
      }
    });
  }

  Future<void> signInWithGoogle() async {
    emit(state.copyWith(login: state.login.toLoading()));
    try {
      final raw = await _repo.signInWithGoogle();
      final user = AuthUser.fromJson(raw);
      try {
        await _repo.ensureUserProfile(raw);
      } catch (e, s) {
        'ensureUserProfile failed after login: $e\n$s'.appLog(
          tag: 'AUTH',
          level: AppLogLevel.warning,
        );
      }
      unawaited(EnhancedCrashlytics.ins.setUserContext(userId: user.uid));
      unawaited(_analytics.identifyUser(uid: user.uid));
      unawaited(_analytics.logEvent('login_google'));
      if (!isClosed) {
        emit(
          state.copyWith(
            user: user,
            syncState: _mapSyncStatus(SyncStatusTracker.ins.current),
            login: state.login.toSuccess(data: user),
          ),
        );
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(login: state.login.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            login: state.login.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(signOut: state.signOut.toLoading()));
    try {
      await _cleanupRegistry.runPreSignOut();
      await _repo.signOut();
      await _cleanupRegistry.runPostSignOut();
      SyncStatusTracker.ins.reset();
      unawaited(EnhancedCrashlytics.ins.clearUserContext());
      unawaited(_analytics.clearUser());
      if (!isClosed) {
        emit(
          state.copyWith(
            clearUser: true,
            syncState: SyncState.offline,
            signOut: state.signOut.toSuccess(),
          ),
        );
      }
    } on Fault catch (f) {
      if (!isClosed) {
        emit(state.copyWith(signOut: state.signOut.toFailed(fault: f)));
      }
    } catch (e, s) {
      if (!isClosed) {
        emit(
          state.copyWith(
            signOut: state.signOut.toFailed(
              fault: Fault.fromObjectAndStackTrace(e, s),
            ),
          ),
        );
      }
    }
  }

  void updateSyncState(SyncState syncState) {
    emit(state.copyWith(syncState: syncState));
  }

  @override
  Future<void> close() {
    unawaited(_sub?.cancel());
    unawaited(_syncSub?.cancel());
    return super.close();
  }
}

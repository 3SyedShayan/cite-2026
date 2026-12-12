import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/focus/models/active_focus_session.dart';
import 'package:detox/features/core/focus/repositories/focus_repo.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/services/notifications/local.dart';

class _MockFocusRepo extends Mock implements FocusRepo {}

class _MockLocalNotificationHandler extends Mock
    implements LocalNotificationHandler {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockFocusRepo repo;
  late _MockLocalNotificationHandler notifications;
  late _FakeAnalytics analytics;
  late SignOutCleanupRegistry cleanupRegistry;
  late DateTime now;
  Map<String, dynamic>? savedActiveSession;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    repo = _MockFocusRepo();
    notifications = _MockLocalNotificationHandler();
    analytics = _FakeAnalytics();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    now = DateTime(2026, 12, 12, 10, 0, 0);
    savedActiveSession = null;

    when(() => repo.loadActiveSession()).thenAnswer(
      (_) async => savedActiveSession == null
          ? null
          : Map<String, dynamic>.from(savedActiveSession!),
    );
    when(() => repo.saveActiveSession(any())).thenAnswer((inv) async {
      savedActiveSession = Map<String, dynamic>.from(
        inv.positionalArguments.first as Map<String, dynamic>,
      );
    });
    when(() => repo.clearActiveSession()).thenAnswer((_) async {
      savedActiveSession = null;
    });
    when(() => repo.observeSessions(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => repo.logCompletedSession(any(), any())).thenAnswer(
      (_) async {},
    );

    when(() => notifications.requestPermissions()).thenAnswer((_) async => true);
    when(
      () => notifications.showOngoingFocus(
        plannedMinutes: any(named: 'plannedMinutes'),
        startedAt: any(named: 'startedAt'),
        targetEndAt: any(named: 'targetEndAt'),
        isPaused: any(named: 'isPaused'),
        pausedRemainingLabel: any(named: 'pausedRemainingLabel'),
        hasCompleted: any(named: 'hasCompleted'),
      ),
    ).thenAnswer((_) async {});
    when(() => notifications.cancelOngoingFocus()).thenAnswer((_) async {});
    when(
      () => notifications.scheduleFocusCompletion(
        sessionId: any(named: 'sessionId'),
        plannedMinutes: any(named: 'plannedMinutes'),
        scheduledAt: any(named: 'scheduledAt'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => notifications.triggerFocusCompletionNow(
        sessionId: any(named: 'sessionId'),
        plannedMinutes: any(named: 'plannedMinutes'),
      ),
    ).thenAnswer((_) async {});
    when(() => notifications.cancelFocusCompletion()).thenAnswer((_) async {});
  });

  FocusCubit createCubit() => FocusCubit(
    repo: repo,
    notifications: notifications,
    clock: () => now,
    analytics: analytics,
    enableTicker: false,
    cleanupRegistry: cleanupRegistry,
  );

  group('FocusCubit notifications', () {
    test('startSession schedules completion when focusAlertsEnabled is true', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.setFocusAlertsEnabled(true);
      await cubit.startSession();

      verify(
        () => notifications.scheduleFocusCompletion(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: 25,
          scheduledAt: now.add(const Duration(minutes: 25)),
        ),
      ).called(1);
    });

    test('startSession skips completion schedule when focusAlertsEnabled is false', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.setFocusAlertsEnabled(false);
      await cubit.startSession();

      verifyNever(
        () => notifications.scheduleFocusCompletion(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: any(named: 'plannedMinutes'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );
    });

    test('pause cancels completion and resume reschedules only when enabled', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.startSession();
      clearInteractions(notifications);

      now = now.add(const Duration(minutes: 5));
      await cubit.pauseTimer();
      verify(() => notifications.cancelFocusCompletion()).called(1);

      await cubit.setFocusAlertsEnabled(false);
      clearInteractions(notifications);
      await cubit.resumeTimer();
      verifyNever(
        () => notifications.scheduleFocusCompletion(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: any(named: 'plannedMinutes'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );

      await cubit.setFocusAlertsEnabled(true);
      verify(
        () => notifications.scheduleFocusCompletion(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: 25,
          scheduledAt: any(named: 'scheduledAt'),
        ),
      ).called(1);
    });

    test('setFocusAlertsEnabled cancels and reschedules an active running timer', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.startSession();
      clearInteractions(notifications);

      await cubit.setFocusAlertsEnabled(false);
      verify(() => notifications.cancelFocusCompletion()).called(1);

      await cubit.setFocusAlertsEnabled(true);
      verify(
        () => notifications.scheduleFocusCompletion(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: 25,
          scheduledAt: any(named: 'scheduledAt'),
        ),
      ).called(1);
    });

    test('pause when already expired triggers foreground completion alert only when enabled', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.startSession();
      now = now.add(const Duration(minutes: 25));
      await cubit.pauseTimer();

      verify(
        () => notifications.triggerFocusCompletionNow(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: 25,
        ),
      ).called(1);

      // Now verify disabled suppresses triggerFocusCompletionNow.
      await cubit.resetTimer();
      await cubit.setFocusAlertsEnabled(false);
      clearInteractions(notifications);

      await cubit.startSession();
      now = now.add(const Duration(minutes: 25));
      await cubit.pauseTimer();

      verifyNever(
        () => notifications.triggerFocusCompletionNow(
          sessionId: any(named: 'sessionId'),
          plannedMinutes: any(named: 'plannedMinutes'),
        ),
      );
    });

    test('completeSession and resetTimer cancel ongoing and completion notifications', () async {
      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.startSession();
      clearInteractions(notifications);
      await cubit.completeSession();

      verify(() => notifications.cancelOngoingFocus()).called(1);
      verify(() => notifications.cancelFocusCompletion()).called(1);

      await cubit.startSession();
      clearInteractions(notifications);
      await cubit.resetTimer();

      verify(() => notifications.cancelOngoingFocus()).called(1);
      verify(() => notifications.cancelFocusCompletion()).called(1);
    });

    test('restoreActiveSession reschedules running timer when alerts enabled', () async {
      final targetEnd = now.add(const Duration(minutes: 15));
      savedActiveSession = ActiveFocusSession(
        sessionId: 'fs_1',
        plannedMinutes: 25,
        durationSeconds: 1500,
        startedAt: now.subtract(const Duration(minutes: 10)),
        targetEndAt: targetEnd,
      ).toJson();

      final cubit = createCubit();
      addTearDown(cubit.close);

      await cubit.restoreActiveSession();

      verify(
        () => notifications.scheduleFocusCompletion(
          sessionId: 'fs_1',
          plannedMinutes: 25,
          scheduledAt: targetEnd,
        ),
      ).called(1);
    });
  });
}

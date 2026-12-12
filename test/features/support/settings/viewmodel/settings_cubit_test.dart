import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/support/settings/repositories/settings_repo.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/services/notifications/local.dart';

class _MockSettingsRepo extends Mock implements SettingsRepo {}

class _MockLocalNotificationHandler extends Mock
    implements LocalNotificationHandler {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockSettingsRepo repo;
  late _MockLocalNotificationHandler notifications;
  late _FakeAnalytics analytics;
  late SignOutCleanupRegistry cleanupRegistry;
  late Map<String, dynamic> localStore;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    repo = _MockSettingsRepo();
    notifications = _MockLocalNotificationHandler();
    analytics = _FakeAnalytics();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    localStore = <String, dynamic>{
      'themeMode': 'system',
      'dailyGoalMinutes': 60,
      'focusAlertsEnabled': true,
      'dailyGoalReminderEnabled': false,
      'dailyGoalReminderHour': 9,
      'dailyGoalReminderMinute': 0,
      'weekStartMonday': false,
      'progressRange': '1m',
    };

    when(() => repo.loadLocalPreferences()).thenAnswer(
      (_) async => Map<String, dynamic>.from(localStore),
    );
    when(() => repo.updateLocalPreferences(any())).thenAnswer((inv) async {
      final patch = inv.positionalArguments.first as Map<String, dynamic>;
      localStore.addAll(patch);
    });
    when(() => repo.clearLocalPreferences()).thenAnswer((_) async {
      localStore.remove('dailyGoalMinutes');
      localStore.remove('focusAlertsEnabled');
      localStore.remove('dailyGoalReminderEnabled');
      localStore.remove('dailyGoalReminderHour');
      localStore.remove('dailyGoalReminderMinute');
      localStore.remove('weekStartMonday');
      localStore.remove('progressRange');
    });
    when(() => repo.observeSettings(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => repo.updateSettings(any(), any())).thenAnswer((_) async {});
    when(
      () => notifications.scheduleDailyGoalReminder(
        hour: any(named: 'hour'),
        minute: any(named: 'minute'),
      ),
    ).thenAnswer((_) async => true);
    when(() => notifications.cancelDailyGoalReminder()).thenAnswer(
      (_) async {},
    );
  });

  group('SettingsCubit', () {
    test('persists themeMode across light, dark, and system', () async {
      final cubit = SettingsCubit(
        repo: repo,
        notifications: notifications,
        analytics: analytics,
        cleanupRegistry: cleanupRegistry,
      );
      addTearDown(cubit.close);
      await cubit.loadLocal();

      await cubit.setThemeMode('dark');
      expect(cubit.state.settings.themeMode, 'dark');
      expect(localStore['themeMode'], 'dark');

      await cubit.setThemeMode('light');
      expect(cubit.state.settings.themeMode, 'light');
      expect(localStore['themeMode'], 'light');

      await cubit.setThemeMode('invalid');
      expect(cubit.state.settings.themeMode, 'system');
      expect(localStore['themeMode'], 'system');
    });

    test('toggles focusAlertsEnabled and persists locally', () async {
      final cubit = SettingsCubit(
        repo: repo,
        notifications: notifications,
        analytics: analytics,
        cleanupRegistry: cleanupRegistry,
      );
      addTearDown(cubit.close);
      await cubit.loadLocal();

      expect(cubit.state.settings.focusAlertsEnabled, isTrue);

      await cubit.toggleFocusAlerts(false);
      expect(cubit.state.settings.focusAlertsEnabled, isFalse);
      expect(localStore['focusAlertsEnabled'], isFalse);

      await cubit.toggleFocusAlerts(true);
      expect(cubit.state.settings.focusAlertsEnabled, isTrue);
      expect(localStore['focusAlertsEnabled'], isTrue);
    });

    test(
      'setDailyGoalReminder schedules when enabled and cancels when disabled',
      () async {
        final cubit = SettingsCubit(
          repo: repo,
          notifications: notifications,
          analytics: analytics,
          cleanupRegistry: cleanupRegistry,
        );
        addTearDown(cubit.close);
        await cubit.loadLocal();

        final ok = await cubit.setDailyGoalReminder(
          enabled: true,
          hour: 20,
          minute: 30,
        );
        expect(ok, isTrue);
        expect(cubit.state.settings.dailyGoalReminderEnabled, isTrue);
        expect(cubit.state.settings.dailyGoalReminderHour, 20);
        expect(cubit.state.settings.dailyGoalReminderMinute, 30);
        expect(localStore['dailyGoalReminderEnabled'], isTrue);
        expect(localStore['dailyGoalReminderHour'], 20);
        expect(localStore['dailyGoalReminderMinute'], 30);
        verify(
          () => notifications.scheduleDailyGoalReminder(hour: 20, minute: 30),
        ).called(1);

        await cubit.setDailyGoalReminder(enabled: false);
        expect(cubit.state.settings.dailyGoalReminderEnabled, isFalse);
        expect(localStore['dailyGoalReminderEnabled'], isFalse);
        verify(() => notifications.cancelDailyGoalReminder()).called(1);
      },
    );

    test(
      'loadLocal reconciles scheduled daily reminder when already enabled',
      () async {
        localStore['dailyGoalReminderEnabled'] = true;
        localStore['dailyGoalReminderHour'] = 7;
        localStore['dailyGoalReminderMinute'] = 45;

        final cubit = SettingsCubit(
          repo: repo,
          notifications: notifications,
          analytics: analytics,
          cleanupRegistry: cleanupRegistry,
        );
        addTearDown(cubit.close);
        await cubit.loadLocal();

        expect(cubit.state.settings.dailyGoalReminderEnabled, isTrue);
        expect(cubit.state.settings.dailyGoalReminderHour, 7);
        expect(cubit.state.settings.dailyGoalReminderMinute, 45);
        verify(
          () => notifications.scheduleDailyGoalReminder(hour: 7, minute: 45),
        ).called(1);
      },
    );

    test(
      'preserves themeMode across sign-out cleanup while resetting user-scoped prefs and cancelling daily reminder',
      () async {
        final cubit = SettingsCubit(
          repo: repo,
          notifications: notifications,
          analytics: analytics,
          cleanupRegistry: cleanupRegistry,
        );
        addTearDown(cubit.close);
        await cubit.loadLocal();

        await cubit.setThemeMode('dark');
        await cubit.setDailyGoalMinutes(90, 'uid_1');
        await cubit.setProgressRange('3m');
        await cubit.setDailyGoalReminder(enabled: true, hour: 18, minute: 15);

        await cleanupRegistry.runPreSignOut();
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.settings.themeMode, 'dark');
        expect(cubit.state.settings.dailyGoalMinutes, 60);
        expect(cubit.state.settings.progressRange, '1m');
        expect(cubit.state.settings.dailyGoalReminderEnabled, isFalse);
        expect(cubit.state.settings.focusAlertsEnabled, isTrue);
        verify(() => notifications.cancelDailyGoalReminder()).called(1);
        verify(() => repo.clearLocalPreferences()).called(1);
      },
    );
  });
}

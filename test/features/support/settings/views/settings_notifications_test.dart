import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/repositories/auth_repo.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/repositories/focus_repo.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/repositories/leaderboard_repo.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/repositories/rewards_repo.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/settings/repositories/settings_repo.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/features/support/settings/views/settings/settings.dart';
import 'package:detox/router/router.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/services/notifications/local.dart';

class _MockSettingsRepo extends Mock implements SettingsRepo {}

class _MockAuthRepo extends Mock implements AuthRepo {}

class _MockRewardsRepo extends Mock implements RewardsRepo {}

class _MockLeaderboardRepo extends Mock implements LeaderboardRepo {}

class _MockFocusRepo extends Mock implements FocusRepo {}

class _MockLocalNotificationHandler extends Mock
    implements LocalNotificationHandler {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> identifyUser({
    required String uid,
    Map<String, String>? userProperties,
  }) async {}

  @override
  Future<void> clearUser() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockSettingsRepo settingsRepo;
  late _MockAuthRepo authRepo;
  late _MockRewardsRepo rewardsRepo;
  late _MockLeaderboardRepo leaderboardRepo;
  late _MockFocusRepo focusRepo;
  late _MockLocalNotificationHandler notifications;
  late LocalNotificationHandler previousNotifications;
  late SettingsRepo previousSettingsRepo;
  late _FakeAnalytics analytics;
  late SignOutCleanupRegistry cleanupRegistry;
  late Map<String, dynamic> localStore;

  setUpAll(() {
    registerFallbackValue(<String, dynamic>{});
  });

  setUp(() {
    previousNotifications = LocalNotificationHandler.ins;
    previousSettingsRepo = SettingsRepo.ins;

    settingsRepo = _MockSettingsRepo();
    authRepo = _MockAuthRepo();
    rewardsRepo = _MockRewardsRepo();
    leaderboardRepo = _MockLeaderboardRepo();
    focusRepo = _MockFocusRepo();
    notifications = _MockLocalNotificationHandler();
    analytics = _FakeAnalytics();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();

    LocalNotificationHandler.ins = notifications;
    SettingsRepo.ins = settingsRepo;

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

    when(() => settingsRepo.loadLocalPreferences()).thenAnswer(
      (_) async => Map<String, dynamic>.from(localStore),
    );
    when(() => settingsRepo.updateLocalPreferences(any())).thenAnswer(
      (inv) async {
        localStore.addAll(inv.positionalArguments.first as Map<String, dynamic>);
      },
    );
    when(() => settingsRepo.clearLocalPreferences()).thenAnswer((_) async {});
    when(() => settingsRepo.observeSettings(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => settingsRepo.updateSettings(any(), any())).thenAnswer(
      (_) async {},
    );

    when(() => authRepo.currentUser).thenReturn(null);
    when(() => authRepo.authStateChanges()).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => rewardsRepo.observeProfile(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => focusRepo.loadActiveSession()).thenAnswer((_) async => null);
    when(() => focusRepo.observeSessions(any())).thenAnswer(
      (_) => const Stream.empty(),
    );

    when(() => notifications.requestPermissions()).thenAnswer((_) async => true);
    when(
      () => notifications.scheduleDailyGoalReminder(
        hour: any(named: 'hour'),
        minute: any(named: 'minute'),
      ),
    ).thenAnswer((_) async => true);
    when(() => notifications.cancelDailyGoalReminder()).thenAnswer(
      (_) async {},
    );
    when(() => notifications.triggerDailyGoalReminderNow()).thenAnswer(
      (_) async {},
    );

    addTearDown(() {
      LocalNotificationHandler.ins = previousNotifications;
      SettingsRepo.ins = previousSettingsRepo;
    });
  });

  Widget buildHarness(SettingsCubit settingsCubit) {
    final authCubit = AuthCubit(
      repo: authRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final rewardsCubit = RewardsCubit(
      repo: rewardsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final leaderboardCubit = LeaderboardCubit(
      repo: leaderboardRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final focusCubit = FocusCubit(
      repo: focusRepo,
      notifications: notifications,
      analytics: analytics,
      enableTicker: false,
      cleanupRegistry: cleanupRegistry,
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider.value(value: settingsCubit),
        BlocProvider.value(value: rewardsCubit),
        BlocProvider.value(value: leaderboardCubit),
        BlocProvider.value(value: focusCubit),
      ],
      child: MaterialApp(
        theme: ThemeData.light(),
        scaffoldMessengerKey: scaffoldMessengerKey,
        initialRoute: AppRoutes.settings,
        routes: {
          AppRoutes.settings: (_) => const SettingsScreen(),
        },
      ),
    );
  }

  group('SettingsScreen notifications UI', () {
    testWidgets(
      'renders notification switches, reveals reminder time on enable, and updates via time picker',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final settingsCubit = SettingsCubit(
          repo: settingsRepo,
          notifications: notifications,
          analytics: analytics,
          cleanupRegistry: cleanupRegistry,
        );
        addTearDown(settingsCubit.close);
        await settingsCubit.loadLocal();

        await tester.pumpWidget(buildHarness(settingsCubit));
        await tester.pumpAndSettle();

        expect(find.text('NOTIFICATIONS'), findsOneWidget);
        expect(find.text('Focus completion alerts'), findsOneWidget);
        expect(find.text('Daily study goal reminder'), findsOneWidget);
        expect(find.text('Reminder time'), findsNothing);

        final switches = tester.widgetList<Switch>(find.byType(Switch)).toList();
        // Switch 0 = Focus completion alerts (true), Switch 1 = Daily reminder (false)
        expect(switches[0].value, isTrue);
        expect(switches[1].value, isFalse);

        // Scroll to make sure switches and time row are visible.
        await tester.ensureVisible(find.text('Daily study goal reminder'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(Switch).at(1));
        await tester.pumpAndSettle();

        expect(find.text('Reminder time'), findsOneWidget);
        expect(find.text('9:00 AM'), findsOneWidget);
        verify(
          () => notifications.scheduleDailyGoalReminder(hour: 9, minute: 0),
        ).called(1);

        // Open time picker and confirm default/selected time.
        await tester.ensureVisible(find.text('Reminder time'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reminder time'));
        await tester.pumpAndSettle();

        expect(find.text('DAILY STUDY GOAL REMINDER'), findsOneWidget);

        // Switch to keyboard input mode in TimePicker so we can deterministically set 20:30.
        final keyboardToggle = find.byIcon(Icons.keyboard_outlined);
        if (keyboardToggle.evaluate().isNotEmpty) {
          await tester.tap(keyboardToggle);
          await tester.pumpAndSettle();
          final fields = find.byType(TextFormField);
          if (fields.evaluate().length >= 2) {
            await tester.enterText(fields.at(0), '8');
            await tester.enterText(fields.at(1), '30');
            final pmFinder = find.text('PM');
            if (pmFinder.evaluate().isNotEmpty) {
              await tester.tap(pmFinder.last);
            }
          }
        }

        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        expect(settingsCubit.state.settings.dailyGoalReminderHour, 20);
        expect(settingsCubit.state.settings.dailyGoalReminderMinute, 30);
        expect(find.text('8:30 PM'), findsOneWidget);
        verify(
          () => notifications.scheduleDailyGoalReminder(hour: 20, minute: 30),
        ).called(1);
      },
    );

    testWidgets(
      'keeps daily reminder off and shows info snackbar when permission is denied',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1400));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        when(() => notifications.requestPermissions()).thenAnswer(
          (_) async => false,
        );

        final settingsCubit = SettingsCubit(
          repo: settingsRepo,
          notifications: notifications,
          analytics: analytics,
          cleanupRegistry: cleanupRegistry,
        );
        addTearDown(settingsCubit.close);
        await settingsCubit.loadLocal();

        await tester.pumpWidget(buildHarness(settingsCubit));
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Daily study goal reminder'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(Switch).at(1));
        await tester.pumpAndSettle();

        expect(settingsCubit.state.settings.dailyGoalReminderEnabled, isFalse);
        expect(find.text('Reminder time'), findsNothing);
        expect(
          find.text(
            'Please enable notifications in system settings to receive daily reminders.',
          ),
          findsOneWidget,
        );
        verifyNever(
          () => notifications.scheduleDailyGoalReminder(
            hour: any(named: 'hour'),
            minute: any(named: 'minute'),
          ),
        );
      },
    );
  });
}

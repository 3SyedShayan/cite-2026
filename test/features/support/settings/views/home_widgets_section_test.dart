import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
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
import 'package:detox/features/support/home_widgets/domain/motivation_quotes.dart';
import 'package:detox/features/support/home_widgets/models/motivation_widget_snapshot.dart';
import 'package:detox/features/support/settings/repositories/settings_repo.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/features/support/settings/views/settings/settings.dart';
import 'package:detox/router/router.dart';
import 'package:detox/services/notifications/local.dart';

class _MockAuthRepo extends Mock implements AuthRepo {}

class _MockSettingsRepo extends Mock implements SettingsRepo {}

class _MockFocusRepo extends Mock implements FocusRepo {}

class _MockRewardsRepo extends Mock implements RewardsRepo {}

class _MockLeaderboardRepo extends Mock implements LeaderboardRepo {}

class _MockLocalNotifications extends Mock implements LocalNotificationHandler {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockAuthRepo authRepo;
  late _MockSettingsRepo settingsRepo;
  late _MockFocusRepo focusRepo;
  late _MockRewardsRepo rewardsRepo;
  late _MockLeaderboardRepo leaderboardRepo;
  late _MockLocalNotifications notifications;
  late _FakeAnalytics analytics;
  late SignOutCleanupRegistry cleanupRegistry;
  late Map<String, Object?> widgetStore;

  const channel = MethodChannel('home_widget');

  setUp(() {
    authRepo = _MockAuthRepo();
    settingsRepo = _MockSettingsRepo();
    focusRepo = _MockFocusRepo();
    rewardsRepo = _MockRewardsRepo();
    leaderboardRepo = _MockLeaderboardRepo();
    notifications = _MockLocalNotifications();
    analytics = _FakeAnalytics();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    widgetStore = <String, Object?>{};

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'getWidgetData':
              final args = call.arguments as Map<Object?, Object?>;
              final id = args['id'] as String;
              return widgetStore[id] ?? args['defaultValue'];
            case 'saveWidgetData':
              final args = call.arguments as Map<Object?, Object?>;
              widgetStore[args['id'] as String] = args['data'];
              return true;
            case 'updateWidget':
            case 'registerBackgroundCallback':
            case 'isRequestPinWidgetSupported':
            case 'setAppGroupId':
              return true;
            default:
              return null;
          }
        });

    when(() => authRepo.currentUser).thenReturn(null);
    when(() => authRepo.authStateChanges()).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => settingsRepo.loadLocalPreferences()).thenAnswer(
      (_) async => <String, dynamic>{},
    );
    when(() => focusRepo.observeSessions(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
    when(() => rewardsRepo.observeProfile(any())).thenAnswer(
      (_) => const Stream.empty(),
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('SettingsScreen renders Home Screen Widgets previews and shuffles quote',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => AuthCubit(
              repo: authRepo,
              analytics: analytics,
              cleanupRegistry: cleanupRegistry,
            ),
          ),
          BlocProvider(
            create: (_) => SettingsCubit(
              repo: settingsRepo,
              notifications: notifications,
              cleanupRegistry: cleanupRegistry,
            ),
          ),
          BlocProvider(
            create: (_) => FocusCubit(
              repo: focusRepo,
              notifications: notifications,
              analytics: analytics,
              enableTicker: false,
              cleanupRegistry: cleanupRegistry,
            ),
          ),
          BlocProvider(
            create: (_) => RewardsCubit(
              repo: rewardsRepo,
              analytics: analytics,
              cleanupRegistry: cleanupRegistry,
            ),
          ),
          BlocProvider(
            create: (_) => LeaderboardCubit(
              repo: leaderboardRepo,
              analytics: analytics,
              cleanupRegistry: cleanupRegistry,
            ),
          ),
        ],
        child: MaterialApp(
          theme: materialLightTheme,
          scaffoldMessengerKey: scaffoldMessengerKey,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('HOME SCREEN WIDGETS'), findsOneWidget);
    expect(find.text('DAILY FOCUS WIDGET'), findsOneWidget);
    expect(find.text('DAILY QUOTE & QUEST WIDGET'), findsOneWidget);
    expect(find.text('Pin Focus'), findsOneWidget);
    expect(find.text('Pin Quote'), findsOneWidget);

    final initialQuote = MotivationQuotes.quoteFor(now: DateTime.now(), offset: 0);
    final nextQuote = MotivationQuotes.quoteFor(now: DateTime.now(), offset: 1);
    expect(find.text('“${initialQuote.text}”'), findsOneWidget);

    await tester.ensureVisible(find.text('Shuffle Widget Quote'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Shuffle Widget Quote'));
    await tester.pumpAndSettle();

    expect(find.text('“${nextQuote.text}”'), findsOneWidget);
    expect(widgetStore[HomeWidgetKeys.quoteOffset], 1);
    expect(widgetStore[HomeWidgetKeys.quoteText], nextQuote.text);
    expect(
      find.text('Updated quote on your home screen widgets.'),
      findsOneWidget,
    );
  });
}

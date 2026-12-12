import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/home_widgets/domain/motivation_quotes.dart';
import 'package:detox/features/support/home_widgets/models/motivation_widget_snapshot.dart';
import 'package:detox/features/support/home_widgets/services/home_widget_service.dart';
import 'package:detox/features/support/settings/models/app_settings.dart';

class _FakeHomeWidgetAdapter implements HomeWidgetPlatformAdapter {
  final Map<String, Object?> store = {};
  final List<String> updatedAndroid = [];
  final List<String> updatedIos = [];
  final List<List<DateTime>> scheduledTimes = [];
  final List<String> cancelledAndroid = [];
  final StreamController<Uri?> clickController = StreamController<Uri?>.broadcast();

  Uri? initialUri;
  bool pinSupported = true;
  final List<String> pinnedWidgets = [];
  String? appGroupId;

  @override
  Future<bool?> setAppGroupId(String groupId) async {
    appGroupId = groupId;
    return true;
  }

  @override
  Future<bool?> saveWidgetData<T>(String id, T? data) async {
    if (data == null) {
      store.remove(id);
    } else {
      store[id] = data;
    }
    return true;
  }

  @override
  Future<T?> getWidgetData<T>(String id, {T? defaultValue}) async {
    final val = store[id];
    if (val is T) return val;
    return defaultValue;
  }

  @override
  Future<bool?> updateWidget({
    String? iOSName,
    String? qualifiedAndroidName,
  }) async {
    if (qualifiedAndroidName != null) updatedAndroid.add(qualifiedAndroidName);
    if (iOSName != null) updatedIos.add(iOSName);
    return true;
  }

  @override
  Future<bool?> scheduleWidgetUpdates(
    List<DateTime> updateTimes, {
    String? qualifiedAndroidName,
  }) async {
    scheduledTimes.add(updateTimes);
    return true;
  }

  @override
  Future<bool?> cancelScheduledWidgetUpdates({
    String? qualifiedAndroidName,
  }) async {
    if (qualifiedAndroidName != null) cancelledAndroid.add(qualifiedAndroidName);
    return true;
  }

  @override
  Future<bool?> isRequestPinWidgetSupported() async => pinSupported;

  @override
  Future<void> requestPinWidget({String? qualifiedAndroidName}) async {
    if (qualifiedAndroidName != null) pinnedWidgets.add(qualifiedAndroidName);
  }

  @override
  Future<Uri?> initiallyLaunchedFromHomeWidget() async => initialUri;

  @override
  Stream<Uri?> get widgetClicked => clickController.stream;

  @override
  Future<bool?> registerInteractivityCallback(
    FutureOr<void> Function(Uri?) callback,
  ) async => true;
}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  final List<String> events = [];

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {
    events.add(name);
  }
}

void main() {
  late _FakeHomeWidgetAdapter adapter;
  late _FakeAnalytics analytics;
  late SignOutCleanupRegistry cleanupRegistry;
  late HomeWidgetService service;
  late DateTime fixedNow;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    adapter = _FakeHomeWidgetAdapter();
    analytics = _FakeAnalytics();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    fixedNow = DateTime(2026, 12, 12, 13, 30);
    service = HomeWidgetService.forTesting(
      adapter,
      clock: () => fixedNow,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
  });

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await adapter.clickController.close();
  });

  group('HomeWidgetDestination.parseUri', () {
    test('maps deep links accurately and ignores shuffle action', () {
      expect(
        HomeWidgetDestination.parseUri(Uri.parse('detox://focus?homeWidget')),
        HomeWidgetDestination.focus,
      );
      expect(
        HomeWidgetDestination.parseUri(Uri.parse('detox://progress?homeWidget')),
        HomeWidgetDestination.progress,
      );
      expect(
        HomeWidgetDestination.parseUri(Uri.parse('detox://home?homeWidget')),
        HomeWidgetDestination.home,
      );
      expect(
        HomeWidgetDestination.parseUri(Uri.parse('detox://shuffle_quote')),
        isNull,
      );
      expect(HomeWidgetDestination.parseUri(null), isNull);
    });
  });

  group('HomeWidgetService', () {
    test('syncFromState writes snapshot keys and deduplicates identical syncs', () async {
      final focusState = FocusState.def().copyWith(
        sessions: [
          FocusSessionRecord(
            id: 's1',
            plannedMinutes: 45,
            completedMinutes: 45,
            dateKey: '2026-12-12',
            startedAt: DateTime(2026, 12, 12, 10, 0),
            completedAt: DateTime(2026, 12, 12, 10, 45),
          ),
        ],
      );
      final rewardsState = RewardsState.def();
      const settings = AppSettings(dailyGoalMinutes: 60, themeMode: 'light');

      final first = await service.syncFromState(
        isSignedIn: true,
        focusState: focusState,
        rewardsState: rewardsState,
        settings: settings,
      );
      expect(first, isTrue);
      expect(adapter.store[HomeWidgetKeys.isSignedIn], isTrue);
      expect(adapter.store[HomeWidgetKeys.todayMinutes], 45);
      expect(adapter.store[HomeWidgetKeys.dailyGoalMinutes], 60);
      expect(adapter.store[HomeWidgetKeys.currentStreak], 1);
      expect(adapter.updatedAndroid.length, 2);
      expect(adapter.scheduledTimes, isNotEmpty);

      final second = await service.syncFromState(
        isSignedIn: true,
        focusState: focusState,
        rewardsState: rewardsState,
        settings: settings,
      );
      expect(second, isFalse);
      expect(adapter.updatedAndroid.length, 2);
    });

    test('shuffleQuote increments offset and refreshes both widgets', () async {
      await service.init();
      final quote = await service.shuffleQuote();

      expect(service.quoteOffset, 1);
      expect(adapter.store[HomeWidgetKeys.quoteOffset], 1);
      expect(
        quote,
        MotivationQuotes.quoteFor(now: fixedNow, offset: 1),
      );
      expect(adapter.store[HomeWidgetKeys.quoteText], quote.text);
      expect(adapter.updatedAndroid.length, 2);
      expect(analytics.events, contains('home_widget_quote_shuffled'));
    });

    test('clearOnSignOut resets widget data and cancels Android schedules', () async {
      await service.init();
      await service.shuffleQuote();
      expect(service.quoteOffset, 1);

      await cleanupRegistry.runPreSignOut();

      expect(service.quoteOffset, 0);
      expect(adapter.store[HomeWidgetKeys.isSignedIn], isFalse);
      expect(adapter.store[HomeWidgetKeys.todayMinutes], 0);
      expect(adapter.cancelledAndroid.length, 2);
    });

    test('consumes initial launch destination once and streams subsequent clicks', () async {
      adapter.initialUri = Uri.parse('detox://progress?homeWidget');
      expect(
        await service.consumeInitialDestination(),
        HomeWidgetDestination.progress,
      );
      expect(await service.consumeInitialDestination(), isNull);

      final emitted = <HomeWidgetDestination>[];
      final sub = service.destinationStream.listen(emitted.add);
      adapter.clickController.add(Uri.parse('detox://focus?homeWidget'));
      adapter.clickController.add(Uri.parse('detox://shuffle_quote'));
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(emitted, [HomeWidgetDestination.focus]);
    });

    test('nextMidnightUpdateTimes schedules next 3 local midnights + 1m', () {
      final times = HomeWidgetService.nextMidnightUpdateTimes(fixedNow);
      expect(times, [
        DateTime(2026, 12, 13, 0, 1),
        DateTime(2026, 12, 14, 0, 1),
        DateTime(2026, 12, 15, 0, 1),
      ]);
    });
  });
}

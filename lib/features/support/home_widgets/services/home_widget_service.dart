import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/models/active_focus_session.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/models/daily_quest.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/home_widgets/domain/motivation_quotes.dart';
import 'package:detox/features/support/home_widgets/models/motivation_widget_snapshot.dart';
import 'package:detox/features/support/settings/models/app_settings.dart';
import 'package:detox/services/logging/app_log.dart';

/// Identifies each native home screen widget shipped by Detox.
enum DetoxWidgetKind {
  motivation(
    androidQualifiedName:
        'com.example.cite_2026.widgets.DetoxMotivationWidgetProvider',
    iOSName: 'DetoxMotivationWidget',
    analyticsKey: 'motivation',
  ),
  quote(
    androidQualifiedName:
        'com.example.cite_2026.widgets.DetoxQuoteWidgetProvider',
    iOSName: 'DetoxQuoteWidget',
    analyticsKey: 'quote',
  );

  final String androidQualifiedName;
  final String iOSName;
  final String analyticsKey;

  const DetoxWidgetKind({
    required this.androidQualifiedName,
    required this.iOSName,
    required this.analyticsKey,
  });
}

/// Deep-link targets emitted when the user taps a Detox home screen widget.
enum HomeWidgetDestination {
  home(0),
  focus(1),
  progress(2);

  final int tabIndex;

  const HomeWidgetDestination(this.tabIndex);

  /// Parses `detox://<target>?homeWidget` URIs into an in-app tab destination.
  static HomeWidgetDestination? parseUri(Uri? uri) {
    if (uri == null) return null;
    final rawTarget = uri.host.isNotEmpty
        ? uri.host.toLowerCase()
        : (uri.pathSegments.isNotEmpty
            ? uri.pathSegments.first.toLowerCase()
            : '');
    return switch (rawTarget) {
      'focus' => HomeWidgetDestination.focus,
      'progress' => HomeWidgetDestination.progress,
      'home' => HomeWidgetDestination.home,
      _ => null,
    };
  }
}

/// Testable abstraction over `package:home_widget`'s platform channel calls.
abstract class HomeWidgetPlatformAdapter {
  Future<bool?> setAppGroupId(String groupId);
  Future<bool?> saveWidgetData<T>(String id, T? data);
  Future<T?> getWidgetData<T>(String id, {T? defaultValue});
  Future<bool?> updateWidget({
    String? iOSName,
    String? qualifiedAndroidName,
  });
  Future<bool?> scheduleWidgetUpdates(
    List<DateTime> updateTimes, {
    String? qualifiedAndroidName,
  });
  Future<bool?> cancelScheduledWidgetUpdates({
    String? qualifiedAndroidName,
  });
  Future<bool?> isRequestPinWidgetSupported();
  Future<void> requestPinWidget({String? qualifiedAndroidName});
  Future<Uri?> initiallyLaunchedFromHomeWidget();
  Stream<Uri?> get widgetClicked;
  Future<bool?> registerInteractivityCallback(
    FutureOr<void> Function(Uri?) callback,
  );
}

class _DefaultHomeWidgetAdapter implements HomeWidgetPlatformAdapter {
  const _DefaultHomeWidgetAdapter();

  @override
  Future<bool?> setAppGroupId(String groupId) =>
      HomeWidget.setAppGroupId(groupId);

  @override
  Future<bool?> saveWidgetData<T>(String id, T? data) =>
      HomeWidget.saveWidgetData<T>(id, data);

  @override
  Future<T?> getWidgetData<T>(String id, {T? defaultValue}) =>
      HomeWidget.getWidgetData<T>(id, defaultValue: defaultValue);

  @override
  Future<bool?> updateWidget({
    String? iOSName,
    String? qualifiedAndroidName,
  }) => HomeWidget.updateWidget(
    iOSName: iOSName,
    qualifiedAndroidName: qualifiedAndroidName,
  );

  @override
  Future<bool?> scheduleWidgetUpdates(
    List<DateTime> updateTimes, {
    String? qualifiedAndroidName,
  }) => HomeWidget.scheduleWidgetUpdates(
    updateTimes,
    qualifiedAndroidName: qualifiedAndroidName,
  );

  @override
  Future<bool?> cancelScheduledWidgetUpdates({
    String? qualifiedAndroidName,
  }) => HomeWidget.cancelScheduledWidgetUpdates(
    qualifiedAndroidName: qualifiedAndroidName,
  );

  @override
  Future<bool?> isRequestPinWidgetSupported() =>
      HomeWidget.isRequestPinWidgetSupported();

  @override
  Future<void> requestPinWidget({String? qualifiedAndroidName}) =>
      HomeWidget.requestPinWidget(qualifiedAndroidName: qualifiedAndroidName);

  @override
  Future<Uri?> initiallyLaunchedFromHomeWidget() =>
      HomeWidget.initiallyLaunchedFromHomeWidget();

  @override
  Stream<Uri?> get widgetClicked => HomeWidget.widgetClicked;

  @override
  Future<bool?> registerInteractivityCallback(
    FutureOr<void> Function(Uri?) callback,
  ) => HomeWidget.registerInteractivityCallback(callback);
}

/// Top-level background entry point invoked when tapping "Next Quote" on Android.
@pragma('vm:entry-point')
Future<void> detoxHomeWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null) return;
  final target = uri.host.isNotEmpty
      ? uri.host.toLowerCase()
      : (uri.pathSegments.isNotEmpty ? uri.pathSegments.first.toLowerCase() : '');
  if (target != 'shuffle_quote') return;

  final currentOffset =
      await HomeWidget.getWidgetData<int>(
        HomeWidgetKeys.quoteOffset,
        defaultValue: 0,
      ) ??
      0;
  final nextOffset = currentOffset + 1;
  final quote = MotivationQuotes.quoteFor(
    now: DateTime.now(),
    offset: nextOffset,
  );

  await HomeWidget.saveWidgetData<int>(HomeWidgetKeys.quoteOffset, nextOffset);
  await HomeWidget.saveWidgetData<String>(HomeWidgetKeys.quoteText, quote.text);
  await HomeWidget.saveWidgetData<String>(
    HomeWidgetKeys.quoteAuthor,
    quote.author,
  );
  await HomeWidget.updateWidget(
    qualifiedAndroidName: DetoxWidgetKind.quote.androidQualifiedName,
    iOSName: DetoxWidgetKind.quote.iOSName,
  );
  await HomeWidget.updateWidget(
    qualifiedAndroidName: DetoxWidgetKind.motivation.androidQualifiedName,
    iOSName: DetoxWidgetKind.motivation.iOSName,
  );
}

/// Coordinates native home screen widget data syncing, quote shuffling,
/// midnight rollover schedules, pinning, and deep-link navigation.
class HomeWidgetService {
  static const String iOSAppGroupId = 'group.com.example.cite2026';

  static final HomeWidgetService _instance = HomeWidgetService._(
    const _DefaultHomeWidgetAdapter(),
    DateTime.now,
    AnalyticsService.ins,
    SignOutCleanupRegistry.ins,
  );

  static HomeWidgetService get ins => _instance;

  final HomeWidgetPlatformAdapter _adapter;
  final DateTime Function() _clock;
  final AnalyticsService _analytics;
  final SignOutCleanupRegistry _cleanupRegistry;

  bool _initialized = false;
  bool _cleanupRegistered = false;
  bool _initialLaunchConsumed = false;
  int _quoteOffset = 0;
  List<Object?>? _lastSignature;

  HomeWidgetService._(
    this._adapter,
    this._clock,
    this._analytics,
    this._cleanupRegistry,
  );

  @visibleForTesting
  HomeWidgetService.forTesting(
    this._adapter, {
    DateTime Function()? clock,
    AnalyticsService? analytics,
    SignOutCleanupRegistry? cleanupRegistry,
  }) : _clock = clock ?? DateTime.now,
       _analytics = analytics ?? AnalyticsService.ins,
       _cleanupRegistry = cleanupRegistry ?? SignOutCleanupRegistry.ins;

  int get quoteOffset => _quoteOffset;

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Initializes iOS App Group storage, Android interactivity callback, and sign-out hook.
  Future<void> init() async {
    if (!_cleanupRegistered) {
      _cleanupRegistry.register(clearOnSignOut);
      _cleanupRegistered = true;
    }
    if (_initialized || !_isMobilePlatform) {
      _initialized = true;
      return;
    }
    _initialized = true;

    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _adapter.setAppGroupId(iOSAppGroupId);
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        await _adapter.registerInteractivityCallback(
          detoxHomeWidgetBackgroundCallback,
        );
      }
      final storedOffset = await _adapter.getWidgetData<int>(
        HomeWidgetKeys.quoteOffset,
        defaultValue: 0,
      );
      _quoteOffset = storedOffset ?? 0;
    } on MissingPluginException {
      // Safe no-op in widget tests without platform channels.
    } catch (e, st) {
      'HomeWidgetService init failed: $e\n$st'.appLog(
        level: AppLogLevel.warning,
        tag: 'HOME_WIDGET',
      );
    }
  }

  /// Builds a snapshot from live feature cubit states and syncs to native widgets.
  Future<bool> syncFromState({
    required bool isSignedIn,
    required FocusState focusState,
    required RewardsState rewardsState,
    required AppSettings settings,
    bool force = false,
  }) async {
    final now = _clock();
    if (!isSignedIn) {
      return syncSnapshot(
        MotivationWidgetSnapshot.signedOut(
          now: now,
          themeMode: settings.themeMode,
        ),
        force: force,
      );
    }

    final syncedOffset = await _readStoredQuoteOffset();
    if (syncedOffset != null) {
      _quoteOffset = syncedOffset;
    }

    final streak = focusState.streakStats(now);
    final todayMinutes = focusState.todayMinutes;
    final dailyGoal = settings.dailyGoalMinutes <= 0 ? 60 : settings.dailyGoalMinutes;
    final active = focusState.activeSession;
    final hasActive = active != null && !active.hasCompleted;
    final activePaused = active?.isPaused ?? false;
    final activeTargetEndMs = hasActive && !activePaused && active.targetEndAt != null
        ? active.targetEndAt!.millisecondsSinceEpoch
        : 0;
    final activeRemainingLabel = hasActive
        ? ActiveFocusSession.formatCountdown(active.remainingDuration(now))
        : '';

    final quests = rewardsState.dailyQuests;
    final completedQuests = quests.where((q) => q.isCompleted).length;
    final nextQuest = _pickNextQuest(quests);
    final quote = MotivationQuotes.quoteFor(now: now, offset: _quoteOffset);
    final nudge = MotivationQuotes.buildNudge(
      isSignedIn: true,
      todayMinutes: todayMinutes,
      dailyGoalMinutes: dailyGoal,
      currentStreak: streak.current,
      hasActiveSession: hasActive,
      activeSessionPaused: activePaused,
      now: now,
    );

    final snapshot = MotivationWidgetSnapshot(
      isSignedIn: true,
      dateKey: StreakCalculator.formatDateKey(now),
      todayMinutes: todayMinutes,
      dailyGoalMinutes: dailyGoal,
      todaySessions: focusState.todayCompletedCount,
      currentStreak: streak.current,
      longestStreak: streak.best,
      level: rewardsState.levelInfo.level,
      rankTitle: rewardsState.levelInfo.rankTitle,
      totalPoints: rewardsState.totalPoints,
      weeklyPoints: rewardsState.weeklyPointsFor(now),
      nextQuestTitle: nextQuest?.title ??
          (quests.isEmpty
              ? 'Complete a focus block today'
              : 'All daily quests complete!'),
      nextQuestProgress: nextQuest != null
          ? '${nextQuest.clampedCurrent} / ${nextQuest.targetValue}'
          : (quests.isEmpty ? '0 / 1' : '$completedQuests / ${quests.length}'),
      completedQuestsCount: completedQuests,
      totalQuestsCount: quests.length,
      hasActiveSession: hasActive,
      activeSessionPaused: activePaused,
      activeTargetEndEpochMs: activeTargetEndMs,
      activeRemainingLabel: activeRemainingLabel,
      quoteText: quote.text,
      quoteAuthor: quote.author,
      nudgeText: nudge,
      quoteOffset: _quoteOffset,
      themeMode: settings.themeMode,
      updatedAtEpochMs: now.millisecondsSinceEpoch,
    );

    return syncSnapshot(snapshot, force: force);
  }

  /// Writes [snapshot] keys to widget storage and requests native widget redraws.
  Future<bool> syncSnapshot(
    MotivationWidgetSnapshot snapshot, {
    bool force = false,
  }) async {
    final signature = snapshot.contentSignatureProps;
    if (!force &&
        _lastSignature != null &&
        listEquals(_lastSignature, signature)) {
      return false;
    }

    await init();
    try {
      final map = snapshot.toStorageMap();
      for (final entry in map.entries) {
        await _adapter.saveWidgetData<Object>(entry.key, entry.value);
      }
      await _refreshAllWidgets();
      await _scheduleMidnightUpdates(now: _clock());
      _lastSignature = signature;
      return true;
    } on MissingPluginException {
      _lastSignature = signature;
      return false;
    } catch (e, st) {
      'Failed to sync home widget snapshot: $e\n$st'.appLog(
        level: AppLogLevel.warning,
        tag: 'HOME_WIDGET',
      );
      return false;
    }
  }

  /// Cycles to the next motivational quote and refreshes both home widgets.
  Future<MotivationQuote> shuffleQuote({DateTime? now}) async {
    await init();
    final effectiveNow = now ?? _clock();
    final storedOffset = await _readStoredQuoteOffset();
    _quoteOffset = (storedOffset ?? _quoteOffset) + 1;

    final quote = MotivationQuotes.quoteFor(
      now: effectiveNow,
      offset: _quoteOffset,
    );

    try {
      await _adapter.saveWidgetData<int>(
        HomeWidgetKeys.quoteOffset,
        _quoteOffset,
      );
      await _adapter.saveWidgetData<String>(
        HomeWidgetKeys.quoteText,
        quote.text,
      );
      await _adapter.saveWidgetData<String>(
        HomeWidgetKeys.quoteAuthor,
        quote.author,
      );
      await _refreshAllWidgets();
      _lastSignature = null;
      unawaited(
        _analytics.logEvent('home_widget_quote_shuffled', {
          'quote_offset': _quoteOffset,
        }),
      );
    } on MissingPluginException {
      // Safe no-op in tests without platform channels.
    } catch (e, st) {
      'Failed to shuffle quote on home widgets: $e\n$st'.appLog(
        level: AppLogLevel.warning,
        tag: 'HOME_WIDGET',
      );
    }
    return quote;
  }

  /// Resets stored widget metrics to a signed-out placeholder on logout.
  Future<void> clearOnSignOut() async {
    _lastSignature = null;
    _quoteOffset = 0;
    final now = _clock();
    await syncSnapshot(
      MotivationWidgetSnapshot.signedOut(now: now),
      force: true,
    );
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        for (final kind in DetoxWidgetKind.values) {
          await _adapter.cancelScheduledWidgetUpdates(
            qualifiedAndroidName: kind.androidQualifiedName,
          );
        }
      } catch (_) {}
    }
  }

  /// Returns whether Android launcher widget pinning is supported on this device.
  Future<bool> isPinWidgetSupported() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    try {
      return await _adapter.isRequestPinWidgetSupported() ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Prompts the Android launcher to pin [kind] to the user's home screen.
  Future<void> requestPinWidget(DetoxWidgetKind kind) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await init();
    try {
      await _adapter.requestPinWidget(
        qualifiedAndroidName: kind.androidQualifiedName,
      );
      unawaited(
        _analytics.logEvent('home_widget_pin_requested', {
          'widget_kind': kind.analyticsKey,
        }),
      );
    } on MissingPluginException {
      // No-op in tests.
    } catch (e, st) {
      'Failed to request pin widget (${kind.analyticsKey}): $e\n$st'.appLog(
        level: AppLogLevel.warning,
        tag: 'HOME_WIDGET',
      );
    }
  }

  /// Consumes the initial launch destination if the app was cold-started from a widget.
  Future<HomeWidgetDestination?> consumeInitialDestination() async {
    if (_initialLaunchConsumed || !_isMobilePlatform) return null;
    _initialLaunchConsumed = true;
    await init();
    try {
      final uri = await _adapter.initiallyLaunchedFromHomeWidget();
      return HomeWidgetDestination.parseUri(uri);
    } on MissingPluginException {
      return null;
    } catch (e, st) {
      'Failed to read initial home widget URI: $e\n$st'.appLog(
        level: AppLogLevel.warning,
        tag: 'HOME_WIDGET',
      );
      return null;
    }
  }

  /// Stream of destinations when the running app is opened from a home widget tap.
  Stream<HomeWidgetDestination> get destinationStream {
    if (!_isMobilePlatform) {
      return const Stream<HomeWidgetDestination>.empty();
    }
    return _adapter.widgetClicked
        .map(HomeWidgetDestination.parseUri)
        .where((dest) => dest != null)
        .cast<HomeWidgetDestination>();
  }

  Future<int?> _readStoredQuoteOffset() async {
    try {
      return await _adapter.getWidgetData<int>(HomeWidgetKeys.quoteOffset);
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _refreshAllWidgets() async {
    for (final kind in DetoxWidgetKind.values) {
      await _adapter.updateWidget(
        iOSName: kind.iOSName,
        qualifiedAndroidName: kind.androidQualifiedName,
      );
    }
  }

  Future<void> _scheduleMidnightUpdates({required DateTime now}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    final midnightTimes = nextMidnightUpdateTimes(now);
    for (final kind in DetoxWidgetKind.values) {
      try {
        await _adapter.scheduleWidgetUpdates(
          midnightTimes,
          qualifiedAndroidName: kind.androidQualifiedName,
        );
      } catch (e, st) {
        'Failed to schedule midnight update for ${kind.analyticsKey}: $e\n$st'
            .appLog(level: AppLogLevel.warning, tag: 'HOME_WIDGET');
      }
    }
  }

  /// Returns local midnight + 1 minute instants for the next 3 days.
  @visibleForTesting
  static List<DateTime> nextMidnightUpdateTimes(DateTime now) {
    final local = now.toLocal();
    return List<DateTime>.generate(
      3,
      (index) => DateTime(local.year, local.month, local.day + index + 1, 0, 1),
    );
  }

  DailyQuest? _pickNextQuest(List<DailyQuest> quests) {
    for (final quest in quests) {
      if (!quest.isCompleted) return quest;
    }
    return null;
  }
}

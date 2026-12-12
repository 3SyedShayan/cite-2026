import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:detox/services/http/alice.dart';
import 'package:detox/services/logging/app_log.dart';

/// Local notification handler for Detox.
///
/// Handles local focus session notifications (ongoing progress and completion
/// alerts) and preserves the debug-only Alice inspector notification tap.
class LocalNotificationHandler {
  static LocalNotificationHandler _instance = LocalNotificationHandler._();
  LocalNotificationHandler._();
  factory LocalNotificationHandler() => _instance;

  @visibleForTesting
  LocalNotificationHandler.test();

  static LocalNotificationHandler get ins => _instance;

  @visibleForTesting
  static set ins(LocalNotificationHandler handler) => _instance = handler;

  static final _plugin = FlutterLocalNotificationsPlugin();

  static const int focusOngoingId = 2010;
  static const int focusCompleteId = 2011;
  static const int dailyGoalReminderId = 2012;

  static const String focusLiveChannelId = 'detox_focus_live';
  static const String focusLiveChannelName = 'Active Focus Session';
  static const String focusLiveChannelDescription =
      'Ongoing notification while a focus timer is running';

  static const String focusDoneChannelId = 'detox_focus_done';
  static const String focusDoneChannelName = 'Focus Session Alerts';
  static const String focusDoneChannelDescription =
      'Alerts when a focus timer finishes';

  static const String dailyGoalChannelId = 'detox_daily_goal_reminder';
  static const String dailyGoalChannelName = 'Daily Study Goal Reminders';
  static const String dailyGoalChannelDescription =
      'Daily reminder to write down your study goals';

  static const String focusOngoingPayload = 'focus_ongoing';
  static const String focusDonePayloadPrefix = 'focus_done:';
  static const String dailyGoalPayload = 'daily_goal_reminder';

  static const String _dailyGoalTitle = 'Time to set your study goals';
  static const String _dailyGoalBody =
      'Take a minute to write down today\'s study goals and stay focused.';

  final StreamController<NotificationResponse> _responseController =
      StreamController<NotificationResponse>.broadcast();

  Stream<NotificationResponse> get responses => _responseController.stream;

  NotificationResponse? _pendingLaunchResponse;

  NotificationResponse? consumePendingLaunchResponse() {
    final response = _pendingLaunchResponse;
    _pendingLaunchResponse = null;
    return response;
  }

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  /// Initialize local notifications and timezone data.
  Future<void> init() async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
      final timeZone = await FlutterTimezone.getLocalTimezone();
      try {
        tz.setLocalLocation(tz.getLocation(timeZone.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    } catch (e) {
      'Failed to initialize timezone for notifications: $e'.appLog(
        level: AppLogLevel.warning,
        tag: 'LOCAL_NOTIFICATION',
      );
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: iosSettings,
    );

    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Show Alice inspector when notification is tapped (debug only)
        if (kDebugMode && details.id == 0) {
          AppAlice.ins.showInspector();
        }
        if (!_responseController.isClosed) {
          _responseController.add(details);
        }
      },
    );

    if (Platform.isAndroid) {
      await _registerAndroidChannels();
    }

    try {
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails?.didNotificationLaunchApp == true &&
          launchDetails?.notificationResponse != null) {
        _pendingLaunchResponse = launchDetails!.notificationResponse;
      }
    } catch (e) {
      'Failed to read notification launch details: $e'.appLog(
        level: AppLogLevel.warning,
        tag: 'LOCAL_NOTIFICATION',
      );
    }

    _isInitialized = true;
  }

  Future<void> _registerAndroidChannels() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return;

    const channels = [
      AndroidNotificationChannel(
        focusLiveChannelId,
        focusLiveChannelName,
        description: focusLiveChannelDescription,
        importance: Importance.defaultImportance,
        playSound: false,
        enableVibration: false,
      ),
      AndroidNotificationChannel(
        focusDoneChannelId,
        focusDoneChannelName,
        description: focusDoneChannelDescription,
        importance: Importance.high,
      ),
      AndroidNotificationChannel(
        dailyGoalChannelId,
        dailyGoalChannelName,
        description: dailyGoalChannelDescription,
        importance: Importance.high,
      ),
    ];

    for (final channel in channels) {
      try {
        await androidPlugin.createNotificationChannel(channel);
      } catch (e) {
        'Failed to register notification channel ${channel.id}: $e'.appLog(
          level: AppLogLevel.warning,
          tag: 'LOCAL_NOTIFICATION',
        );
      }
    }
  }

  /// Requests notification permissions on Android 13+ and iOS.
  Future<bool> requestPermissions() async {
    if (!_isInitialized) return false;
    bool? granted = false;

    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      granted = await androidPlugin?.requestNotificationsPermission();
      'Android notification permission granted: $granted'.appLog(
        level: AppLogLevel.info,
        tag: 'LOCAL_NOTIFICATION',
      );
    } else if (Platform.isIOS) {
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      granted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      'iOS notification permission granted: $granted'.appLog(
        level: AppLogLevel.info,
        tag: 'LOCAL_NOTIFICATION',
      );
    } else {
      granted = true;
    }

    return granted ?? false;
  }

  /// Displays or updates an ongoing focus timer notification.
  Future<void> showOngoingFocus({
    required int plannedMinutes,
    required DateTime startedAt,
    DateTime? targetEndAt,
    bool isPaused = false,
    String? pausedRemainingLabel,
    bool hasCompleted = false,
  }) async {
    if (!_isInitialized) return;

    final useCountdown = !isPaused && !hasCompleted && targetEndAt != null;
    final String body;
    if (hasCompleted) {
      body = 'Focus timer finished · Tap to log your session';
    } else if (isPaused) {
      body = 'Paused · ${pausedRemainingLabel ?? '00:00'} remaining';
    } else if (useCountdown) {
      final endLabel = DateFormat('h:mm a').format(targetEndAt);
      body = 'Ends at $endLabel · Stay in flow';
    } else {
      body = 'Focus session in progress';
    }

    final androidDetails = AndroidNotificationDetails(
      focusLiveChannelId,
      focusLiveChannelName,
      channelDescription: focusLiveChannelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      ongoing: true,
      autoCancel: false,
      onlyAlertOnce: true,
      silent: true,
      playSound: false,
      enableVibration: false,
      usesChronometer: useCountdown,
      chronometerCountDown: useCountdown,
      showWhen: useCountdown,
      when: useCountdown ? targetEndAt.millisecondsSinceEpoch : null,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: false,
      presentBanner: false,
      presentList: true,
      presentSound: false,
      presentBadge: false,
      interruptionLevel: InterruptionLevel.passive,
    );

    try {
      await _plugin.show(
        id: focusOngoingId,
        title: '$plannedMinutes min Focus Session',
        body: body,
        notificationDetails: NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        ),
        payload: focusOngoingPayload,
      );
    } catch (e) {
      'Failed to show ongoing focus notification: $e'.appLog(
        level: AppLogLevel.error,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }

  /// Cancels the ongoing focus notification.
  Future<void> cancelOngoingFocus() async {
    if (!_isInitialized) return;
    try {
      await _plugin.cancel(id: focusOngoingId);
    } catch (e) {
      'Failed to cancel ongoing focus notification: $e'.appLog(
        level: AppLogLevel.warning,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }

  /// Schedules a completion notification at [scheduledAt].
  Future<bool> scheduleFocusCompletion({
    required String sessionId,
    required int plannedMinutes,
    required DateTime scheduledAt,
  }) async {
    if (!_isInitialized) return false;
    final now = DateTime.now();
    if (!scheduledAt.isAfter(now)) {
      await cancelFocusCompletion();
      return false;
    }

    final tzDate = tz.TZDateTime.from(scheduledAt, tz.local);
    return _zonedScheduleWithFallback(
      id: focusCompleteId,
      title: 'Focus session complete!',
      body: 'Great work on your $plannedMinutes min study block.',
      scheduledDate: tzDate,
      details: _buildFocusDoneDetails(),
      payload: '$focusDonePayloadPrefix$sessionId',
      logLabel: 'focus completion',
    );
  }

  /// Computes the next local [tz.TZDateTime] matching [hour] and [minute].
  static tz.TZDateTime nextInstanceOfTime({
    required int hour,
    required int minute,
    tz.TZDateTime? now,
    tz.Location? location,
  }) {
    final loc = location ?? tz.local;
    final base = now ?? tz.TZDateTime.now(loc);
    final clampedHour = hour.clamp(0, 23);
    final clampedMinute = minute.clamp(0, 59);
    final today = tz.TZDateTime(
      loc,
      base.year,
      base.month,
      base.day,
      clampedHour,
      clampedMinute,
    );
    if (today.isAfter(base)) {
      return today;
    }
    // Use calendar day + 1 rather than Duration(days: 1) so DST shifts
    // keep the exact chosen local wall-clock hour and minute.
    return tz.TZDateTime(
      loc,
      base.year,
      base.month,
      base.day + 1,
      clampedHour,
      clampedMinute,
    );
  }

  /// Schedules a recurring daily reminder to write down study goals at [hour]:[minute].
  Future<bool> scheduleDailyGoalReminder({
    required int hour,
    required int minute,
  }) async {
    if (!_isInitialized) return false;
    final scheduledDate = nextInstanceOfTime(hour: hour, minute: minute);
    return _zonedScheduleWithFallback(
      id: dailyGoalReminderId,
      title: _dailyGoalTitle,
      body: _dailyGoalBody,
      scheduledDate: scheduledDate,
      details: _buildDailyGoalReminderDetails(),
      payload: dailyGoalPayload,
      matchDateTimeComponents: DateTimeComponents.time,
      logLabel: 'daily goal reminder',
    );
  }

  /// Fires the daily study goal reminder notification immediately (for debug testing).
  Future<void> triggerDailyGoalReminderNow() async {
    if (!_isInitialized) return;
    try {
      await _plugin.show(
        id: dailyGoalReminderId,
        title: _dailyGoalTitle,
        body: _dailyGoalBody,
        notificationDetails: _buildDailyGoalReminderDetails(),
        payload: dailyGoalPayload,
      );
    } catch (e) {
      'Failed to trigger daily goal reminder notification: $e'.appLog(
        level: AppLogLevel.error,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }

  /// Cancels any scheduled daily study goal reminder notification.
  Future<void> cancelDailyGoalReminder() async {
    if (!_isInitialized) return;
    try {
      await _plugin.cancel(id: dailyGoalReminderId);
    } catch (e) {
      'Failed to cancel daily goal reminder notification: $e'.appLog(
        level: AppLogLevel.warning,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }

  Future<bool> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    required String payload,
    required String logLabel,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
      return true;
    } catch (e) {
      'Exact $logLabel schedule not permitted, falling back to inexact: $e'
          .appLog(level: AppLogLevel.info, tag: 'LOCAL_NOTIFICATION');
      try {
        await _plugin.zonedSchedule(
          id: id,
          title: title,
          body: body,
          scheduledDate: scheduledDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: matchDateTimeComponents,
          payload: payload,
        );
        return true;
      } catch (fallbackError) {
        'Failed to schedule $logLabel notification: $fallbackError'.appLog(
          level: AppLogLevel.error,
          tag: 'LOCAL_NOTIFICATION',
        );
        return false;
      }
    }
  }

  /// Fires the focus completion notification immediately in foreground.
  Future<void> triggerFocusCompletionNow({
    required String sessionId,
    required int plannedMinutes,
  }) async {
    if (!_isInitialized) return;
    try {
      await _plugin.show(
        id: focusCompleteId,
        title: 'Focus session complete!',
        body: 'Great work on your $plannedMinutes min study block.',
        notificationDetails: _buildFocusDoneDetails(),
        payload: '$focusDonePayloadPrefix$sessionId',
      );
    } catch (e) {
      'Failed to trigger focus completion notification: $e'.appLog(
        level: AppLogLevel.error,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }

  /// Cancels any scheduled focus completion notification.
  Future<void> cancelFocusCompletion() async {
    if (!_isInitialized) return;
    try {
      await _plugin.cancel(id: focusCompleteId);
    } catch (e) {
      'Failed to cancel focus completion notification: $e'.appLog(
        level: AppLogLevel.warning,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }

  NotificationDetails _buildFocusDoneDetails() {
    const androidDetails = AndroidNotificationDetails(
      focusDoneChannelId,
      focusDoneChannelName,
      channelDescription: focusDoneChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    return const NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  NotificationDetails _buildDailyGoalReminderDetails() {
    const androidDetails = AndroidNotificationDetails(
      dailyGoalChannelId,
      dailyGoalChannelName,
      channelDescription: dailyGoalChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentBadge: true,
      presentSound: true,
    );

    return const NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  /// Trigger a custom notification with specified title and body.
  Future<void> triggerNotification({
    required String title,
    required String body,
    int? notificationId,
    bool playSound = true,
    String channelId = 'app_alerts',
    String channelName = 'App Alerts',
  }) async {
    try {
      final id = notificationId ?? (title + body).hashCode;

      'Triggering custom notification: $title'.appLog(
        level: AppLogLevel.info,
        tag: 'LOCAL_NOTIFICATION',
      );

      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: 'Important app notifications and alerts',
            priority: Priority.high,
            importance: Importance.max,
            playSound: playSound,
            styleInformation: BigTextStyleInformation(body),
          ),
          iOS: DarwinNotificationDetails(presentSound: playSound),
        ),
      );
    } catch (e) {
      'Failed to show custom notification: $e'.appLog(
        level: AppLogLevel.error,
        tag: 'LOCAL_NOTIFICATION',
      );
    }
  }
}

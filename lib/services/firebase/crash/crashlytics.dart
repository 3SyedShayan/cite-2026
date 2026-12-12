import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/logging/app_log.dart';
import 'package:detox/services/logging/route_logger.dart';
part '_exts.dart';

class EnhancedCrashlytics {
  EnhancedCrashlytics._();

  static EnhancedCrashlytics? _instance;
  static FirebaseCrashlytics? _firebaseCrashlytics;
  static String? _lastAction;
  bool _apiContextSet = false;

  static EnhancedCrashlytics get ins {
    _instance ??= EnhancedCrashlytics._();
    return _instance!;
  }

  /// Whether [init] has completed and Crashlytics is ready to accept events.
  bool get isInitialized => _firebaseCrashlytics != null;

  Future<void> init() async {
    try {
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true);
      _firebaseCrashlytics = FirebaseCrashlytics.instance;

      await _setAppVersionInfo();

      final FlutterExceptionHandler? originalOnError = FlutterError.onError;
      FlutterError.onError = (FlutterErrorDetails errorDetails) {
        if (originalOnError != null) {
          originalOnError(errorDetails);
        } else {
          FlutterError.presentError(errorDetails);
        }

        unawaited(() async {
          await _addNavigationContext();
          await _firebaseCrashlytics?.recordFlutterFatalError(errorDetails);
        }());
      };

      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        'Uncaught async error: $error\n$stack'.appLog(
          level: AppLogLevel.error,
          tag: 'UNCAUGHT_ASYNC',
        );
        unawaited(
          recordFatalEvent(
            error,
            stack,
            reason: 'Uncaught PlatformDispatcher error',
          ),
        );
        return true;
      };

      'Enhanced Crashlytics initialized successfully'.appLog();
    } catch (e) {
      throw Exception('Error in Enhanced Crashlytics init: $e');
    }
  }

  Future<void> recordNonFatalEvent(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool includeNavigation = false,
    String? lastAction,
  }) async {
    await _recordEvent(
      exception,
      stackTrace,
      reason: reason,
      includeNavigation: includeNavigation,
      lastAction: lastAction,
    );
  }

  Future<void> recordFatalEvent(
    dynamic exception,
    StackTrace stackTrace, {
    String? reason,
    String? lastAction,
  }) async {
    await _recordEvent(
      exception,
      stackTrace,
      reason: reason,
      fatal: true,
      includeNavigation: true,
      lastAction: lastAction,
    );
  }

  /// This is the BRAIN of the Crashlytics, it has almost all the configurations
  /// that we can use to record the events to Crashlytics.
  Future<void> _recordEvent(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
    bool includeNavigation = false,
    String? lastAction,
  }) async {
    final crashlytics = _firebaseCrashlytics;
    if (crashlytics == null) return;

    try {
      /// Add navigation context if requested or if fatal, just to avoid extra memory usage
      /// we are not adding the navigation context for non-fatal errors. BUT, if needed
      /// we can use [includeNavigation] flag.
      if (includeNavigation || fatal) {
        await _addNavigationContext();
      }

      // Add last action if provided
      if (lastAction != null) {
        await crashlytics.setCustomKey('last_action', lastAction);
      } else if (_lastAction != null) {
        await crashlytics.setCustomKey('last_action', _lastAction!);
      }

      if (exception is HttpFault) {
        final body = exception.body;
        await Future.wait([
          if (body.status != null)
            crashlytics.setCustomKey('api_status_code', body.status!),
          if (body.message != null)
            crashlytics.setCustomKey(
              'api_response_message',
              body.message!,
            ),
          if (body.data != null) ...[
            crashlytics.setCustomKey(
              'api_response',
              body.data.toString(),
            ),
            if (body.data!['uri'] != null)
              crashlytics.setCustomKey(
                'api_url',
                body.data!['uri'].toString(),
              ),
            if (body.data!['method'] != null)
              crashlytics.setCustomKey(
                'api_method',
                body.data!['method'].toString(),
              ),
          ],
        ]);

        _apiContextSet = true;
      } else if (exception is http.ClientException) {
        await Future.wait([
          crashlytics.setCustomKey(
            'api_response_message',
            exception.message,
          ),
          if (exception.uri != null)
            crashlytics.setCustomKey(
              'api_url',
              exception.uri.toString(),
            ),
        ]);
        _apiContextSet = true;
      } else if (exception is http.Response) {
        await Future.wait([
          crashlytics.setCustomKey(
            'api_status_code',
            exception.statusCode,
          ),
          if (exception.request != null) ...[
            crashlytics.setCustomKey(
              'api_method',
              exception.request!.method,
            ),
            crashlytics.setCustomKey(
              'api_url',
              exception.request!.url.toString(),
            ),
          ],
          if (exception.body.isNotEmpty)
            crashlytics.setCustomKey(
              'api_response',
              exception.body,
            ),
        ]);
        _apiContextSet = true;
      } else if (_apiContextSet) {
        await Future.wait([
          crashlytics.setCustomKey('api_status_code', 0),
          crashlytics.setCustomKey('api_method', ''),
          crashlytics.setCustomKey('api_url', ''),
          crashlytics.setCustomKey('api_response', ''),
          crashlytics.setCustomKey('api_response_message', ''),
        ]);
        _apiContextSet = false;
      }

      await crashlytics.recordError(
        exception,
        stackTrace,
        reason: reason,
        fatal: fatal,
      );

      'Recorded ${fatal ? 'fatal' : 'non-fatal'} error: $reason'.appLog(
        level: AppLogLevel.info,
        tag: 'CRASHLYTICS',
      );
    } catch (e) {
      'Failed to record error to Crashlytics: $e'.appLog(
        level: AppLogLevel.error,
        tag: 'CRASHLYTICS',
      );
    }
  }

  void flog(String message) {
    _firebaseCrashlytics?.log(message);
  }

  /// The only missing piece of the puzzle in Crashlytics are it doesn't
  /// recording the Navigation History. So, we already have a service [RouteLogger]
  /// that is recording the Navigation History. Hence, we'll be using that to have our
  /// history stored in Crashlytics.
  Future<void> _addNavigationContext() async {
    final crashlytics = _firebaseCrashlytics;
    if (crashlytics == null) return;
    try {
      /// Get last 10 routes from RouteLogger, this is to avoid any memory issues
      /// with the navigation history.
      final routeHistory = RouteLogger.routeHistory;
      final last10Routes = routeHistory.length > 10
          ? routeHistory.sublist(routeHistory.length - 10)
          : routeHistory;

      // Set navigation breadcrumbs
      await crashlytics.setCustomKey(
        'navigation_history',
        last10Routes.join(' → '),
      );
    } catch (e) {
      'Failed to add navigation context: $e'.appLog(
        level: AppLogLevel.error,
        tag: 'CRASHLYTICS',
      );
    }
  }

  Future<void> _setAppVersionInfo() async {
    await _firebaseCrashlytics?.setCustomKey(
      'build_mode',
      kReleaseMode ? 'release' : 'debug',
    );
  }

  void setCustomKey(String key, dynamic value) {
    _firebaseCrashlytics?.setCustomKey(key, value);
  }

  /// Track user action for crash context, this might NOT be used very much
  /// but keeping it here for future reference.
  void trackUserAction(String action) {
    _lastAction = action;
    'User action: $action'.appLog(level: AppLogLevel.info, tag: 'USER_ACTION');
  }

  Future<void> setUserContext({String? userId}) async {
    if (userId != null) {
      await _firebaseCrashlytics?.setUserIdentifier(userId);
    }
  }

  Future<void> clearUserContext() async {
    await _firebaseCrashlytics?.setUserIdentifier('');
  }

  /// --- ONLY FOR TESTING --- ///
  /// Forces a crash for testing
  void testCrash() {
    assert(
      !kReleaseMode,
      'testCrash() should only be used in debug/profile mode',
    );
    _firebaseCrashlytics?.crash();
  }

  /// Test navigation tracking
  Future<void> testNavigationTracking() async {
    assert(
      !kReleaseMode,
      'testNavigationTracking() should only be used in debug/profile mode',
    );

    // Add navigation context and log it
    await _addNavigationContext();
    'Navigation tracking test completed'.appLog(
      level: AppLogLevel.info,
      tag: 'CRASHLYTICS',
    );

    // Optionally trigger a non-fatal error to see navigation context
    await recordNonFatalEvent(
      'Navigation tracking test',
      StackTrace.current,
      reason: 'Testing navigation context in crashes',
      includeNavigation: true,
    );
  }
}

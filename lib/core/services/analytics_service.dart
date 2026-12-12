import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/widgets.dart';

/// Central Firebase Analytics service.
///
/// Registered once via Provider as an app-wide singleton in [AppCoreBinding].
/// Provides:
/// - **User identity** — [identifyUser] / [clearUser] tie all events to the
///   Firebase Auth UID so per-user reports work in the console & BigQuery.
/// - **Screen tracking** — [observer] auto-logs `screen_view` for every named
///   route transition.
/// - **Custom events** — [logEvent] is the escape hatch for feature-level
///   instrumentation.
class AnalyticsService {
  static AnalyticsService _instance = AnalyticsService();
  static AnalyticsService get ins => _instance;

  @visibleForTesting
  static set ins(AnalyticsService service) => _instance = service;

  final FirebaseAnalytics? _analytics;
  final NavigatorObserver? _customObserver;

  AnalyticsService() : _analytics = null, _customObserver = null;

  @visibleForTesting
  AnalyticsService.test({
    this._analytics,
    NavigatorObserver? observer,
  }) : _customObserver = observer;

  FirebaseAnalytics get _analyticsClient =>
      _analytics ?? FirebaseAnalytics.instance;

  /// Plug this into `MaterialApp.navigatorObservers` to auto-log
  /// `screen_view` events for every named route transition.
  late final NavigatorObserver observer =
      _customObserver ?? FirebaseAnalyticsObserver(analytics: _analyticsClient);

  // ── Identity ──────────────────────────────────────────────────

  /// Call when the user signs in or when the auth state resolves to a non-null
  /// user. Sets the UID and optional user properties (dimensions in the
  /// Firebase Console).
  Future<void> identifyUser({
    required String uid,
    Map<String, String>? userProperties,
  }) async {
    try {
      await _analyticsClient.setUserId(id: uid);
      if (userProperties != null) {
        for (final entry in userProperties.entries) {
          await _analyticsClient.setUserProperty(
            name: entry.key,
            value: entry.value,
          );
        }
      }
    } catch (e) {
      debugPrint('[AnalyticsService] identifyUser: $e');
    }
  }

  /// Call on sign-out to clear the identity so subsequent events are anonymous.
  Future<void> clearUser() async {
    try {
      await _analyticsClient.setUserId(id: null);
    } catch (e) {
      debugPrint('[AnalyticsService] clearUser: $e');
    }
  }

  // ── Screen tracking (manual fallback) ─────────────────────────

  /// Use for screens pushed via anonymous routes (such as `MaterialPageRoute`)
  /// where the observer cannot pick up a route name.
  Future<void> logScreenView(String screenName) async {
    try {
      await _analyticsClient.logScreenView(screenName: screenName);
    } catch (e) {
      debugPrint('[AnalyticsService] screen_view: $e');
    }
  }

  Future<void> logEvent(String name, [Map<String, Object>? params]) async {
    try {
      final sanitizedParams = params?.map((key, value) {
        if (value is num || value is String) {
          return MapEntry(key, value);
        }
        if (value is bool) {
          return MapEntry(key, value ? 1 : 0);
        }
        return MapEntry(key, value.toString());
      });
      await _analyticsClient.logEvent(name: name, parameters: sanitizedParams);
    } catch (e) {
      debugPrint('[AnalyticsService] $name: $e');
    }
  }
}

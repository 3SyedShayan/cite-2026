import 'package:firebase_performance/firebase_performance.dart';

/// Centralized utility for Firebase Performance custom traces.
class AppPerformance {
  const AppPerformance._();

  /// Executes an asynchronous [action] wrapped in a Firebase Performance [Trace].
  ///
  /// Guarantees that the trace is stopped even if [action] throws.
  /// Gracefully no-ops if Firebase is unavailable or uninitialized (e.g. in test runs).
  static Future<T> trace<T>({
    required String name,
    required Future<T> Function(Trace? trace) action,
    Map<String, String>? attributes,
  }) async {
    Trace? trace;
    try {
      trace = FirebasePerformance.instance.newTrace(name);
      await trace.start();
      if (attributes != null) {
        for (final entry in attributes.entries) {
          trace.putAttribute(entry.key, entry.value);
        }
      }
    } catch (_) {
      // Offline, test environment, or disabled performance monitoring
      trace = null;
    }

    try {
      return await action(trace);
    } finally {
      try {
        await trace?.stop();
      } catch (_) {}
    }
  }
}

# Firebase & Backends — Beat Scroll

Firebase provides the core backend and observability stack for Beat Scroll (Auth, Cloud Firestore, Crashlytics, Analytics, and Performance), alongside REST endpoints via `BaseApi` (`lib/services/http/api.dart`) when external services are needed.

---

## Firebase Services in Use

| Service | Package | Purpose |
|---|---|---|
| Firebase Core | `firebase_core` | Initialization via `DefaultFirebaseOptions.currentPlatform` |
| Firebase Auth | `firebase_auth` | Sign in, sign up, session management |
| Cloud Firestore | `cloud_firestore` | Primary document database & offline disk persistence |
| Firebase Crashlytics | `firebase_crashlytics` | Fatal and non-fatal crash reporting |
| Firebase Analytics | `firebase_analytics` | Screen tracking and domain event telemetry |
| Firebase Performance | `firebase_performance` | Startup and query trace monitoring |

Initialization occurs once in `lib/core/bootstrap/bootstrap.dart` via `ensureFirebaseInitialized()` using `lib/firebase_options.dart`.

---

## Cloud Firestore & Collections Registry

All Cloud Firestore operations must access collection names via the centralized `Collections` registry in `lib/services/firebase/collections.dart`. Never hardcode raw collection strings:

```dart
// CORRECT
final snapshot = await FirebaseFirestore.instance
    .collection(Collections.users)
    .doc(userId)
    .get();

// FORBIDDEN
final snapshot = await FirebaseFirestore.instance
    .collection('users')
    .doc(userId)
    .get();
```

---

## Firebase Auth

Authentication uses `firebase_auth`. Errors are caught in data providers and mapped to user-friendly typed messages by `FirebaseAuthFault`:

```dart
// In a repository data_provider
try {
  await FirebaseAuth.instance.signInWithEmailAndPassword(
    email: email,
    password: password,
  );
} on FirebaseAuthException catch (e, st) {
  throw FirebaseAuthFault.fromFirebaseAuthException(e, st);
} catch (e, st) {
  if (e is Fault) rethrow;
  throw UnknownFault(e.toString(), st);
}
```

`FirebaseAuthFault` handles: `user-not-found`, `wrong-password`, `invalid-credential`, `email-already-in-use`, `invalid-email`, `weak-password`, `user-disabled`, `too-many-requests`, `requires-recent-login`, `network-request-failed`.

---

## Error Handling for Firebase & Network

Always catch external exceptions in DataProviders and convert them to typed `Fault` subtypes before throwing:

| Exception | Fault to throw |
|---|---|
| `FirebaseAuthException` | `FirebaseAuthFault.fromFirebaseAuthException(e, st)` |
| `FirebaseException` | `FirebaseFault.fromFirebase(e, st)` |
| `http.ClientException` | `HttpFault.fromClientException(e, st)` |
| `http.Response` (non-2xx) | `HttpFault.fromResponse(response, st)` |
| Dart runtime errors | `ErrorFault(err, st)` |
| Unknown / general | `Fault.fromObjectAndStackTrace(object, st)` |

See `lib/services/fault/faults.dart` for all subtypes and [SERVICES.md](SERVICES.md) for usage patterns.

---

## Performance Monitoring & Traces

`firebase_performance` tracks app startup, background sync, and domain query latency:

- Bootstrap trace: `app_bootstrap_duration`.
- Feature data traces: wrapped via `AppPerformance.trace(name: '<feature>_<action>_duration', action: ...)` from `lib/services/firebase/performance.dart`.
- Attaches custom dimensions (`putAttribute`) and payload sizes (`setMetric`).

```dart
final items = await AppPerformance.trace(
  name: 'items_fetch_duration',
  action: (trace) async => await ItemsRepo.ins.fetchItems(),
);
```

---

## Analytics & Domain Event Telemetry

`firebase_analytics` is accessed via `AnalyticsService.ins` (`lib/core/services/analytics_service.dart`):

1. **User Identity**: Tied via `identifyUser(uid: user.uid, userProperties: {...})`.
2. **Screen Tracking**: Auto-registered through `AnalyticsService.ins.observer` on the Navigator.
3. **Domain Event Instrumentation**: Features log structured domain events using `snake_case` names. Never log raw PII (emails, passwords, phone numbers).

```dart
AnalyticsService.ins.logEvent('item_opened', {
  'item_id': item.id,
  'category': item.category,
});
```

---

## Crashlytics & Error Telemetry

`EnhancedCrashlytics` (from `lib/services/firebase/crash/crashlytics.dart`) wraps `firebase_crashlytics`:
- Initialized at startup in `bootstrap.dart` via `EnhancedCrashlytics.ins.init()`.
- Captures navigation breadcrumbs automatically via `RouteLogger`.
- User actions can be recorded using `'action_name'.trackUserAction()`.
- Caught errors and warnings should be logged via `.appLog()`:

```dart
e.appLog(level: AppLogLevel.error, tag: 'ContextTag');
```

The `.appLog()` extension (from `lib/services/logging/app_log.dart`) outputs ANSI-formatted console logs and forwards error/warning entries to Crashlytics breadcrumbs automatically.

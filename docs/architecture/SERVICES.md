# Infrastructure Services & Telemetry — Detox

> Source of truth for app-wide infrastructure services living in `lib/services/` and `lib/core/services/`.
> Every feature module, data provider, cubit, and screen must follow these service conventions to ensure consistent error handling, telemetry, logging, and data access.

---

## 🧭 Services Directory Map

```
lib/
├── services/
│   ├── cache/                    # 3-tier cache & TTL coordinator
│   │   ├── cache_service.dart    # CacheService singleton & clearAll()
│   │   └── ttl_cache.dart        # In-memory TTL cache
│   ├── connectivity/             # Internet reachability microservice
│   │   ├── connectivity_service.dart # Multi-pass HTTP + DNS probes
│   │   └── connectivity_status.dart  # ConnectivityStatus & NetworkType
│   ├── fault/                    # Universal typed error handling
│   │   └── faults.dart           # Fault sealed hierarchy (Firebase, HTTP, System)
│   ├── firebase/                 # Firebase infrastructure wrappers
│   │   ├── collections.dart      # Firestore collection name constants
│   │   ├── firebase_config.dart  # Functions region constants
│   │   ├── performance.dart      # AppPerformance.trace wrapper
│   │   └── crash/                # Enhanced Crashlytics & telemetry
│   │       ├── crashlytics.dart  # EnhancedCrashlytics singleton & navigation tracker
│   │       └── _exts.dart        # .flog(), .trackUserAction() extensions
│   ├── logging/                  # Logging & navigation observers
│   │   ├── app_log.dart          # .appLog() ANSI colorized logger & Crashlytics router
│   │   ├── bloc_observer.dart    # AppBlocObserver uncaught error capture
│   │   └── route_logger.dart     # RouteLogger NavigatorObserver & stack history
│   ├── notifications/            # Local notification dispatch
│   │   ├── configs.dart          # AndroidNotificationChannel definitions
│   │   └── local.dart            # LocalNotificationHandler singleton (flutter_local_notifications)
│   └── http/                     # REST HTTP & network inspector
│       ├── api.dart              # BaseApi & Api client with retry interceptor
│       ├── urls.dart             # Base URLs configuration
│       ├── alice.dart            # AppAlice (alice_lightweight inspector)
│       └── interceptors/         # Retry client & Alice HTTP client wrappers
└── core/
    ├── bindings/
    │   └── app_core_binding.dart # Root Provider registrations
    ├── bootstrap/
    │   └── bootstrap.dart        # Startup sequence & Firebase/Crashlytics init
    ├── lifecycle/
    │   └── sign_out_cleanup_registry.dart # Decoupled sign-out cleanup hooks
    └── services/
        └── analytics_service.dart # Firebase Analytics logging & observer
```

---

## 1. Universal Error Handling (`lib/services/fault/faults.dart`)

Detox mandates the **`Fault` sealed class pattern** for all operations. Views and Cubits never deal with raw external SDK exceptions (`FirebaseAuthException`, `FirebaseException`, `ClientException`). All external exceptions are caught in DataProviders and converted to a typed `Fault`.

### The `Fault` Hierarchy

| Fault Subtype | Origin | Factory Constructor / Usage |
|---|---|---|
| `FirebaseAuthFault` | Firebase Auth SDK | `FirebaseAuthFault.fromFirebaseAuthException(ex, stackTrace)` |
| `FirebaseFault` | Cloud Firestore, Cloud Storage | `FirebaseFault.fromFirebase(ex, stackTrace)` |
| `HttpFault` | `package:http` Client | `HttpFault.fromResponse(response, st)` or `.fromClientException(ex, st)` |
| `ExceptionFault` | General Dart exceptions | `ExceptionFault(ex, stackTrace)` |
| `ErrorFault` | Dart runtime errors (`TypeError`, etc.) | `ErrorFault(err, stackTrace)` |
| `UnknownFault` | Uncategorized errors | `UnknownFault(message, stackTrace)` |

### DataProvider Invariant Rule

Always wrap external SDK calls with `try / on ... catch` blocks in `<feature>_data_provider.dart`:

```dart
// lib/features/communities/repositories/community_data_provider.dart
part of 'community_repo.dart';

class _CommunityProvider {
  static final _firestore = FirebaseFirestore.instance;

  static Future<Map<String, dynamic>> fetchDetails(String id) async {
    try {
      final doc = await _firestore.collection(Collections.communities).doc(id).get();
      if (!doc.exists) {
        throw const UnknownFault('Community not found', StackTrace.empty);
      }
      return doc.data()!;
    } on FirebaseException catch (e, st) {
      throw FirebaseFault.fromFirebase(e, st);
    } catch (e, st) {
      if (e is Fault) rethrow;
      throw UnknownFault(e.toString(), st);
    }
  }
}
```

### Cubit State Consumption

Cubits capture `Fault` instances and update asynchronous action states via `toFailed`:

```dart
// lib/features/communities/viewmodel/cubit.dart
Future<void> loadDetails(String id) async {
  emit(state.copyWith(fetchDetails: state.fetchDetails.toLoading()));
  try {
    final data = await CommunityRepo.ins.fetchDetails(id);
    emit(state.copyWith(fetchDetails: state.fetchDetails.toSuccess(data: data)));
  } on Fault catch (fault) {
    emit(state.copyWith(fetchDetails: state.fetchDetails.toFailed(fault: fault)));
  }
}
```

---

## 2. Firestore Collections Registry (`lib/services/firebase/collections.dart`)

**Rule: NEVER hardcode Firestore collection names as string literals** (e.g. `collection('Users')` or `collection('communities')`). Always reference the centralized `Collections` constants:

```dart
abstract class Collections {
  static const String users = 'Users';
  static const String communities = 'Communities';
  static const String tags = 'Tags';
  static const String reports = 'Reports';
  static const String appFeedback = 'app_feedback';
  static const String internships = 'internships';
  static const String events = 'events';
  static const String faculties = 'Faculties';
  static const String departments = 'Departments';
  static const String programs = 'Programs';
  static const String levels = 'Levels';
  static const String appPublicConfig = 'AppPublicConfig';
  static const String memberMessages = 'MemberMessages';
  static const String typingStatus = 'TypingStatus';
  static const String stories = 'Stories';
  static const String storyLikes = 'storyLikes';
  static const String notifications = 'notifications';
}
```

---

## 3. Crashlytics & Error Telemetry (`lib/services/firebase/crash/`)

Initialized during bootstrap via `EnhancedCrashlytics.ins.init()`. Combines Firebase Crashlytics with navigation breadcrumbs and active user metadata.

### Recording Exceptions

```dart
// Non-fatal exception (e.g., failed non-critical cache fetch)
await EnhancedCrashlytics.ins.recordNonFatalEvent(
  exception,
  stackTrace,
  reason: 'Failed to sync offline draft',
  includeNavigation: true,
);

// Fatal crash
await EnhancedCrashlytics.ins.recordFatalEvent(
  exception,
  stackTrace,
  reason: 'Critical database corrupt state',
);
```

### Telemetry Extensions (`_exts.dart`)

Any `String` or `Object` can log breadcrumbs directly to Crashlytics:

```dart
// Add breadcrumb to Crashlytics logs
'User opened event registration modal'.flog();

// Track user action with route context
'register_event_button_clicked'.trackUserAction();
```

---

## 4. Structured Logging & Navigation Observer (`lib/services/logging/`)

### AppLog (`lib/services/logging/app_log.dart`)

Never use raw `print()` or `debugPrint()`. Use the `.appLog()` extension for color-coded, tagged console output:

```dart
// Simple debug log
'Initialized auth state listener'.appLog();

// Warning with tag
'Network latency exceeded threshold: ${latency}ms'.appLog(
  level: AppLogLevel.warning,
  tag: 'NETWORK',
);

// Error log (automatically forwarded to Crashlytics breadcrumbs)
'Failed to load stories for user $uid'.appLog(
  level: AppLogLevel.error,
  tag: 'STORIES',
  showCallerInfo: true,
);
```

Available levels: `.debug`, `.info`, `.warning`, `.error`, `.success`.

### RouteLogger (`lib/services/logging/route_logger.dart`)

Registered in `MainMobileApp`'s `navigatorObservers`:
- Automatically logs all navigation actions (`PUSHED`, `POPPED`, `REPLACED`, `REMOVED`) with route names and arguments.
- Maintains `RouteLogger.routeHistory` and `RouteLogger.secondLastRoute` so crashes include the exact path the student navigated before crashing.

---

## 5. Local Notifications (`lib/services/notifications/`)

Local alert notification service powered by `flutter_local_notifications` and timezone-aware `zonedSchedule`:
- Managed by `LocalNotificationHandler.ins` (initialized in `bootstrap.dart`, registers Android channels `detox_focus_live`, `detox_focus_done`, `detox_daily_goal_reminder`, and captures cold-launch tap details via `consumePendingLaunchResponse()`).
- **Focus Timer Alerts**:
  - `showOngoingFocus(...)` / `cancelOngoingFocus()` — silent persistent progress notification while a timer runs.
  - `scheduleFocusCompletion(...)` / `triggerFocusCompletionNow(...)` / `cancelFocusCompletion()` — scheduled exact (with inexact fallback) or immediate foreground alert when a focus timer expires, gated by `AppSettings.focusAlertsEnabled`.
- **Daily Study Goal Reminders**:
  - `nextInstanceOfTime(hour, minute)` — DST-safe local wall-clock scheduling helper.
  - `scheduleDailyGoalReminder(hour, minute)` / `cancelDailyGoalReminder()` / `triggerDailyGoalReminderNow()` — recurring daily reminder (`DateTimeComponents.time`) prompting the student to write down their study goals.
- **Tap Routing**:
  - `HomeScreen` (`_ScreenState`) listens to `LocalNotificationHandler.ins.responses` and `consumePendingLaunchResponse()` to navigate to the Focus tab (`focus_ongoing`, `focus_done:*`) or Dashboard tab (`daily_goal_reminder`).
- **Custom Alerts**:

```dart
// Trigger an immediate system notification banner
await LocalNotificationHandler.ins.triggerNotification(
  title: 'Event Reminder',
  body: 'AI Workshop begins in 15 minutes at Hall 3',
  channelId: 'campus_alerts',
  channelName: 'Campus Alerts',
);
```

---

## 6. HTTP Client & Network Inspector (`lib/services/http/`)

Used when connecting to external university systems or REST endpoints:
- `BaseApi`: Configured with automatic exponential backoff retry client (`_RetryClient`), standard JSON headers, and timeout handling.
- `AppAlice`: In-app network traffic inspector (`alice_lightweight`).
  - Active in `dev` and profile builds.
  - Automatically intercepts all requests made through `BaseApi`.
  - Accessible in the app by **long-pressing the bottom navigation bar** or calling `AppAlice.ins.showInspector()`.

---

---

## 7. Domain Event Tracking (`lib/core/services/analytics_service.dart`)

Detox mandates type-safe domain analytics tracking for core user intent and key product conversions via `AnalyticsService.ins`.

### Event Naming & Parameter Invariants
1. **Naming Convention**: `snake_case` using `<noun>_<action>` or `<feature>_<action>` (e.g. `community_joined`, `community_left`, `community_created`, `event_rsvp_updated`).
2. **Standard Parameters**:
   - Every domain event must include entity identifiers (e.g., `community_id`, `category`, `type`).
   - Never log Personally Identifiable Information (PII) such as passwords, raw email addresses, or phone numbers.
   - Use string, integer, or double values in event parameters.

### Implementation Pattern (in Cubits or Controllers)
```dart
AnalyticsService.ins.logEvent(
  'community_joined',
  {
    'community_id': community.id,
    'community_name': community.name,
    'category': community.category,
    'type': community.type.value,
  },
);
```

---

## 8. Firebase Performance Monitoring (`lib/services/firebase/performance.dart`)

Detox tracks network queries, batch operations, and view-rendering latency using `firebase_performance` via `AppPerformance.trace`.

### Performance Tracing Guidelines
1. **Trace Naming Convention**: `<feature>_<operation>_duration` (e.g. `communities_fetch_duration`, `communities_create_duration`).
2. **Guaranteed Cleanup**: Traces must always be stopped even if an exception occurs during the operation (guaranteed via `try / finally`).
3. **Trace Attributes & Metrics**:
   - Use `putAttribute(key, value)` for query filters (e.g., `category`, `type`).
   - Use `setMetric(key, value)` for payload sizes (e.g., `item_count`).

### Implementation Pattern
```dart
final items = await AppPerformance.trace(
  name: 'communities_fetch_duration',
  attributes: {
    if (category != null) 'category': category,
    if (type != null) 'type': type.value,
  },
  action: (trace) async {
    final result = await _CommunitiesProvider.fetchCommunities(...);
    trace.setMetric('item_count', result.length);
    return result;
  },
);
```

---

## 9. Developer Rules & Invariants

1. **No Raw String Collections**: Always use `Collections.<name>` from `lib/services/firebase/collections.dart`.
2. **No Raw Prints**: Use `.appLog()` for debugging and trace logging.
3. **No Uncaught SDK Exceptions**: DataProviders must catch and map all exceptions to typed `Fault` subclasses.
4. **Log Breadcrumbs for Key Actions**: Use `'action_name'.trackUserAction()` or `'message'.flog()` for significant user steps (login, registration, post creation).
5. **Domain Event Instrumentation**: Core actions (joining, creating, filtering) must log structured domain events via `AnalyticsService.ins.logEvent(...)`.
6. **Performance Traces on Data Fetching**: Heavy data queries must be wrapped with `AppPerformance.trace(...)`.
7. **Route Navigation via AppRoutes**: Always use named routes defined in `lib/core/routes/routes.dart` with `.push(context)`, `.pushReplace(context)`, or `.pushAndClear(context)`.

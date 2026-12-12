---
slug: port-from-unbroken-mobile
status: backlog
created: 2026-12-12
source_repo: /Users/syed/Development/Flutter_Projects/unbroken_mobile
target_repo: /Users/syed/Development/Flutter_Projects/cite-2026_mobile/cite_2026
---

# 📋 BACKLOG — Port & Polish Reusable Features + Light/Dark Theme from `unbroken_mobile`

> **Purpose:** Complete, self-contained implementation specification for an AI coding agent to port and polish reusable features and the Light/Dark theme system from `unbroken_mobile` into **Detox** (`cite_2026`).
> **Scope Constraint:** Implement **only** what can be ported and polished from `unbroken_mobile`. Net-new Detox features (Nearby Study Places, Place Details, My Favourites, Reviews, Rewards/Badges engine) are **strictly out of scope** for this plan and will be implemented in subsequent plans.

---

## Mandatory Harness Rules (Read Before Writing Any Code)

Before touching any file in `/Users/syed/Development/Flutter_Projects/cite-2026_mobile/cite_2026`, read:
1. [AGENTS.md](../../../AGENTS.md)
2. [docs/INDEX.md](../../INDEX.md)
3. [docs/architecture/DECISIONS.md](../../architecture/DECISIONS.md) (especially **ADR-001..ADR-023**)
4. [docs/features/CATALOGUE.md](../../features/CATALOGUE.md)

Every file created or modified **must** obey:
- **Package rewrite:** Change all `package:unbroken_mobile/...` imports to `package:detox/...` and all user-facing `"Unbroken"` strings to `"Detox"`.
- **Zero Barrel Files (ADR-018):** Never create or import `index.dart`, `models.dart`, or `export '...'` aggregator files. Always import the exact source file.
- **Zero Backward Compatibility (ADR-019):** Never add `@deprecated` wrappers, legacy shims, or email-keyed Firestore user doc migrations.
- **Map-Only Repo Boundary (ADR-013):** Public methods on `*Repo` classes accept/return only `Map<String, dynamic>`, `List<Map<String, dynamic>>`, or primitives. Cubits convert raw maps via `Model.fromJson(raw)`.
- **Private Widget Classes Only (ADR-005):** Never return widgets from helper functions (`Widget _buildFoo()`). Always use `class _Foo extends StatelessWidget`.
- **Freezed + JSON Serializable (ADR-006):** Use `@freezed` for domain models and run `dart run build_runner build --delete-conflicting-outputs`.
- **Centralized Collections & Typed Faults:** Always use `Collections.*` from `lib/services/firebase/collections.dart` and wrap external SDK/IO exceptions into `Fault` subtypes (`lib/services/fault/faults.dart`).
- **Design Tokens:** Use `AppTheme.c.*`, `Space.*`, `AppText.*`, and `AppProps.*`. No raw hex colors or raw millisecond durations in widgets.

---

## 1. Strict Scope Boundary

### IN SCOPE (Port & Polish — 7 Modules)
1. **Light & Dark Theme System + Typography + Live `ThemeMode` Wiring**
2. **Core Firebase Helpers & Reusable Shared Widgets/Animations**
3. **Google Sign-In Only Authentication + Splash Auth Gate**
4. **Trimmed Settings Screen & Account Card** (`ThemeMode` switcher, daily study goal setting, sign-out)
5. **Home Bottom-Navigation Shell & Dashboard Skeleton** (lazy `IndexedStack`, docked timer banner slot, placeholder tab for deferred Places)
6. **Wall-Clock Focus Timer Engine, Docked Banner & Completion Notifications** (adapted from `active_task/` + `local_notification_service.dart`, with 25/45/60m presets + isolated `kDebugMode` test preset)
7. **Study Streak Calculator & Progress View Shell with `AppActivityHeatmap`** (adapted from `streak_calculator.dart`, `progress/`, and `design/heatmap/`)

### STRICTLY OUT OF SCOPE (Do NOT Implement Here)
- **Nearby Study Places:** No `geolocator`, no Google Places API client, no Haversine calculation, no List/Map places UI (only a clean themed placeholder tab in `HomeScreen`).
- **Place Details, My Favourites, Ratings & Reviews, Admin Moderation:** Deferred to later plans.
- **Full Points & Milestone Badges Engine:** Only reserve default schema fields (`totalPoints`, `currentStreak`, `longestStreak`, `lastStudyDate`, `unlockedBadges`) on `UserProfile` during initial Firestore provisioning. Do not build badge-unlock rules or rewards screens yet.
- **Unbroken-Specific Features to Skip Completely:**
  - `features/core/habits/`
  - `features/core/tasks/`
  - `features/core/goals/`
  - `features/core/focus/` ("Today's 3" task list)
  - `features/core/onboarding/`
  - `services/firebase/cloud_uid_to_email_migrator.dart` and `Collections.userDocumentId` email keying
  - `services/firebase/history_window_helper.dart` (unless needed later)
  - Unbroken's `dayEndHour` / `atRiskWindowHours` / `earlyEndedDayKey` / `unfinishedTasksAction` / `sinkCompletedHabits` / `streakSounds` settings

---

## 2. Known Cross-Project Incompatibilities & Pitfalls (Mandatory Fixes)

Do **not** blindly copy-paste code across the two repos. Address every difference below:

### Pitfall 1 — `google_sign_in` v6 (`^6.2.2`) vs v7 (`^7.2.0`) Breaking API
`unbroken_mobile` uses `google_sign_in: ^6.2.2` (`GoogleSignIn().signIn()`), which **does not compile** in `cite_2026` (`google_sign_in: ^7.2.0`).

In `cite_2026`, `_AuthProvider` must use the v7 singleton API:
```dart
class _AuthProvider {
  FirebaseAuth get _auth => FirebaseAuth.instance;
  static Future<void>? _googleInitFuture;

  Future<void> _ensureGoogleInitialized() {
    return _googleInitFuture ??= GoogleSignIn.instance.initialize();
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google Sign-In did not return an ID token');
      }

      // Optional: fetch accessToken if authorization exists; idToken alone
      // satisfies FirebaseAuth GoogleAuthProvider.credential on mobile.
      final authz = await account.authorizationClient.authorizationForScopes(
        const ['email', 'profile'],
      );

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: authz?.accessToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw Exception('Firebase authentication returned no user');
      }
      return _mapUser(user)!;
    } on GoogleSignInException catch (e, s) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw UnknownFault('Sign-in was cancelled.', s);
      }
      throw UnknownFault(e.description ?? 'Google sign-in failed.', s);
    } on FirebaseAuthException catch (e, s) {
      throw FirebaseAuthFault.fromFirebaseAuthException(e, s);
    } catch (e, s) {
      if (e is Fault) rethrow;
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<void> signOut() async {
    try {
      await _ensureGoogleInitialized();
      await Future.wait([
        GoogleSignIn.instance.signOut(),
        _auth.signOut(),
      ]);
    } catch (e, s) {
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }
}
```
> **Note:** Check `android/` and `ios/` Google Sign-In configuration (`REVERSED_CLIENT_ID` in `Info.plist`, SHA-1 / `google-services.json`) if testing on device; do not modify `firebase_options.dart`.

### Pitfall 2 — `AppColors.primary` Anomaly in `unbroken_mobile`
In `unbroken_mobile/lib/configs/theme/_colors.dart` (lines 29–31), someone left experimental ARGB values (`Color.fromARGB(255, 32, 11, 149)` indigo and green `primaryDark`) that contradict its own `#E2603A` doc comment and `AppColorsDark.primary` (`#EB6B44`).
- **Fix when porting:** Keep all warm cream/parchment light surfaces (`#FCF6EC` → `#F5E7D3`, `#FFFBF4`, `#2A211B` ink) and warm charcoal dark surfaces (`#171311` → `#100D0B`, `#251F1C`, `#F7F1E8` ink), and set coherent light primary tokens:
  - `primary = Color(0xFFE2603A)` (Flame Orange, matching `AppColorsDark.primary = Color(0xFFEB6B44)`)
  - `primaryLight = Color(0xFFF08A68)`
  - `primaryDark = Color(0xFFB94322)`
  - `accent = Color(0xFFF26B21)`

### Pitfall 3 — Font Assets (`Bricolage` + `Hanken` vs `Poppins`)
`unbroken_mobile` uses `Bricolage.ttf` (headings + `stat`/`heroStat`) and `Hanken.ttf` (body), whereas `cite_2026` currently only has `Poppins-*.ttf` in `assets/fonts/` and aliases `geist`/`fraunces` to `Poppins` in `lib/gen/assets/fonts.gen.dart`.
- **Fix:** Copy `Bricolage.ttf` and `Hanken.ttf` from `unbroken_mobile/assets/fonts/` into `cite_2026/assets/fonts/`, register both families in `cite_2026/pubspec.yaml`, and update `cite_2026/lib/gen/assets/fonts.gen.dart` to expose `bricolage`, `hanken`, and `poppins`.

### Pitfall 4 — `SignOutCleanupRegistry` API Upgrade
`cite_2026/lib/core/lifecycle/sign_out_cleanup_registry.dart` currently only supports synchronous `void Function()` + `runAll()`.
- **Fix:** Upgrade `SignOutCleanupRegistry` directly to `unbroken_mobile`'s 2-phase async `FutureOr<void> Function()` design (`register`, `registerPostSignOut`, `runPreSignOut`, `runPostSignOut`, `runAll`) so Firestore stream listeners cancel **before** `FirebaseAuth.signOut()`.

### Pitfall 5 — `FirebaseConfig` Missing Constants
`cite_2026/lib/services/firebase/firebase_config.dart` currently only defines `functionsRegion`.
- **Fix:** Add `queryTimeout` (15s), `writeTimeout` (2s), `maxCacheSizeBytes` (50 MB), and `maxDeleteBatchSize` (450) before porting `firestore_write_helper.dart`.

### Pitfall 6 — Canonical `users/{uid}` Keying (Drop Email Doc IDs)
`unbroken_mobile` uses `Collections.userDocumentId(email)` and `CloudUidToEmailMigrator`.
- **Fix:** For Detox, **always** key user documents by Firebase `uid` (`_firestore.collection(Collections.users).doc(uid)`), matching `docs/features/CATALOGUE.md`. Do **not** port `CloudUidToEmailMigrator` or `AuthUser.firestoreDocumentId`.

### Pitfall 7 — `LocalNotificationHandler` vs `LocalNotificationService`
`cite_2026` already has `lib/services/notifications/local.dart` (`LocalNotificationHandler`) with a debug-only Alice inspector notification tap (`if (kDebugMode && details.id == 0) AppAlice.ins.showInspector();`).
- **Fix:** Extend `LocalNotificationHandler` in `lib/services/notifications/local.dart` (do not create a duplicate competing service class) with timezone initialization (`timezone` + `flutter_timezone`, already in `pubspec.yaml`), `requestPermissions()`, `scheduleFocusCompletion(...)`, `showOngoingFocus(...)`, and cancel helpers, while preserving the Alice debug tap.

### Pitfall 8 — Packages Not Present in `cite_2026/pubspec.yaml`
`unbroken_mobile` depends on `package_info_plus`, `device_info_plus`, `flutter_screenutil`, and `firebase_app_check`, which are **not** in `cite_2026/pubspec.yaml`.
- **Fix:** Do **not** add unused packages. Omit `PackageInfo.fromPlatform()` in `_AppVersionFooter` (display static `'Detox'` or omit footer version lookup).

---

## 3. Detailed Module-by-Module Implementation Guide

### Module 1 — Light & Dark Theme System + Typography

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| `assets/fonts/Bricolage.ttf`, `Hanken.ttf` | `assets/fonts/` | Copy binary font files |
| `pubspec.yaml` (fonts section) | `pubspec.yaml` | Register `Bricolage` (700, 800) & `Hanken` (400, 500, 600) |
| `lib/gen/assets/fonts.gen.dart` | `lib/gen/assets/fonts.gen.dart` | Add `bricolage` and `hanken` constants alongside `poppins` |
| `lib/configs/theme/_colors.dart` | `lib/configs/theme/_colors.dart` | Port `AppColors` & `AppColorsDark` (apply Pitfall 2 fix on `AppColors.primary*`; omit `HabitPalette` unless needed later) |
| `lib/configs/theme/_theme_model.dart` | `lib/configs/theme/_theme_model.dart` | Port extended `_ThemeModel` (`hint`, `inkFaint`, `inkMuted`, `bgGradientTop`, `bgGradientBottom`, `divider`, `fieldBorder`, `emptyCell`, `screenGradient`) |
| `lib/configs/theme/_theme_data.dart` | `lib/configs/theme/_theme_data.dart` | Wire all new `_lightTheme` and `_darkTheme` tokens |
| `lib/configs/theme/_theme.dart` | `lib/configs/theme/_theme.dart` | Add `AppTheme.parseMode(String mode)` (`'light'`, `'dark'`, default `ThemeMode.system`) |
| `lib/configs/theme/_material.dart` | `lib/configs/theme/_material.dart` | Port full `_buildMaterialTheme` (dialogs, popup menus, bottom sheets, date/time pickers, `cardColor`, `dividerColor`) |
| `lib/configs/theme/_typography.dart` | `lib/configs/theme/_typography.dart` | Port `AppText.stat` & `AppText.heroStat` + `Bricolage`/`Hanken` weights |

**Check existing shared widgets:** Verify `cite_2026/lib/shared/widgets/` (buttons, forms, modals, alerts, snackbars) still compile cleanly against `_ThemeModel` (all existing `_ThemeModel` properties are preserved).

---

### Module 2 — Core Firebase Helpers & Reusable Shared Widgets

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| `lib/core/lifecycle/sign_out_cleanup_registry.dart` | `lib/core/lifecycle/sign_out_cleanup_registry.dart` | Upgrade to 2-phase async pre/post sign-out hooks |
| `lib/services/firebase/firebase_config.dart` | `lib/services/firebase/firebase_config.dart` | Add `queryTimeout`, `writeTimeout`, `maxCacheSizeBytes`, `maxDeleteBatchSize` (keep `functionsRegion`) |
| `lib/services/firebase/sync_status_tracker.dart` | `lib/services/firebase/sync_status_tracker.dart` | Copy directly |
| `lib/services/firebase/firestore_write_helper.dart` | `lib/services/firebase/firestore_write_helper.dart` | Copy directly (update import to `package:detox/...`) |
| — | `lib/services/firebase/collections.dart` | Add `sessions`, `favourites`, `reviews` constants alongside `users`, `notifications`, `reports` |
| `lib/shared/widgets/design/heatmap/*` | `lib/shared/widgets/design/heatmap/*` | Copy `app_activity_heatmap.dart`, `_calendar_month_grid.dart`, `_heatmap_cell.dart`, `_week_columns_grid.dart` |
| `lib/shared/widgets/animations/animated_text.dart`, `animated_checkmark.dart` | `lib/shared/widgets/animations/` | Copy directly (update imports) |

---

### Module 3 — Google Sign-In Only Auth & Splash Auth Gate

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| `lib/features/core/auth/models/auth_user.dart` | `lib/features/core/auth/models/auth_user.dart` | Copy Freezed model, **drop** `firestoreDocumentId` getter |
| — | `lib/features/core/auth/models/user_profile.dart` | New Freezed model (`uid`, `email`, `displayName`, `photoUrl`, `dailyGoalMinutes: 60`, `totalPoints: 0`, `currentStreak: 0`, `longestStreak: 0`, `lastStudyDate`, `unlockedBadges: []`) |
| `lib/features/core/auth/repositories/_auth_provider.dart` | `lib/features/core/auth/repositories/_auth_provider.dart` | Rewrite for `google_sign_in` **v7** (Pitfall 1) + `ensureUserProfile()` (`users/{uid}` `SetOptions(merge: true)` on first login without overwriting existing stats) |
| `lib/features/core/auth/repositories/auth_repo.dart` | `lib/features/core/auth/repositories/auth_repo.dart` | Copy Map-only repo facade + expose `ensureUserProfile(Map<String, dynamic> user)` |
| `lib/features/core/auth/viewmodel/cubit.dart`, `state.dart` | `lib/features/core/auth/viewmodel/cubit.dart`, `state.dart` | Port `AuthCubit`, `AuthState`, `SyncState`; remove `CloudUidToEmailMigrator`; call `AnalyticsService.ins.identifyUser(...)` on login |
| `lib/features/core/auth/views/login/**` | `lib/features/core/auth/views/login/**` | Port `login.dart`, `_login_listener.dart`, `_headline.dart`, `_error_banner.dart`. Replace `FlameHero` with a Detox icon badge (`Icons.bolt_rounded` or study/focus icon) and Detox copy. On login success, call `SettingsCubit.c(context).startObserving(uid)` and `FocusCubit.c(context).startObserving(uid)`, then `AppRoutes.home.pushReplace(context)` |
| `lib/features/core/splash/views/splash/*` | `lib/features/core/splash/views/splash/*` | Upgrade `SplashScreen` to stop `appStartupTrace` / `appStartupStopwatch`, observe `SettingsCubit` + `FocusCubit` if `AuthCubit` has a signed-in user, and route to `AppRoutes.home` or `AppRoutes.login` |

---

### Module 4 — Trimmed Settings Screen & Account Card

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| `lib/features/support/settings/models/day_settings.dart` | `lib/features/support/settings/models/app_settings.dart` | Create trimmed Freezed `AppSettings` (`themeMode: 'system'`, `dailyGoalMinutes: 60`, `remindersEnabled: false`, `weekStartMonday: false`, `progressRange: '1m'`) |
| `lib/features/support/settings/repositories/_settings_provider.dart`, `settings_repo.dart` | `lib/features/support/settings/repositories/_settings_provider.dart`, `settings_repo.dart` | Port Firestore `users/{uid}` stream + `SharedPreferences` local persistence. Keep `themeMode` intact across `clearLocalPreferences()` on sign-out so the user's chosen Light/Dark mode persists even on the Login screen |
| `lib/features/support/settings/viewmodel/cubit.dart`, `state.dart` | `lib/features/support/settings/viewmodel/cubit.dart`, `state.dart` | Port `SettingsCubit` with `setThemeMode`, `setDailyGoalMinutes`, `toggleWeekStartMonday`, `setProgressRange`, `toggleReminders`, and `SignOutCleanupRegistry` reset |
| `lib/features/support/settings/views/settings/**` | `lib/features/support/settings/views/settings/**` | Port `settings.dart`, `_state.dart`, `_account_card.dart`, `_theme_mode_tile.dart` (`_ThemeModeSection` with `'Warm cream light'` / `'Warm charcoal dark'` labels). Add a clean `_DailyGoalSection` (e.g., 30 / 60 / 90 / 120 min chips) and static `'Detox'` footer (no `package_info_plus`) |

---

### Module 5 — Home Bottom-Navigation Shell & Dashboard Skeleton

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| `lib/features/core/home/views/home/home.dart`, `_state.dart`, `widgets/_bottom_nav_bar.dart`, `widgets/_nav_bar_item.dart` | `lib/features/core/home/views/home/...` | Port lazy `IndexedStack` shell (`_visitedTabs` pattern) + `_BottomNavBar` + `_NavBarItem` + docked `ActiveFocusBanner` above the nav bar |
| `lib/features/core/home/views/today/widgets/_dashboard_header.dart` | `lib/features/core/home/views/dashboard/` | Build Detox **Dashboard** tab (`0`): greeting + Settings icon button (`AppRoutes.settings.push(context)`), Today's Study Goal progress card (today's minutes / `dailyGoalMinutes`, completed session count, streak count from `FocusCubit`), and quick-start button that switches to the Focus tab |

**Recommended 4-Tab Bottom Bar Mapping:**
- `0`: **Dashboard** (`Icons.home_rounded` / `DashboardTab`)
- `1`: **Focus** (`Icons.timer_rounded` / `FocusScreen`)
- `2`: **Progress** (`Icons.insights_rounded` / `ProgressScreen`)
- `3`: **Places** (`Icons.explore_rounded` / clean `_DeferredPlacesPlaceholder` card stating Nearby Study Places will be added next — do **not** implement Places/GPS/Favourites here)

---

### Module 6 — Wall-Clock Focus Timer Engine, Banner & Notifications

Adapt `unbroken_mobile/lib/features/core/active_task/` + `local_notification_service.dart` into `lib/features/core/focus/` without Unbroken's task-list coupling (`FocusItem`) or cross-device `active_task` mirroring:

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| — | `lib/features/core/focus/domain/debug_focus_config.dart` | Single isolated toggle per **ADR-022**: `const bool kEnableDebugFocusTimer = kDebugMode;` + `const int kDebugFocusDurationSeconds = 10;` so it can be flipped off or deleted in one place |
| `lib/features/core/active_task/models/active_task_session.dart` | `lib/features/core/focus/models/active_focus_session.dart` | Freezed wall-clock countdown model: `sessionId`, `plannedMinutes`, `durationSeconds`, `startedAt`, `targetEndAt`, `remainingSecondsWhenPaused`, `isPaused`, `hasCompleted`. Keep `remainingDuration(now)`, `elapsedDuration(now)`, `isExpiredAt(now)`, `progress(now)`, `formatCountdown()` |
| — | `lib/features/core/focus/models/focus_session_record.dart` | Freezed completed session entity: `id`, `plannedMinutes`, `completedMinutes`, `dateKey` (`YYYY-MM-DD` local), `startedAt`, `completedAt` |
| `lib/features/core/active_task/repositories/active_task_repo.dart` | `lib/features/core/focus/repositories/focus_repo.dart` | Local `SharedPreferences` active-session persistence (`loadActiveSession`, `saveActiveSession`, `clearActiveSession`) + Firestore `users/{uid}/sessions/{sessionId}` stream & `logCompletedSession(...)` via `runOptimisticWrite` (Map-only boundary) |
| `lib/features/core/active_task/viewmodel/cubit.dart`, `state.dart` | `lib/features/core/focus/viewmodel/cubit.dart`, `state.dart` | `FocusCubit`: preset durations (`25`, `45`, `60` min + optional debug `10s` pill when `kEnableDebugFocusTimer`), `startSession`, `pauseTimer`, `resumeTimer`, `completeSession` (logs completed session to Firestore + cancels notification), `resetTimer`, `onAppPaused`, `onAppResumed` (recalculates from wall-clock `targetEndAt`) |
| `lib/services/notifications/local_notification_service.dart` | `lib/services/notifications/local.dart` | Add `timezone`/`flutter_timezone` init, `requestPermissions()`, `scheduleFocusCompletion(...)`, `cancelFocusCompletion()` into existing `LocalNotificationHandler` while keeping Alice debug tap |
| `lib/features/core/active_task/widgets/active_task_banner.dart` | `lib/features/core/focus/widgets/active_focus_banner.dart` | Docked live countdown bar above bottom nav when user navigates away from Focus tab (with Pause/Resume, Complete, and tap-to-jump to Focus tab) |
| — | `lib/features/core/focus/views/focus/focus.dart` + `widgets/` | Clean Focus Timer screen: duration selector chips (`25m`, `45m`, `60m`, and debug `10s` chip if enabled), circular/linear countdown readout using `tabularFigures`, Start / Pause / Resume / Complete / Reset controls, and Today's completed sessions summary |

---

### Module 7 — Study Streak Calculator & Progress Shell

| Source (`unbroken_mobile`) | Target (`cite_2026`) | Action |
|---|---|---|
| `lib/features/core/habits/models/streak_stats.dart` | `lib/features/core/focus/models/streak_stats.dart` | Freezed `StreakStats(current, best, lastCompletedDay)` |
| `lib/features/core/habits/domain/streak_calculator.dart` | `lib/features/core/focus/domain/streak_calculator.dart` | Port & simplify to accept `Set<DateTime>` or `List<FocusSessionRecord>` using local `YYYY-MM-DD` date keys (drop Unbroken's `dayEndHour` and `Habit`/`Entry` parameters) |
| `lib/features/core/progress/domain/progress_range.dart` | `lib/features/core/progress/domain/progress_range.dart` | Copy `ProgressRange` (`1m`, `3m`, `6m`) |
| `lib/features/core/progress/views/progress/**` | `lib/features/core/progress/views/progress/**` | Adapt `ProgressScreen`, `_state.dart`, `_progress_header.dart`, `_momentum_summary_row.dart`, `_progress_shimmer.dart`, `_progress_empty_body.dart` to read `FocusCubit` sessions + `StreakCalculator` + `AppActivityHeatmap` (intensity 0..4 derived from daily minutes vs `dailyGoalMinutes`). Omit `HabitsCubit`/`TasksCubit`/`GoalsCubit` |

---

## 4. Integration & Wiring Checklist

1. **`lib/core/bootstrap/bootstrap.dart`:** Initialize `LocalNotificationHandler.ins.init()` during startup (non-fatal try/catch).
2. **`lib/app.dart`:**
   - Register `AuthCubit`, `SettingsCubit`, and `FocusCubit` inside `MultiProvider` (`// bloc-initiate-start` .. `// bloc-initiate-end`).
   - Wrap `MaterialApp` in `BlocSelector<SettingsCubit, SettingsState, ThemeMode>(selector: (s) => AppTheme.parseMode(s.settings.themeMode), ...)`.
   - Pass `themeMode: themeMode`, `theme: materialLightTheme`, `darkTheme: materialDarkTheme`.
   - In `_AppShellState.didChangeAppLifecycleState`:
     - On `inactive`/`paused`/`detached`: call `FocusCubit.c(context).onAppPaused()` (keep existing `AnalyticsService` foreground duration logging).
     - On `resumed`: call `FocusCubit.c(context).onAppResumed()` and trigger date refresh if needed.
3. **`lib/router/routes.dart` & `lib/router/router.dart`:**
   - Register `AppRoutes.login`, `AppRoutes.settings`, alongside `AppRoutes.splash` and `AppRoutes.home`.
4. **Documentation Updates:**
   - Update `docs/screens/FLOWS.md` with `/login` and `/settings` routes.
   - Update `docs/features/CATALOGUE.md` statuses (`auth`, `home`, `focus`, `settings`, `progress` → `Implemented` or `Active` as completed).
   - Add checklists under `docs/feat-checklist/` and link them in `docs/feat-checklist/INDEX.md`.

---

## 5. Execution Order & Verification Gate

Implement in strict dependency order so the app compiles at every checkpoint:
1. **Module 1** (Fonts + Theme System + `_material.dart` + `_typography.dart`)
2. **Module 2** (Lifecycle/Firebase helpers + `Collections.*` + Heatmap & Animation shared widgets)
3. **Module 4 (Data Layer)** (`AppSettings` + `SettingsRepo` + `SettingsCubit` + `app.dart` `ThemeMode` selector)
4. **Module 3** (`AuthUser`/`UserProfile` + `AuthRepo` v7 + `AuthCubit` + `LoginScreen` + `SplashScreen` gate)
5. **Module 6** (`FocusSessionRecord`/`ActiveFocusSession` + `FocusRepo` + `FocusCubit` + `LocalNotificationHandler` scheduling + `ActiveFocusBanner` + `FocusScreen`)
6. **Module 7** (`StreakStats` + `StreakCalculator` + `ProgressRange` + `ProgressScreen` with `AppActivityHeatmap`)
7. **Module 5 & Module 4 UI** (`HomeScreen` 4-tab shell + Dashboard + `SettingsScreen`)

### Required Commands Before Declaring Complete
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart analyze
flutter test
```
Add unit tests covering:
- `ActiveFocusSession` remaining/elapsed/progress/expiration math (running, paused, expired).
- `StreakCalculator` local calendar date streaks (empty, single day, consecutive days, yesterday-anchor active streak, broken streak).
- `SettingsCubit` theme mode persistence (`system` / `light` / `dark`) and preservation across sign-out.
- `AuthCubit` sign-in success/cancel/failure and `SignOutCleanupRegistry` execution.

### Manual QA Checklist
- [ ] Light / Dark / System switch in Settings updates the entire app immediately and survives cold restart and sign-out.
- [ ] Google Sign-In signs in, creates `users/{uid}` in Firestore without overwriting existing fields on repeat login, and Sign-Out returns to `/login` cleanly.
- [ ] Focus Timer presets (`25m`, `45m`, `60m`, and `kDebugMode`-only `10s`) start, pause, resume, stay accurate across app backgrounding, fire local notification on completion, and log completed sessions under `users/{uid}/sessions/`.
- [ ] Progress tab renders `AppActivityHeatmap`, streak stats, and shimmer/empty states cleanly in both Light and Dark mode.
- [ ] Places tab shows a clean themed placeholder without GPS/Places API code.

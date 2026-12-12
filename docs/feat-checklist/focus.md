# Feature Checklist — Focus Timer (`focus`)

- [x] Domain models `ActiveFocusSession`, `FocusSessionRecord`, `StreakStats` use `@freezed` + `json_serializable`
- [x] Isolated debug preset toggle in `lib/features/core/focus/domain/debug_focus_config.dart` (ADR-022)
- [x] Wall-clock `targetEndAt` / `remainingSecondsWhenPaused` countdown math + `WidgetsBindingObserver` pause/resume sync
- [x] `FocusRepo` persists active local session in `SharedPreferences` and completed sessions under `users/{uid}/sessions/{id}` via `Collections.sessions` + `runOptimisticWrite`
- [x] `LocalNotificationHandler` extended with timezone-aware `scheduleFocusCompletion`, `showOngoingFocus`, and cancel helpers while preserving Alice debug tap
- [x] `FocusScreen` and docked `ActiveFocusBanner` implemented with design tokens (`AppTheme.c.*`, `Space.*`, `AppText.*`, `AppProps.*`)
- [x] Unit tests for `ActiveFocusSession` and `StreakCalculator`

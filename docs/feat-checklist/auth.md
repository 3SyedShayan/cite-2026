# Feature Checklist — Authentication (`auth`)

- [x] Domain models `AuthUser` and `UserProfile` use `@freezed` + `json_serializable`
- [x] Canonical `users/{uid}` Firestore keying via `Collections.users` (no email-keyed migration)
- [x] `AuthRepo` uses `google_sign_in` v7 singleton API (`initialize()`, `authenticate()`, `authorizationForScopes()`) behind Map-only boundary + `@visibleForTesting` seam
- [x] `AuthCubit` wires 2-phase `SignOutCleanupRegistry` (`runPreSignOut` -> `signOut` -> `runPostSignOut`) and `AnalyticsService.ins`
- [x] `LoginScreen` and `SplashScreen` gate navigation cleanly between `/login` and `/home`
- [x] Unit tests for `AuthCubit` sign-in/cancel/failure and sign-out cleanup order

# Feature Checklist — Rewards & Weekly University Leaderboard

> Verification checklist for `lib/features/core/rewards/` and `lib/features/core/leaderboard/`.

- [x] Domain models use `@freezed` + `json_serializable` (`PointEvent`, `RewardProfile`, `LeaderboardEntry`, updated `UserProfile` & `FocusSessionRecord`) with `build_runner` outputs generated
- [x] Collections registered in `lib/services/firebase/collections.dart` (`pointEvents`, `communities`, `members`) with zero raw collection strings
- [x] Repositories catch SDK exceptions and throw typed `Fault` subtypes, wrapping async ops with `AppPerformance.trace`
- [x] Cubits (`RewardsCubit`, `LeaderboardCubit`) use `BlocState<T>`, `PaginatedList<T>`, `Equatable`, and register sign-out cleanup in `SignOutCleanupRegistry`
- [x] Screens (`PointsHistoryScreen`, `LeaderboardScreen`) use `Screen`, `App.init(context)`, `AppTheme.c.*`, `AppText.*`, `Space.*`, `AppProps.*`, `AppShimmer`, and `AnimatedSwitcher`
- [x] Monday-start weekly leaderboard (`NUST`, `PAF-IAST`, `COMSATS`, `FAST`) supports live Top-50 streaming, `count()` rank summary card, cursor pagination, and single Settings dropdown
- [x] Firestore rules (`firestore.rules`) authored via `firestore-rules-author` and composite index configured in `firestore.indexes.json`
- [x] Unit, cubit, and widget tests added under `test/features/core/rewards/` and `test/features/core/leaderboard/`
- [x] `dart analyze` and `flutter test` pass with 0 issues

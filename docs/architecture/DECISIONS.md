# Architecture Decisions — Detox

Lightweight ADR log. Each decision records what was chosen, why, and what it rules out.
New decisions go here when made — not in chat. This is what the agent reads.

---

## ADR-001: Feature-First Organization with Modular Architecture

**Decision:** The project uses a **Feature-First Architecture** (`lib/features/<feature_name>/`) with strict separation of concerns, tiered repository patterns, Equatable domain models, short file naming, and pure screen composition within each feature module:
- `lib/features/<feature>/views/<screen>/` for presentation (pure screen composition, part-file widgets, ephemeral state).
- `lib/features/<feature>/repositories/` for domain data persistence, caching, and network abstraction.
- `lib/features/<feature>/models/` for immutable domain entities (`<model>.dart` using `Equatable`).
- `lib/features/<feature>/viewmodel/` for business logic (`cubit.dart` and `state.dart` with `BlocState<T>`).
- `lib/shared/` / `lib/ui/widgets/` for cross-feature shared design system components.
- `lib/services/` for global infrastructure (`services/fault/faults.dart`, `firebase/`, `logging/`).

Files use short, concise names (`cubit.dart`, `state.dart`, `<feature>_repo.dart`, `<entity>.dart`) rather than repetitive redundant prefixes.
**Why:** Combines high modularity and self-containment with clear separation of concerns, rapid unit-testability, and zero UI-logic entanglement.
**Rules out:** Monolithic global file dumping, raw SDK calls in views, GetX controllers, barrel files (all export aggregators), backward compatibility layers, or 1000-line god classes.
**Date:** 2026-10

---

## ADR-002: Multi-Tier State Management — Provider for Feature-Internal State, BLoC/Cubit for Connecting Features, Riverpod for Global Infrastructure Overlays

**Decision:**
- **Feature-Internal State (`provider`):** `ChangeNotifier` (`ChangeNotifierProvider` / `_ScreenState` in `_state.dart`) for feature-internal and screen-ephemeral state (form validation, focus nodes, local filters, tabs, text controllers, and feature-scoped UI coordination).
- **Cross-Feature / Connecting Features State (`flutter_bloc`):** `Cubit` / `Bloc` using `BlocState<T>` for domain logic and business state shared across or connecting different features, mounted at root in `lib/app.dart`.
- **Global & Infrastructure Reactive Overlays (`flutter_riverpod`):** `NotifierProvider` / `Notifier` within the root `ProviderScope` for cross-cutting infrastructure overlays and reactive service bridges (e.g., `networkConnectivityProvider` in `lib/features/support/connectivity/`).

**Why:** Keeps feature internals lightweight and self-contained with `provider`, enforces predictable cross-feature communication through `BLoC/Cubit`, and isolates global infrastructure overlays with `Riverpod`.
**Rules out:** GetX (`GetxController`, `Rx`, `Get.put`, `Get.find`, `Obx` — completely eliminated), uncontrolled `setState`, and ad-hoc cross-feature coupling.
**Date:** 2026-12

---

## ADR-003: BlocState\<T\> as the shared state wrapper

**Decision:** Every async action in a Cubit is a `BlocState<T>` field — no hand-rolled sealed state hierarchies.
**Why:** Consistent transitions (`.toLoading()`, `.toSuccess()`, `.toFailed()`), boolean getters (`.isLoading`, `.isSuccess`, `.isFailed`), and `.when()` functional rendering across all cubits without boilerplate.
**Rules out:** Per-cubit sealed class hierarchies (`UserLoading extends UserState`, etc.).
**Date:** 2026-05

---

## ADR-004: flutter_form_builder for all forms

**Decision:** All form screens use `flutter_form_builder` + `form_builder_validators` with custom wrapper widgets (`AppFormTextInput`, `AppFormDateInput`, `AppFormChipsInput`).
**Why:** Declarative validation, built-in reset, `saveAndValidate()`, consistent field state management. The `_FormKeys` / `_FormData` pattern makes field names refactor-safe.
**Rules out:** Hand-rolled form state, raw `TextEditingController` grids, `TextField` without `FormBuilderField`.
**Date:** 2026-05

---

## ADR-005: Private widget classes — never function widgets

**Decision:** All widget extraction must be a private class (`class _Foo extends StatelessWidget`), never a function returning a `Widget`.
**Why:** Function widgets don't participate in Flutter's element tree correctly — they skip const constructors, prevent rebuild optimizations, and show poorly in DevTools.
**Rules out:** `Widget _buildFoo() => ...`, helper functions returning `Widget`.
**Date:** 2026-05

---

## ADR-006: Freezed for Domain Data Models

**Decision:** Domain data classes use `@freezed` with `const factory` constructors, `json_serializable`, and `fromJson`/`toJson` generation. Code generation is executed via `dart run build_runner build --delete-conflicting-outputs`. Existing Equatable models may coexist or be migrated as needed.
**Why:** Guarantees immutability by default, generates clean `copyWith`, deep value equality, JSON serialization code, and concise data class definitions.
**Rules out:** Mutable data classes, manual boilerplate `copyWith`/`props` duplication for new models.
**Date:** 2026-05

---

## ADR-007: Single-Environment Firebase Setup

**Decision:** Detox runs as a single-environment setup using `DefaultFirebaseOptions.currentPlatform` in `lib/firebase_options.dart` without dev/prod build flavors.
**Why:** Keeps bootstrap and native build configuration simple while establishing core features.
**Rules out:** Multi-flavor runtime switching unless introduced later.
**Date:** 2026-12

---

## ADR-008: Gemini AI for Campus Life & Engagement

**Decision:** Use `firebase_ai` (Gemini) for campus assistance, event summaries, career recommendations, and student discovery rather than a third-party LLM API.
**Why:** Stays within the Firebase ecosystem — same auth context, same billing, same performance monitoring. No custom backend needed to proxy API keys. Direct SDK access simplifies the architecture.
**Rules out:** OpenAI API, custom proxy server, on-device models for campus intelligence.
**Date:** 2026-05

---

## ADR-011: Named routes + String extension navigation

**Decision:** All navigation uses `AppRoutes.*` string constants. Navigation calls are made via String extensions (`.push()`, `.pushReplace()`, `.popUntil()`, etc.) that wrap standard `Navigator.*` functions. The five main tab routes use `FadeRoute` via `onGenerateRoute`; auth and modal screens use the static `appRoutes` map. A `GlobalKey<NavigatorState>` (`navigator`) is available for imperative navigation outside the widget tree.
**Why:** Keeps call sites clean (`AppRoutes.home.push(context)` vs. `Navigator.pushNamed(context, '/home')`). String constants make route names refactor-safe. No third-party router dependency — Flutter's `Navigator` is the entire implementation. `FadeRoute` gives consistent cross-fade transitions without per-callsite setup.
**Rules out:** GoRouter, auto_route, Beamer, or any third-party navigation package. Raw `Navigator.pushNamed(context, '/route')` strings at call sites.
**Date:** 2026-05

---

## ADR-012: Multi-Tier Cache & Delta Sync Architecture (Firestore Read Optimization)

**Decision:** High-read campus collections (communities, events, feed, internships) use a multi-tier local caching strategy (`flutter_cache_manager`, `cached_network_image`, `shared_preferences`) combined with delta queries (`lastSearchTime`) as detailed in [CACHING.md](CACHING.md).
**Why:** Prevents runaway Cloud Firestore billing, provides offline responsiveness for students on unstable campus Wi-Fi, and minimizes network battery drain.
**Rules out:** Uncached repeated queries, naive fetch-on-every-navigation, unbounded full-collection syncing.
**Date:** 2026-05

---

## ADR-010: Data-driven widget pattern for complex themed widgets

**Decision:** Widgets with multiple styles, sizes, or states split their logic across four files: `_enums.dart` (variants), `_model.dart` (data shape), `_data.dart` (theme-aware maps), and the widget file. The widget reads `_mapPropsToData()[style]!` — it never contains inline `if`/`switch` chains for theming.
**Why:** Theme-sensitive values (colors, text styles, radii) are computed once per map lookup rather than scattered across `build()`. Adding a new variant is a `_data.dart` change only — the widget is untouched. Static getters must not be used in `_data.dart` maps because they capture the initial theme value and break on runtime theme switch; use functions or evaluate `AppTheme.c.*` directly inside the map factory.
**Rules out:** Inline `if (style == .primary) color = ...` chains inside `build()`, static `BoxDecoration` getters that reference `AppTheme.c`, monolithic widget files that embed all style logic.
**Applies to:** `lib/ui/widgets/core/button/`, `lib/ui/widgets/forms/`. Follow the same structure for any new widget that has ≥ 2 style variants or theme-sensitive color maps.
**Date:** 2026-05

---

## ADR-009: Sealed Fault hierarchy for all errors

**Decision:** All thrown errors use a subtype of `Fault` from `lib/services/fault/faults.dart`. Never `throw Exception(...)` or raw strings.
**Why:** Typed faults give consistent `.message` access for UI display, structured logging, and exhaustive pattern matching. `FirebaseAuthFault` maps Firebase error codes to user-friendly strings at the boundary.
**Rules out:** Raw exceptions, string throws, per-cubit error models.
**Date:** 2026-05

---

## ADR-013: Repo layer is Map-only at its boundary

**Decision:** Public functions on a `*Repo` class accept and return only `Map<String, dynamic>`, `List<Map<String, dynamic>>`, or primitives (`bool`, `int`, `String`, `double`, `void`). They MUST NOT return Dart model classes such as `UserData`. The only exception is a single-purpose function whose entire input/output is 1–2 primitive parameters (e.g. `Future<bool> exists(String id)`, `Future<String> uploadAvatar(File file)`).
**Why:** The repo is the boundary with the outside world (Firebase, HTTP, mocks). Keeping the public signature Map-based means:
- Backend changes don't ripple into the cubit layer.
- The `_*Parser` part-file owns Map shape normalization (snake_case → camelCase, default values, dropping unknown keys).
- The cubit owns the Map→Freezed model conversion via `Model.fromJson(raw)`, which is also where state typing already lives.
- Repos stay swappable: a `MockRepo` and `FirebaseRepo` have the same shape regardless of internal types.
**Rules out:**
- `Future<UserData> fetch()` in a repo public method.
- Importing `models/...` inside `<name>_repo.dart`.
- Returning hand-rolled DTO classes from repo functions.
- Hiding the Map under a typedef to dodge the rule.
**How to apply:** Inside the repo: provider returns a `Map`, parser normalizes the `Map`, repo returns the `Map`. Inside the cubit: `final raw = await UserRepo.ins.fetch(); final data = UserData.fromJson(raw);`. Then `emit(state.copyWith(fetch: state.fetch.toSuccess(data: data)))`.
**Date:** 2026-05

## ADR-014: Session userId via `initUid` / `resetUid` on cubits

**Decision:** A cubit that needs the signed-in user's uid holds it in its own state (`final String? userId`) and exposes `initUid(String uid)` / `resetUid()`. The auth-transition listeners set it on login / session-resume success and clear it on logout. A cubit MUST NOT read another cubit (e.g. `UserCubit`) to obtain the uid.
**Why:** App-wide modules like Library load per-user data but live below the same root `MultiProvider` as `UserCubit`, with no parent/child guarantee about emit ordering. Reading `UserCubit` from inside `LibraryCubit` would couple the two and make the data layer depend on widget-tree wiring. A self-owned `userId`, pushed in by the listeners that already own the auth transitions, keeps the cubit self-contained and unit-testable without a fake `UserCubit`.
**How to apply:** Add `final String? userId` to the state; `initUid(uid) => emit(state.copyWith(userId: uid))`; `resetUid() => emit(State.def())` (clears uid + loaded data). Wire the existing listeners: login success (`_login.dart`) and session-resume success (splash `_init.dart`) call `XCubit.c(context).initUid(state.user!.uid)`; logout success (profile + onboarding `_logout.dart`) calls `XCubit.c(context).resetUid()`. Per-action loads (`load()`) no-op when `userId == null`.
**Rules out:** `UserCubit.c(context)` (or any cross-cubit read) inside a data cubit purely to fetch the uid.
**Date:** 2026-06

---

## ADR-015: Mobile-Only Target (Decommissioning Web Admin)

**Decision:** Detox targets mobile only (iOS and Android). The Web Admin portal is decommissioned from this application target.
**Why:** Focuses the application entirely on student and campus community engagement on mobile devices. Eliminates multi-platform responsive desktop shell overhead, web-specific routing, and dual-surface code maintenance.
**Rules out:** Flutter web targets, desktop shells, web-only controllers and views.
**Date:** 2026-09

---

## ADR-016: Firebase + REST Backend Support

**Decision:** Firebase is the primary backend (Auth, Firestore, Crashlytics, Analytics, Performance), with `BaseApi` (`lib/services/http/api.dart`) available for external REST integrations via the repository/service layer.
**Why:** The Map-only repository boundary (ADR-013) allows plugging in either Firebase or REST providers without leaking external schema into cubits.
**Rules out:** Hardcoding external API calls inside UI widgets or cubits.
**Date:** 2026-12

---

## ADR-017: Internships Module without Geofenced Attendance

**Decision:** The Internships module is focused purely on opportunity discovery, role details, requirements, and application submission. The previous Geofenced Attendance tracking (`native_geofence`, `geolocator` attendance checks) is removed.
**Why:** Simplifies the internship pipeline, eliminates background location battery drain, avoids complex native geofencing permissions and platform incompatibilities, and focuses on core student career connections.
**Rules out:** Geofenced clock-in/clock-out, native geofencing background services, daily attendance logging.
**Date:** 2026-09

---

## ADR-018: Zero Barrel Files (Direct Explicit Imports Only)

**Decision:** The project strictly prohibits barrel files (`export '...';`, `index.dart`, `<category>.dart`, `<feature>.dart` re-export aggregators). Every Dart file must directly import the exact source file defining the needed symbols (e.g., `import 'package:detox/features/core/communities/models/community.dart';`).
**Why:**
- Barrel files obscure the true dependency structure between files and layers.
- They dramatically increase the risk of accidental circular dependencies.
- They bloat compiler and analyzer memory footprints and slow down incremental builds.
- They pollute IDE autocompletion and cause accidental leaks of internal implementation details across feature boundaries.
- Direct explicit imports guarantee unambiguous, transparent dependencies that are easy to refactor and trace.
**Rules out:** Creating or using barrel files, aggregator `index.dart` files, `models.dart` re-export files, `widgets.dart` re-export files, or re-exporting external package dependencies.
**Date:** 2026-10

---

## ADR-019: Zero Backward Compatibility Fallbacks (Canonical & Modern Codebase)

**Decision:** No backward compatibility layers, legacy wrappers, deprecated methods (`@deprecated`), compatibility aliases, or migration shims are permitted in the codebase. When an API, data model, route, or design token changes, all call sites across the application are refactored immediately and old code is removed in the same atomic change.
**Why:**
- Detox is an active greenfield mobile application, not a multi-year legacy public library.
- Maintaining compatibility shims adds dead code, increases cognitive burden, and causes divergent coding conventions.
- It prevents subtle bugs caused by lingering fallback execution paths.
- It ensures the codebase remains canonical, lean, and aligned with modern Dart & Flutter best practices at all times.
**Rules out:** `@deprecated` shims, forwarding methods, dual-signature APIs, legacy fallback branches, and obsolete code retained "just in case" for backward compatibility.
**Date:** 2026-10

---

## ADR-020: Google Sign-In Only Authentication

**Decision:** Detox authentication uses Google Sign-In exclusively (`google_sign_in` + `firebase_auth`), with automatic `users/{uid}` Firestore profile creation on first sign-in and logout cleanup wired through `SignOutCleanupRegistry`.
**Why:** Reduces onboarding friction for students, avoids password storage/reset UX overhead, and leverages `google_sign_in` + `firebase_auth` already configured in the project.
**Rules out:** Email/password registration and login forms, password-reset flows, and anonymous authentication unless explicitly introduced later.
**Date:** 2026-12

---

## ADR-021: Paid Google Places API for Nearby Study Places

**Decision:** Nearby libraries, study centres, and suitable cafés are fetched from the paid Google Places API behind the Map-only repository boundary (`BaseApi` + `TtlCache` caching, Haversine distance calculation, proximity sorting, keyword search, and category filters). Whether the Nearby Places UI displays a List, Map, or toggle is deferred until that feature is built.
**Why:** Paid Google Places data provides rich, accurate venue metadata (categories, addresses, coordinates, ratings/details) while `TtlCache` and the repository boundary prevent redundant API billing and keep external schemas out of Cubits and Views.
**Rules out:** Overpass/OpenStreetMap Places API as primary source, HTML scraping, or direct/uncached Places API calls inside UI widgets or cubits.
**Date:** 2026-12

---

## ADR-022: Isolated, Easily Removable Debug Focus Timer Shortcut

**Decision:** The Focus Timer may include a dev-only short-duration / fast-forward test option gated behind both `kDebugMode` and a single centralized compile-time toggle constant (e.g. `kEnableDebugFocusTimer`) isolated in one location, so it can be disabled with one boolean flip or cleanly deleted before release without modifying production timer logic.
**Why:** Enables rapid testing and demos of session completion, points, daily goal progress, and streaks without waiting 25–60 minutes, while guaranteeing release builds never expose test durations.
**Rules out:** Scattered `kDebugMode` branches across widgets/cubits or shipping debug timer presets in release builds.
**Date:** 2026-12

---

## ADR-023: Focus Timer Wall-Clock Semantics, Local-Date Streaks & Offline-Resilient Favourites

**Decision:**
- **Focus Timer:** Track running sessions via wall-clock `targetEndAt` timestamps (and `remainingSeconds` while paused), recalculating on app resume via `WidgetsBindingObserver` and scheduling completion alerts with `flutter_local_notifications`.
- **Streaks:** Compute daily streaks using local calendar date keys (`YYYY-MM-DD`) rather than raw 24-hour UTC diffs.
- **Favourites & Reviews:** Store lightweight place snapshots in `users/{uid}/favourites/{placeId}` so My Favourites works offline/when Places API is unavailable, and store reviews in a top-level `reviews/{reviewId}` collection (`placeId`, `userId`, `rating`, `comment`, `createdAt`).
**Why:** Wall-clock timestamps prevent timer drift when OSes suspend Dart timers in the background; local calendar date keys avoid breaking late-night study streaks; snapshot favourites provide instant offline access; a top-level `reviews` collection serves Place Details, per-user review lists, and optional admin moderation without collection-group index complexity.
**Rules out:** Pure `Timer.periodic` tick-decrement timers, raw UTC 24h streak math, and ID-only favourites that fail offline.
**Date:** 2026-12


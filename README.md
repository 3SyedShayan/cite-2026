# Detox

A Flutter mobile application (**iOS & Android**) that helps students beat social media distractions through structured focus sessions, daily study goal tracking, consistency rewards, and discovering nearby study spots.

---

## Core Features

- **Accounts & Persistence:** Google Sign-In only (`firebase_auth` + `google_sign_in`), persisting user profiles, study sessions, daily goal progress, points/streaks, favourites, and reviews across sessions in Cloud Firestore.
- **Focus Timer & Daily Goals:** Configurable daily study goal, `25` / `45` / `60`-minute focus timer presets (`Start`, `Pause`, `Resume`, `Complete`, `Reset`), wall-clock background accuracy, and local completion notifications.
- **Progress & Rewards:** Points awarded on session completion, local-calendar-date study streaks, activity heatmap, and milestone consistency mechanics.
- **Nearby Study Places:** GPS-based discovery via the Google Places API for libraries, study centres, and suitable cafés, with Haversine distance sorting, search, and category filters.
- **Favourites & Reviews:** Offline-resilient favourite study spots and validated 1–5 star ratings + text reviews per account.
- **Reliability & UX:** Light / Dark / System themes, shimmer loading skeletons (`AppShimmer`), offline connectivity banner (`connectivity_plus`), and graceful fallback states when GPS, internet, or Places data is unavailable.

---

## Tech Stack & Architecture

- **Framework:** Flutter / Dart (`sdk: ^3.13.2`), targeting mobile only (iOS & Android)
- **Architecture:** Feature-first modular layout (`lib/features/core/`, `lib/features/support/`) with Map-only repository boundaries and typed `Fault` error handling
- **State Management:**
  - `provider` (`ChangeNotifier`) for screen-ephemeral / feature-internal UI state
  - `flutter_bloc` (`Cubit` + `BlocState<T>`) for shared cross-feature domain state
  - `flutter_riverpod` for global infrastructure overlays (e.g., network connectivity)
- **Models & Codegen:** `freezed` + `json_serializable` (`build_runner`)
- **Backend & Services:** Firebase (`firebase_auth`, `cloud_firestore`, `firebase_crashlytics`, `firebase_analytics`, `firebase_performance`), `flutter_local_notifications`, `http` + `alice_lightweight`, `shared_preferences`, `flutter_cache_manager`

---

## Project Structure

```text
detox/
├── lib/
│   ├── configs/          # Design tokens (Space, AppTheme, AppText), BlocState, extensions
│   ├── core/             # Bootstrap, core bindings, analytics, sign-out lifecycle registry
│   ├── features/
│   │   ├── core/         # Core domain features (splash, home, auth, focus, rewards, places, ...)
│   │   └── support/      # Cross-cutting utilities (connectivity, settings)
│   ├── router/           # Named AppRoutes and transitions
│   ├── services/         # Faults, Firebase config/collections/crash/perf, cache, HTTP, logs, notifications
│   ├── shared/widgets/   # Reusable design system (core, design, forms, feedback, animations, headless)
│   ├── app.dart          # Root MainMobileApp widget
│   └── main.dart         # Entrypoint calling bootstrap()
├── docs/                 # Project Documentation Context Harness
└── AGENTS.md             # Agent architectural rules and harness protocol
```

---

## Getting Started

### Prerequisites
- Flutter SDK compatible with Dart `^3.13.2`
- Xcode (for iOS) and/or Android Studio / Android SDK (for Android)
- Firebase configured via `lib/firebase_options.dart` and native platform config files (`GoogleService-Info.plist` / `google-services.json`)

### Common Commands

```bash
# Install dependencies
flutter pub get

# Generate Freezed & JSON serialization files
dart run build_runner build --delete-conflicting-outputs

# Run the app on a connected device or simulator
flutter run

# Static analysis
dart analyze

# Run tests
flutter test
```

---

## Documentation

- [Documentation Index](docs/INDEX.md) — Central entrypoint for all architecture, convention, and widget docs
- [Feature Catalogue & Project Brief](docs/features/CATALOGUE.md) — Planned features, screens, Firestore layout, and acceptance goals
- [System Overview](docs/architecture/OVERVIEW.md) — Startup sequence and unidirectional data flow
- [Architecture Decisions (ADRs)](docs/architecture/DECISIONS.md) — Confirmed technical decisions (`ADR-001`–`ADR-023`)
- [Testing Guide](docs/TESTING.md) — Test seams, harnesses, and mocks
- [Execution Plans](docs/exec-plans/INDEX.md) — Backlog, active, and completed feature implementation plans

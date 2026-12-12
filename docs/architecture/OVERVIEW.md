# Beat Scroll — System Overview

Beat Scroll is a Flutter mobile application targeting iOS and Android, structured around a feature-first modular architecture with centralized infrastructure services and a shared design system.

## System Map

```
┌────────────────────────────────────────────────────────┐
│  Flutter Mobile App (iOS + Android)                    │
│  lib/ — UI, Cubits, Repos, Services, Configs           │
└──────────┬──────────────────────────┬──────────────────┘
           │ Firebase SDKs            │ REST / External APIs
┌──────────▼──────────┐   ┌──────────▼───────────────────┐
│  Firebase Services  │   │  HTTP Services (BaseApi)     │
│  Auth · Firestore   │   │  RetryClient + AppAlice      │
│  Crashlytics · Perf │   │  ConnectivityService probes  │
│  Analytics          │   │                              │
└─────────────────────┘   └──────────────────────────────┘
```

## Project Structure

```
beat_scroll/
├── lib/
│   ├── features/          # Feature-first modules
│   │   ├── core/<feat>/   # Core application features (starter: splash, home)
│   │   └── support/<feat>/# App support & lifecycle utilities (connectivity)
│   ├── shared/            # Shared UI components across features
│   │   └── widgets/       # Centralized design system (core, design, forms, feedback, headless, animations)
│   ├── services/          # Infrastructure services (fault, firebase/crash, logging, cache, connectivity, notifications, http)
│   ├── core/              # Core bindings, bootstrap, lifecycle, core services (analytics)
│   ├── configs/           # Design tokens, theme, typography, BlocState definitions
│   ├── router/            # Named routing and screen transitions
│   ├── app.dart           # Root MainMobileApp widget with route observers & NetworkConnectivityOverlay
│   └── main.dart          # Entrypoint calling bootstrap()
├── docs/                  # Project documentation (Context Harness)
└── AGENTS.md              # Antigravity Agent context harness instructions
```

## Startup Sequence

1. `main()` calls `bootstrap()` (`lib/core/bootstrap/bootstrap.dart`).
2. `WidgetsFlutterBinding.ensureInitialized()`, `Bloc.observer = const AppBlocObserver()`, and `AppText.init()`.
3. `ensureFirebaseInitialized()` initializes Firebase using `DefaultFirebaseOptions.currentPlatform` (`lib/firebase_options.dart`).
4. `EnhancedCrashlytics.ins.init()` wires Flutter and `PlatformDispatcher` fatal/async error capture + navigation breadcrumbs.
5. `FirebasePerformance` starts `app_bootstrap_duration` trace.
6. Locks portrait orientation and mounts `ProviderScope(child: MainMobileApp())`.
7. `SplashScreen` stops the startup trace on first frame and navigates to `AppRoutes.home`.

## Flutter App — Architecture Rules

**Modular domain separation & strict unidirectional data flow:**

```
UI Widgets (lib/features/<feature>/views/<screen>/widgets/)
  │  (dispatches user interactions)
  ▼
_ScreenState (lib/features/<feature>/views/<screen>/_state.dart)
  │  (dispatches business action)
  ▼
FeatureCubit (lib/features/<feature>/viewmodel/cubit.dart)
  │  (calls repository facade)
  ▼
FeatureRepo.ins (lib/features/<feature>/repositories/<feature>_repo.dart)
  │  (delegates to concrete data provider)
  ▼
_<Feature>Provider (lib/features/<feature>/repositories/<feature>_data_provider.dart)
  │  (calls Firestore using Collections.* / Firebase / REST)
  ▼
SDKs / Cloud / Database
```

**Hard rules:**
- Views must NEVER execute raw network/database calls directly — they delegate to feature-internal `provider` (`_ScreenState` / `ChangeNotifier`) and cross-feature `Cubit`/`Bloc`s.
- Main screens (`<screen>.dart`) strictly compose subwidgets and register ephemeral state; no raw inlined trees.
- Use `provider` (`ChangeNotifier`) for feature-internal state, `flutter_bloc` (`Cubit`/`Bloc`) for connecting different features / shared domain state, and `flutter_riverpod` for global infrastructure overlays (such as `networkConnectivityProvider`).
- Cubits and Riverpod notifiers manage state and logic, never importing UI layout files or talking directly to database SDKs.
- All database/network exceptions are caught in `_data_provider.dart` and thrown as typed `Fault` exceptions.
- Always use `Collections.*` from `lib/services/firebase/collections.dart` instead of raw collection strings.
- Always use `.appLog()` and `EnhancedCrashlytics` instead of `print()` for debugging and error logging.
- **Zero barrel files:** Always import directly from the source file where a symbol is defined; do not create or use barrel files (`export '...'` aggregators).
- **Zero backward compatibility:** Do not maintain deprecated shims or legacy wrappers; refactor directly to canonical, modern APIs.

## Key Documents

- Flutter layer patterns, screen anatomy, state management → `docs/architecture/FLUTTER.md`
- Infrastructure services, Faults, telemetry, logging → `docs/architecture/SERVICES.md`
- Firebase services in use and integration → `docs/architecture/FIREBASE.md`
- Caching & delta sync strategy → `docs/architecture/CACHING.md`
- Why we made key technical decisions → `docs/architecture/DECISIONS.md`
- Dart code style and pre-completion checklist → `docs/conventions/DART.md`
- State management (BLoC/Cubit, Riverpod, BlocState, _ScreenState) → `docs/conventions/STATE_MANAGEMENT.md`
- Space, theme, typography, navigation extensions → `docs/conventions/CONFIGS.md`
- All screens, status, user flows → `docs/screens/FLOWS.md`
- Screen file layout, listener/consumer wiring → `docs/screens/STRUCTURE.md`
- Shared widget catalogue → `docs/widgets/CATALOGUE.md`

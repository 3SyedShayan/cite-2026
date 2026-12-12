# Flutter Architecture — Beat Scroll

> For the full configs API — Space system, navigation shortcuts, typography, theme tokens, extensions — see **[docs/conventions/CONFIGS.md](../conventions/CONFIGS.md)**.
> For the state management guide, see **[docs/conventions/STATE_MANAGEMENT.md](../conventions/STATE_MANAGEMENT.md)**.
> For screen wiring and part-file structure, see **[docs/screens/STRUCTURE.md](../screens/STRUCTURE.md)**.

---

## 🏛️ Guiding Architectural Principle

**Domain Separation, Strict Unidirectional Data Flow & Mobile-Only Target.**

Beat Scroll adopts a production-grade architecture designed for high scalability, loose coupling, and maintainability:
1. **Clear Separation of Concerns**: UI layout is completely separated from screen controller state (`_ScreenState`), which is separated from business logic (`Cubit`), domain data abstraction (`Repo`), and raw data integrations (`DataProvider`).
2. **Strict Unidirectional Data Flow**: State and events move strictly in one direction. Views never touch repositories or Firebase directly.
3. **Short File Names & Domain Folders**: No bloated names like `user_management_repository.dart`. Files are grouped into focused domain folders (`repos/user/`, `blocs/user/`, `core/models/user/`) with short names (`cubit.dart`, `state.dart`, `user_repo.dart`, `user.dart`).
4. **Pure Screen Composition**: Screen root files (`<screen>.dart`) only import and compose subwidgets (`_Header`, `_Card`, `_Body`). Deep UI trees or business logic are strictly forbidden in the screen root.
5. **Direct Source Imports (Zero Barrel Files)**: Barrel files (`export '...';`, `index.dart`, `models.dart`) are strictly prohibited. Every file must import the exact source file defining the needed symbols.
6. **Canonical Modern Codebase (Zero Backward Compatibility)**: No deprecated shims, legacy compatibility wrappers, or fallback bridges. Call sites are migrated directly and outdated code is deleted immediately.

---

## 🗺️ Feature-First Directory Map & Pragmatic Tiering

Beat Scroll uses a **feature-first organization**, separated into campus domain features (`lib/features/core/`) and app support utilities (`lib/features/support/`). To eliminate unnecessary code bloat while preserving architectural integrity, we adopt **pragmatic tiering**:

- **Tier A (Domain Modules — Communities, Events, Chats, Internships, Stories, Auth)**:
  - Adopts full separation: 4-part repository facade (`_repo.dart`, `_data_provider.dart`, `_parser.dart`, `_mocks.dart`), Freezed domain models, dedicated `_state.dart` controllers for forms/interactions, and subwidget extraction.
- **Tier B (Utility & Support Modules — App Update, Connectivity, Maintenance, Feedback)**:
  - Compact data layer: single `<feature>_repo.dart` or service without artificial 10-line parser part files.
  - Direct dispatch: omit `_state.dart` if the screen has no forms or ephemeral state; call `FeatureCubit.c(context)` directly from widgets.
  - Single-file screens: small screens (< 100–120 lines) keep private widgets in `<screen_name>.dart`.
  - Mocks in `test/mocks/`: do not bundle unused mock fixtures into production sources.

A single feature domain (e.g., `communities`, `events`, `internships`) often contains **multiple screens** (e.g. hub directory, detail view, full catalog, creation form) and **feature-shared widgets**:

```
lib/
├── features/
│   ├── core/<feature_name>/          # Campus domain modules (events, communities, internships, etc.)
│   │   ├── views/<screen_name>/      # Multiple screens per feature (e.g., communities, community_detail, all_communities)
│   │   │   ├── <screen_name>.dart    # Screen root (pure composition coordinator, _Body)
│   │   │   ├── _state.dart           # _ScreenState extends ChangeNotifier (only when local ephemeral UI state exists)
│   │   │   ├── widgets/              # Screen-private widgets (part files: _header.dart, _card.dart)
│   │   │   ├── listeners/            # BlocConsumer / BlocListener part files (_submit.dart)
│   │   │   └── static/               # _form_keys.dart, _form_data.dart (if forms)
│   │   ├── widgets/                  # Feature-shared widgets (domain components reused across 2+ screens in this feature)
│   │   ├── viewmodel/                # Business logic & domain state management
│   │   │   ├── cubit.dart            # <Feature>Cubit (.c() accessor, domain state)
│   │   │   └── state.dart            # <Feature>State (part of 'cubit.dart', BlocState<T> fields)
│   │   ├── repositories/             # Domain Data Layer (4-file part pattern for Tier A; single repo for Tier B)
│   │   └── models/                   # Feature Domain Entities (Freezed / Equatable)
│   │
│   └── support/<support_feature>/    # App support & lifecycle features (app_update, connectivity, feedback, widget_showcase)

├── shared/                           # App-wide UI design system (zero domain knowledge, 'App' prefix)
│   └── widgets/                      # Centralized design system (core, design, forms, feedback, headless, animations)
├── services/                         # App-wide infrastructure services (see docs/architecture/SERVICES.md)
│   ├── fault/                        # Fault hierarchy (faults.dart: HttpFault, FirebaseFault)
│   ├── firebase/                     # Collections.dart, EnhancedCrashlytics
│   ├── logging/                      # .appLog(), RouteLogger
│   ├── notifications/                # LocalNotificationHandler
│   └── http/                         # BaseApi, AppAlice network inspector
├── configs/                          # Design tokens, theme, typography, BlocState types
├── core/                             # Global routes, app lifecycle, core bindings, env, bootstrap
└── app.dart                          # Root MainMobileApp widget
```

---

## 🔄 Strict Unidirectional Data Flow

Data and events flow in a strict, single-directional circle:

```
┌─────────────────────────────────────────────────────────────────┐
│                     1. UI Presentation                          │
│ lib/features/<feature>/views/<screen>/widgets/_<widget>.dart    │
│ - Displays UI based on Cubit state or _ScreenState              │
│ - Dispatches user action (tap, submit)                          │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Calls _ScreenState.s(context)
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│              2. Screen Controller (_ScreenState)                │
│ lib/features/<feature>/views/<screen>/_state.dart               │
│ - Validates form (formKey.saveAndValidate())                    │
│ - Manages focusNodes, local flags, text controllers             │
│ - Dispatches to FeatureCubit.c(context).doAction(values)        │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Invokes FeatureCubit
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│               3. Business Logic (FeatureCubit)                  │
│ lib/features/<feature>/viewmodel/cubit.dart                     │
│ - Emits loading: state.copyWith(action: action.toLoading())     │
│ - Invokes FeatureRepo.ins.action(values)                        │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Calls FeatureRepo.ins
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│             4. Repository Facade (FeatureRepo.ins)              │
│ lib/features/<feature>/repositories/<feature>_repo.dart         │
│ - Single entry point for domain data operations                 │
│ - Swappable test seam (@visibleForTesting static set ins)       │
│ - Delegates to private _<Feature>Provider & _<Feature>Parser    │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Delegates
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│         5. Concrete Data Provider (_<Feature>Provider)          │
│ lib/features/<feature>/repositories/<feature>_data_provider.dart│
│ - Talks to Firestore, Firebase Auth, HTTP                       │
│ - Catches SDK exceptions -> wraps and throws Fault              │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Returns raw data or throws Fault
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                 6. Cubit Resolution & Emission                  │
│ lib/features/<feature>/viewmodel/cubit.dart                     │
│ - Converts raw data to Freezed Domain Models                    │
│ - On Success: emits state.copyWith(action: toSuccess(...))      │
│ - On Catch Fault: emits state.copyWith(action: toFailed(...))   │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Stream updates listeners
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│               7. UI Side Effects & Re-rendering                 │
│ lib/features/<feature>/views/<screen>/listeners/_<action>.dart  │
│ - BlocConsumer: hides/shows FullScreenLoader                    │
│ - On Failure: UIFlash.error(context, state.action.error)        │
│ - On Success: routes to next screen or triggers UI refresh      │
└───────────────────────────────┬─────────────────────────────────┘
```

### Invariant Rules:
1. **Views NEVER call repositories or Firebase directly.** All interactions go through `_ScreenState` and Cubits.
2. **Cubits NEVER import UI widgets or layout files.**
3. **Cubits NEVER call Firestore or Firebase SDKs directly.** They delegate exclusively to `FeatureRepo.ins`.
4. **DataProviders ALWAYS catch external exceptions and throw `Fault` types** (see [SERVICES.md](SERVICES.md)).
5. **Always use `Collections.*`** from `lib/services/firebase/collections.dart` — NEVER hardcode raw Firestore collection strings.
6. **Always use `.appLog()` and `EnhancedCrashlytics`** instead of raw `print()` for debugging and telemetry.
7. **Zero Barrel Files**: NEVER create or use barrel files (`index.dart`, `models.dart`, `<feature>.dart` re-export aggregators). Every file must import the exact source file directly.
8. **Zero Backward Compatibility**: NEVER add or retain `@deprecated` wrappers, legacy shims, or dual-compatibility layers. Update call sites atomically and keep the codebase canonical.

---

## 📦 Feature Repositories Architecture (`lib/features/<feature>/repositories/`)

Every repository domain consists of a single folder containing 4 files tied together using Dart `part` directives:

```
lib/features/<feature>/repositories/
├── <feature>_repo.dart          # Public API facade, singleton, test seam
├── <feature>_data_provider.dart # Private _<Feature>Provider (raw SDK calls + Fault mapping)
├── <feature>_parser.dart        # Private _<Feature>Parser (pure mappings)
└── <feature>_mocks.dart         # Private _<Feature>Mocks (offline fixtures)
```

### 1. Repository Facade (`<domain>_repo.dart`)
```dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:beat_scroll/services/fault/faults.dart';
import 'package:beat_scroll/services/firebase/collections.dart';

part '<domain>_data_provider.dart';
part '<domain>_parser.dart';
part '<domain>_mocks.dart';

class UserRepo {
  static UserRepo _instance = UserRepo._();
  UserRepo._();

  static UserRepo get ins => _instance;

  /// Test seam: swap in mock repository in unit tests
  @visibleForTesting
  static set ins(UserRepo repo) => _instance = repo;

  Future<Map<String, dynamic>> fetchProfile(String uid) =>
      _UserProvider.fetchProfile(uid);

  Future<void> update(String uid, Map<String, dynamic> fields) =>
      _UserProvider.update(uid, fields);
}
```

### 2. Data Provider (`<domain>_data_provider.dart`)
```dart
part of '<domain>_repo.dart';

class _UserProvider {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<Map<String, dynamic>> fetchProfile(String uid) async {
    try {
      final doc = await _firestore.collection(Collections.users).doc(uid).get();
      return doc.data() ?? <String, dynamic>{};
    } on FirebaseException catch (e, s) {
      throw FirebaseFault.fromFirebase(e, s);
    } catch (e, st) {
      if (e is Fault) rethrow;
      throw UnknownFault('Something went wrong!', st);
    }
  }

  static Future<void> update(String uid, Map<String, dynamic> fields) async {
    try {
      await _firestore.collection(Collections.users).doc(uid).set(fields, SetOptions(merge: true));
    } on FirebaseException catch (e, s) {
      throw FirebaseFault.fromFirebase(e, s);
    } catch (e, st) {
      if (e is Fault) rethrow;
      throw UnknownFault('Something went wrong!', st);
    }
  }
}
```

---

## 🧊 Feature Domain Models (`lib/features/<feature>/models/`)

Models represent domain entities and are placed under `lib/features/<feature>/models/` (or `lib/core/models/` for app-wide cross-feature entities). Models are built using **Freezed** (`freezed_annotation` + `json_serializable`) for immutability, pattern matching, type-safe serialization, and equality.

### Rules:
- Short file names (e.g., `user_model.dart`, `community.dart`, `event.dart`).
- Immutability via **Freezed** (`@freezed abstract class`).
- JSON serialization via `factory Foo.fromJson(Map<String, dynamic> json) => _$FooFromJson(json);`.
- Custom methods and getters require a private `const Foo._();` constructor.
- Firestore mapping via `factory Foo.fromFirestore(DocumentSnapshot doc)`.
- Run code-gen after changes: `dart run build_runner build --delete-conflicting-outputs`.

```dart
// lib/features/core/auth/models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
abstract class UserModel with _$UserModel {
  const UserModel._(); // Required for custom getters/methods

  const factory UserModel({
    required String uid,
    required String fullName,
    required String email,
    String? university,
    @Default(false) bool isVerified,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return UserModel.fromJson({
      ...data,
      'uid': doc.id,
    });
  }

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}
```
```

---

## ⚡ Business Logic & State (`lib/features/<feature>/viewmodel/`)

Every feature manages its business state under `lib/features/<feature>/viewmodel/`:
- `cubit.dart`
- `state.dart` (part file: `part 'state.dart';`)

### 1. Cubit (`cubit.dart`)
```dart
// lib/features/auth/viewmodel/cubit.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/features/auth/models/user.dart';
import 'package:beat_scroll/features/auth/repositories/auth_repo.dart';
import 'package:beat_scroll/services/fault/faults.dart';

part 'state.dart';

class AuthCubit extends Cubit<AuthState> {
  static AuthCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<AuthCubit>(context, listen: listen);

  AuthCubit() : super(AuthState.def());

  Future<void> fetchProfile(String uid) async {
    emit(state.copyWith(fetch: state.fetch.toLoading()));
    try {
      final raw = await AuthRepo.ins.fetchProfile(uid);
      final data = UserData.fromJson(raw);
      emit(state.copyWith(userData: data, fetch: state.fetch.toSuccess(data: data)));
    } on Fault catch (e) {
      emit(state.copyWith(fetch: state.fetch.toFailed(fault: e)));
    }
  }

  void reset() => emit(AuthState.def());
}
```

### 2. State (`state.dart`)
Uses `BlocState<T>` for each action, providing `.isLoading`, `.isSuccess`, `.isFailed`, `.errorMessage`:
```dart
// lib/features/auth/viewmodel/state.dart
part of 'cubit.dart';

@immutable
class AuthState extends Equatable {
  final BlocState<UserData> fetch;
  final BlocState<void> update;
  final UserData? userData;

  const AuthState({
    required this.fetch,
    required this.update,
    this.userData,
  });

  AuthState.def()
      : fetch = BlocState(),
        update = BlocState(),
        userData = null;

  AuthState copyWith({
    BlocState<UserData>? fetch,
    BlocState<void>? update,
    UserData? userData,
  }) {
    return AuthState(
      fetch: fetch ?? this.fetch,
      update: update ?? this.update,
      userData: userData ?? this.userData,
    );
  }

  @override
  List<Object?> get props => [fetch, update, userData];
}
```

---

## 🖥️ Screen Anatomy & Pure Composition (`lib/features/<feature>/views/<screen>/`)

The screen file (`<screen>.dart`) **must only import and compose widgets**. It does not hold raw styling, deep layout trees, or inline logic.

```
lib/features/communities/views/communities/
├── communities.dart      # Imports, part directives, CommunitiesScreen & _Body
├── _state.dart           # _ScreenState extends ChangeNotifier (local UI state)
├── widgets/
│   ├── _header.dart      # Part file: Top greeting & search
│   ├── _category_chips.dart # Part file: Categories selector
│   └── _community_card.dart # Part file: Community card tile
├── listeners/
│   └── _join.dart        # Part file: BlocConsumer for joining communities
└── static/
    └── _form_keys.dart   # (if form screen)
```

```dart
// lib/ui/screens/home/home.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/ui/widgets/core/screen/screen.dart';

part '_state.dart';
part 'widgets/_header.dart';
part 'widgets/_recent_events.dart';
part 'widgets/_feed_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (_) => _ScreenState(),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      child: SafeArea(
        child: ListView(
          padding: Space.h.t20,
          children: const [
            _Header(),
            Space.y.t24,
            _RecentEvents(),
            Space.y.t24,
            _FeedCard(),
          ],
        ),
      ),
    );
  }
}
```

---

## 🧱 The 3-Tier Widget Scope System ("What Widget Goes Where?")

To prevent confusion and maintain strict architectural consistency across single-screen and multi-screen features, all UI widgets follow this 3-tier hierarchy:

```
┌────────────────────────────────────────────────────────────────────────┐
│ Tier 3: App-Wide Shared Widgets (lib/shared/widgets/)                  │
│ - Design system primitives (AppButton, AppCard, AppShimmer)            │
│ - Completely domain-agnostic (no Community, Event, or User imports)    │
│ - Always prefixed with 'App'                                           │
└───────────────────────────────────▲────────────────────────────────────┘
                                    │ Used by
┌───────────────────────────────────┴────────────────────────────────────┐
│ Tier 2: Feature-Level Reusable Widgets (lib/features/<feat>/widgets/)  │
│ - Reused by 2+ screens in this feature (or exported to other features) │
│ - Knows domain models (e.g. CommunityCard, EventTile, MemberRow)       │
│ - Public classes, standalone Dart files (not part files)               │
└───────────────────────────────────▲────────────────────────────────────┘
                                    │ Composed in
┌───────────────────────────────────┴────────────────────────────────────┐
│ Tier 1: Screen-Private Widgets (lib/features/<feat>/views/<scr>/widgets)│
│ - Screen-ephemeral subtrees (≥5 widgets or ≥30 lines)                  │
│ - Private classes (_Header, _HeroSection, _StatsCard)                  │
│ - Tied to the screen via Dart 'part of <screen>.dart'                  │
└────────────────────────────────────────────────────────────────────────┘
```

### Decision Flowchart

```
I need to create or extract a widget:
│
├── Does it require domain entities (Community, Event, Internship)?
│   │
│   ├── NO → Tier 3: Global Design System (lib/shared/widgets/<category>/app_<name>.dart)
│   │        Must be prefixed with 'App' (e.g., AppIconButton, AppBadge).
│   │
│   └── YES → Is it reused across 2+ screens or exported across features (e.g., on Explore feed)?
│       │
│       ├── YES → Tier 2: Feature-Level Reusable (lib/features/core/<feat>/widgets/<name>.dart)
│       │         Public class (e.g., CommunityCard, EventRow).
│       │
│       └── NO  → Tier 1: Screen-Private Widget (lib/features/core/<feat>/views/<screen>/widgets/_<name>.dart)
│                 Private class with part of '<screen>.dart' (e.g., _HeroImage, _TypeToggle).
```

---

## 📜 Standardized Pagination Contract Architecture

All list-based feature domains (Communities, Events, Feed, Market, Chats) must implement the **Standardized Pagination Contract** using the unified immutable container `PaginatedList<T>`:

```
┌────────────────────────────────────────────────────────┐
│ UI Layer (_ScreenState & ListView.builder)             │
│ - ScrollController threshold: maxScroll - current ≤ 200│
│ - Dispatches Cubit.c(context).loadMore()               │
│ - Renders _ShimmerList skeleton on initial load        │
│ - Renders _PaginationFooter (loading spinner/end badge)│
└───────────────────────────┬────────────────────────────┘
                            │ Dispatches loadMore() / refresh()
                            ▼
┌────────────────────────────────────────────────────────┐
│ State / Cubit Layer (<Feature>Cubit & <Feature>State)  │
│ - Holds BlocState<PaginatedList<T>> & PaginatedList<T> │
│ - Invariant Guard: !hasMore || isLoadingMore || loading│
│ - Appends: state.items.withAppended(newItems, cursor)  │
│ - Non-destructive error handling: toFailedMore()       │
└───────────────────────────┬────────────────────────────┘
                            │ Calls FeatureRepo.ins.fetchPage()
                            ▼
┌────────────────────────────────────────────────────────┐
│ Repository Facade (<Feature>Repo.ins)                  │
│ - Signature: Future<PaginatedList<T>> fetchPage(...)   │
│ - AppPerformance.trace('feature_fetch_page')           │
│ - Records trace?.setMetric('item_count', result.length)│
└───────────────────────────┬────────────────────────────┘
                            │ Delegates
                            ▼
┌────────────────────────────────────────────────────────┐
│ Data Provider (_<Feature>Provider)                     │
│ - Firestore cursor query: .startAfterDocument(cursor)  │
│ - Evaluates: hasMore = rawDocs.length == limit         │
│ - Wraps exceptions in Fault subtypes                   │
└────────────────────────────────────────────────────────┘
```

For complete implementation code and state contracts, see **[docs/conventions/STATE_MANAGEMENT.md](../conventions/STATE_MANAGEMENT.md#5-standardized-pagination-contracts-paginatedlistt)**.


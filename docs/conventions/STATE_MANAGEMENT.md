# State Management — Beat Scroll

## Multi-Tier System, Strict Rules

Beat Scroll uses a **feature-first architecture** with a strict division of responsibility across three tiers of state management:
- **Feature-Internal State (`provider` / `ChangeNotifier`)**: Used internally within a feature/screen (`_ScreenState` or feature-scoped `ChangeNotifier` providers) for local UI, form, and feature-internal state.
- **Cross-Feature / Connecting Features State (`flutter_bloc` / `Cubit` & `Bloc`)**: Used for business/domain state that connects different features or is shared across features, registered at root in `lib/app.dart`.
- **Global Infrastructure Overlays (`flutter_riverpod`)**: Used for app-wide reactive infrastructure bridges such as `networkConnectivityProvider` (`lib/features/support/connectivity/`).

| | Feature-Internal State (`provider`) | Cross-Feature / Connecting Features (`flutter_bloc`) | Global Infrastructure Overlays (`flutter_riverpod`) |
|---|---|---|---|
| **Scope** | **Feature-internal / screen-internal** state | **Cross-feature / connecting features** business state | **Global / infrastructure** reactive overlays |
| **File** | `lib/features/{feature}/views/{screen}/_state.dart` (or feature-internal `ChangeNotifier`) | `lib/features/{feature}/viewmodel/cubit.dart` | `lib/features/support/...` / `lib/services/...` |
| **Tool** | `ChangeNotifier` (`provider`) | `Cubit<FeatureState>` / `Bloc` (`flutter_bloc`) | `NotifierProvider` / `Notifier` (`flutter_riverpod`) |
| **Handles** | Feature-internal state, form keys, text controllers, focus nodes, tab indexes | Shared domain state, cross-feature coordination, auth, session & multi-feature workflows | Connectivity overlays (`networkConnectivityProvider`), reactive service bridges |
| **Can call Firebase/HTTP?** | **No** (delegates to Cubits / Repos) | **No direct calls**; delegates to `FeatureRepo.ins` | Delegates to microservices (`ConnectivityService.ins`) |
| **Data Layer Target** | Dispatches actions to Cubit or feature repo facade | Interacts directly with `lib/features/{feature}/repositories/` | Listens to microservices / infrastructure streams |

> 🚫 **Zero GetX Rule**: GetX (`GetxController`, `Rx`, `Get.find`, `Get.put`, `Obx`, `GetMaterialApp`) is **strictly forbidden**. Use Riverpod for global/reactive state and BLoC for feature business logic.

---

## 1. Feature-Internal State (`provider` / `ChangeNotifier`)

Used for all feature-internal and screen-level transient state: form keys, focus nodes, text controllers, tab selection, filter chips, local UI state, and internal feature coordination via `ChangeNotifier`. For screen-scoped state, consolidate into `_state.dart` per screen.

> [!TIP]
> **When to omit `_ScreenState`:** If a screen has no local ephemeral UI state (e.g. no forms, focus nodes, controllers, or local tab/animation state), **omit `_state.dart` entirely**. Avoid empty pass-through `_ScreenState` classes that merely forward calls to a Cubit. Widgets can dispatch directly: `DomainCubit.c(context).doAction()`.


### Pattern

```dart
// lib/ui/screens/login/_state.dart
part of 'login.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final formKey = GlobalKey<FormBuilderState>();
  final passwordFocus = FocusNode();

  /// Action methods contain screen-level UI logic and delegate to Cubits
  void submit(BuildContext context) {
    final form = formKey.currentState;
    if (form == null || !form.saveAndValidate()) return;
    
    final values = form.value;
    UserCubit.c(context).login(values);
  }

  @override
  void dispose() {
    passwordFocus.dispose();
    super.dispose();
  }
}
```

### Accessing in Screen Widgets

The screen root initializes `ChangeNotifierProvider<_ScreenState>`:

```dart
// lib/ui/screens/login/login.dart
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (_) => _ScreenState(),
      child: const _Body(),
    );
  }
}
```

In any subwidget under `widgets/`:
```dart
// Read-only (call methods without rebuilding widget)
_ScreenState.s(context).submit(context);

// Reactive (rebuilds widget when notifyListeners() is called)
final screenState = _ScreenState.s(context, true);
```

---

## 2. Cross-Feature & Connecting Business Logic (`flutter_bloc` / `FeatureCubit`)

Handles business state that connects different features or is shared across features (authentication, user session, cross-feature workflows, and external API/Firestore coordination).

Cubits live in `lib/features/<feature>/viewmodel/` with short file names:
- `lib/features/<feature>/viewmodel/cubit.dart`
- `lib/features/<feature>/viewmodel/state.dart`

Register all app cubits in `MultiProvider` in `lib/app.dart` under the `// bloc-initiate-start` / `// bloc-initiate-end` comment anchors.

### `BlocState<T>` — The Unified Async State Wrapper

Every async action in a Cubit state is a `BlocState<T>` field on the cubit's flat state class (from `lib/configs/bloc/_state.dart`). **Hand-rolled sealed hierarchies are forbidden.**

```dart
// What BlocState<T> holds
BlocState<UserData>(
  action: BlocAction.loading,  // enum: def | init | preparing | loading | success | failed | cancelled
  data: null,                  // T? — success payload
  fault: null,                 // Fault? — error payload
  meta: null,                  // dynamic — optional extra context
)
```

**Transition methods** (return a new immutable `BlocState<T>`):
```dart
state.login.toLoading()
state.login.toSuccess(data: user)
state.login.toFailed(fault: fault)
state.login.toCancelled()
state.login.toDefault()
```

**Boolean getters** (from `BlocActionMixin`):
```dart
state.login.isLoading
state.login.isSuccess
state.login.isFailed
state.login.isDefault
state.login.hasError
state.login.errorMessage
```

### Cubit State Class Pattern

```dart
// lib/features/auth/viewmodel/state.dart
part of 'cubit.dart';

@immutable
class AuthState extends Equatable {
  final BlocState<UserData> login;
  final BlocState<UserData> register;
  final BlocState<void> logout;

  // Domain data hoisted to top level
  final UserData? userData;

  const AuthState({
    required this.login,
    required this.register,
    required this.logout,
    this.userData,
  });

  AuthState.def()
      : login = BlocState(),
        register = BlocState(),
        logout = BlocState(),
        userData = null;

  AuthState copyWith({
    BlocState<UserData>? login,
    BlocState<UserData>? register,
    BlocState<void>? logout,
    UserData? userData,
  }) {
    return AuthState(
      login: login ?? this.login,
      register: register ?? this.register,
      logout: logout ?? this.logout,
      userData: userData ?? this.userData,
    );
  }

  @override
  List<Object?> get props => [login, register, logout, userData];
}
```

### Cubit Class Pattern

```dart
// lib/features/auth/viewmodel/cubit.dart
part 'state.dart';

class AuthCubit extends Cubit<AuthState> {
  static AuthCubit c(BuildContext context, [bool listen = false]) =>
      BlocProvider.of<AuthCubit>(context, listen: listen);

  AuthCubit() : super(AuthState.def());

  Future<void> login(Map<String, dynamic> values) async {
    emit(state.copyWith(login: state.login.toLoading()));
    try {
      final user = await AuthRepo.ins.login(values);
      final raw = await AuthRepo.ins.fetchProfile(user.uid);
      final data = UserData.fromJson(raw);
      emit(state.copyWith(
        userData: data,
        login: state.login.toSuccess(data: data),
      ));
    } on Fault catch (e) {
      emit(state.copyWith(login: state.login.toFailed(fault: e)));
    }
  }

  void reset() => emit(AuthState.def());
}
```

### Accessing Cubits
```dart
// Read-only — dispatch actions without rebuilding
AuthCubit.c(context).login(values);

// Reactive — rebuilds widget when state changes
final authState = AuthCubit.c(context, true).state;
```

---

## 3. Repositories — 4-File Feature Architecture

Every repository lives in `lib/features/<feature>/repositories/` and is composed of 4 files linked via `part` directives:

1. `<feature>_repo.dart`: Public singleton facade (`static FeatureRepo get ins => _instance`, `@visibleForTesting static set ins`).
2. `<feature>_data_provider.dart`: `part of '<feature>_repo.dart';`, private `_<Feature>Provider` holding raw external calls and wrapping all exceptions in `Fault`.
3. `<feature>_parser.dart`: `part of '<feature>_repo.dart';`, private `_<Feature>Parser` holding pure mappings.
4. `<feature>_mocks.dart`: `part of '<feature>_repo.dart';`, private `_<Feature>Mocks` providing fixture data for testing/offline dev.

---

## 4. Listeners — Reacting to Cubit State in UI

Listeners live in `lib/ui/screens/{screen}/listeners/_{action}.dart` as part files of the screen.

### BlocConsumer (Full-Screen Loader + Side Effects)
```dart
// lib/ui/screens/login/listeners/_login.dart
part of '../login.dart';

class _LoginListener extends StatelessWidget {
  const _LoginListener();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserCubit, UserState>(
      listenWhen: (a, b) => a.login != b.login,
      listener: (context, state) {
        if (state.login.isFailed) {
          UIFlash.error(context, state.login.errorMessage);
        }
        if (state.login.isSuccess) {
          AppRoutes.home.pushReplace(context);
        }
      },
      builder: (context, state) {
        return FullScreenLoader(
          loading: state.login.isLoading,
          title: 'Signing In...',
        );
      },
    );
  }
}
```

Attach listeners to the screen via `overlayBuilders` on `Screen`:
```dart
Screen(
  overlayBuilders: const [_LoginListener()],
  child: ...,
)
```

---

## 5. Standardized Pagination Contracts (`PaginatedList<T>`)

To prevent inconsistent scroll thresholds, duplicate network queries, and ad-hoc records across features (Communities, Events, Feed, Market, Chats), Beat Scroll enforces a single **Pagination Contract** from the database to the UI.

### 1. The Core Pagination Container (`PaginatedList<T>`)

Located in `lib/configs/bloc/_paginated_list.dart` (exported via `lib/configs/configs.dart`):

```dart
class PaginatedList<T> extends Equatable {
  final List<T> items;
  final bool hasMore;
  final DocumentSnapshot? cursor;
  final bool isLoadingMore;
  final int? totalCount;

  const PaginatedList({
    this.items = const [],
    this.hasMore = true,
    this.cursor,
    this.isLoadingMore = false,
    this.totalCount,
  });

  const PaginatedList.def()
      : items = const [],
        hasMore = true,
        cursor = null,
        isLoadingMore = false,
        totalCount = null;

  bool get isEmpty => items.isEmpty;
  bool get isNotEmpty => items.isNotEmpty;
  int get length => items.length;

  PaginatedList<T> copyWith({
    List<T>? items,
    bool? hasMore,
    DocumentSnapshot? cursor,
    bool? isLoadingMore,
    int? totalCount,
  }) {
    return PaginatedList<T>(
      items: items ?? this.items,
      hasMore: hasMore ?? this.hasMore,
      cursor: cursor ?? this.cursor,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  /// Appends newly fetched page items while maintaining immutability.
  PaginatedList<T> withAppended({
    required List<T> newItems,
    DocumentSnapshot? nextCursor,
    required bool hasMore,
  }) {
    return copyWith(
      items: [...items, ...newItems],
      cursor: nextCursor,
      hasMore: hasMore,
      isLoadingMore: false,
    );
  }

  PaginatedList<T> toLoadingMore() => copyWith(isLoadingMore: true);
  PaginatedList<T> toFailedMore() => copyWith(isLoadingMore: false);

  @override
  List<Object?> get props => [items, hasMore, cursor, isLoadingMore, totalCount];
}
```

### 2. Repository & Provider Contract

Repository pagination methods must return `Future<PaginatedList<T>>` and be instrumented with `AppPerformance.trace`:

```dart
// lib/features/<feature>/repositories/<feature>_repo.dart
Future<PaginatedList<CommunityModel>> fetchCommunitiesPage({
  int limit = 20,
  DocumentSnapshot? cursor,
  String? category,
  CommunityType? type,
}) =>
    AppPerformance.trace<PaginatedList<CommunityModel>>(
      name: 'communities_fetch_page',
      attributes: {
        'category': ?category,
        'type': ?type?.value,
      },
      action: (trace) async {
        final result = await _CommunitiesProvider.fetchPage(
          limit: limit,
          cursor: cursor,
          category: category,
          type: type,
        );
        trace?.setMetric('item_count', result.items.length);
        return result;
      },
    );
```

### 3. Cubit & State Contract

In `<feature>/viewmodel/state.dart`:
```dart
@immutable
class CommunitiesState extends Equatable {
  final BlocState<PaginatedList<CommunityModel>> fetchCommunities;
  final PaginatedList<CommunityModel> communities;
  // feature filters...
}
```

In `<feature>/viewmodel/cubit.dart`:
```dart
/// Initial load or Pull-to-Refresh
Future<void> loadCommunities({bool refresh = false}) async {
  if (refresh || state.communities.isEmpty) {
    emit(state.copyWith(
      fetchCommunities: state.fetchCommunities.toLoading(),
    ));
  }

  try {
    final page = await CommunitiesRepo.ins.fetchCommunitiesPage(
      limit: 20,
      cursor: refresh ? null : state.communities.cursor,
      category: state.selectedCategory,
      type: state.selectedType,
    );
    if (isClosed) return;

    emit(state.copyWith(
      fetchCommunities: state.fetchCommunities.toSuccess(data: page),
      communities: page,
    ));
  } catch (e, st) {
    if (isClosed) return;
    final fault = e is Fault ? e : Fault.fromObjectAndStackTrace(e, st);
    emit(state.copyWith(
      fetchCommunities: state.fetchCommunities.toFailed(fault: fault),
    ));
  }
}

/// Infinite Scroll Trigger
Future<void> loadMoreCommunities() async {
  // Invariant Guard: Prevent concurrent fetches or fetching when exhausted
  if (!state.communities.hasMore ||
      state.communities.isLoadingMore ||
      state.fetchCommunities.isLoading) {
    return;
  }

  emit(state.copyWith(
    communities: state.communities.toLoadingMore(),
  ));

  try {
    final page = await CommunitiesRepo.ins.fetchCommunitiesPage(
      limit: 20,
      cursor: state.communities.cursor,
      category: state.selectedCategory,
      type: state.selectedType,
    );
    if (isClosed) return;

    emit(state.copyWith(
      communities: state.communities.withAppended(
        newItems: page.items,
        nextCursor: page.cursor,
        hasMore: page.hasMore,
      ),
    ));
  } catch (e) {
    if (isClosed) return;
    // Graceful degradation: preserve existing items, toggle off loadingMore
    emit(state.copyWith(
      communities: state.communities.toFailedMore(),
    ));
  }
}
```

### 4. Screen Controller Contract (`_state.dart`)

The screen-internal `_ScreenState` manages the `ScrollController` with a standardized 200px bottom threshold:

```dart
// lib/features/<feature>/views/<screen>/_state.dart
part of 'communities.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final scrollController = ScrollController();

  void setupScroll(BuildContext context) {
    scrollController.addListener(() => _onScroll(context));
  }

  void _onScroll(BuildContext context) {
    if (!scrollController.hasClients) return;
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;
    
    // Standard threshold: 200px before bottom
    if (maxScroll - currentScroll <= 200) {
      CommunitiesCubit.c(context).loadMoreCommunities();
    }
  }

  Future<void> onRefresh(BuildContext context) async {
    await CommunitiesCubit.c(context).loadCommunities(refresh: true);
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
```

### 5. UI Presentation & Footer Contract

1. **Skeleton First**: When `fetchCommunities.isLoading && communities.isEmpty`, render `_ShimmerList()`.
2. **Pull-to-Refresh**: Wrap the list in `RefreshIndicator(onRefresh: () => state.onRefresh(context))`.
3. **Smooth Cascade**: Apply `.withBottomAnimation()` for subtle staggered item entrance.
4. **Bottom Pagination Footer**: The `ListView.builder` itemCount is `communities.length + (communities.hasMore ? 1 : 0)`:
   - When reaching footer index: render a subtle spinner/shimmer tile while `isLoadingMore` is true.
   - When `!hasMore && isNotEmpty`: optionally render a discreet "You've reached the end" indicator.

---

## 6. Anti-Patterns to Avoid

```dart
// ❌ Using GetX controllers, Rx, Obx, or Get.find
class MyController extends GetxController { // FORBIDDEN
  final isOnline = false.obs;
}
Get.put(MyController()); // FORBIDDEN
final c = Get.find<MyController>(); // FORBIDDEN
Obx(() => Text('${c.isOnline.value}')); // FORBIDDEN

// ✅ Use Riverpod for global/infrastructure reactive state
final myProvider = NotifierProvider<MyNotifier, MyState>(MyNotifier.new); // CORRECT
// Inside ConsumerWidget:
final state = ref.watch(myProvider); // CORRECT

// ❌ _ScreenState calling Firebase directly
class _HomeState extends ChangeNotifier {
  Future<void> fetch() async {
    final snap = await FirebaseFirestore.instance.collection('x').get(); // FORBIDDEN
  }
}

// ✅ Delegate to Cubit
class _HomeState extends ChangeNotifier {
  void fetch(BuildContext context) {
    ContentCubit.c(context).fetch(); // CORRECT
  }
}

// ❌ Function returning widget
Widget _buildHeader() => Container(); // FORBIDDEN

// ✅ Private widget class
class _Header extends StatelessWidget { // CORRECT
  @override
  Widget build(BuildContext context) => Container();
}

// ❌ Hand-rolled sealed state class hierarchy
class UserLoading extends UserState {}
class UserLoaded extends UserState { final UserData data; ... } // FORBIDDEN

// ✅ Flat state class with BlocState<T> fields
final BlocState<UserData> login; // CORRECT

// ❌ Deep nested layout tree inside <screen>.dart
class _Body extends StatelessWidget {
  Widget build(BuildContext context) {
    return Column(children: [ /* 200 lines of buttons, forms, containers */ ]); // FORBIDDEN
  }
}

// ✅ Pure composition inside <screen>.dart
class _Body extends StatelessWidget {
  Widget build(BuildContext context) {
    return Column(children: const [_Header(), _FormSection(), _Footer()]); // CORRECT
  }
}

// ❌ Importing via barrel files
import 'package:beat_scroll/features/core/communities/models/models.dart'; // FORBIDDEN

// ✅ Direct source import
import 'package:beat_scroll/features/core/communities/models/community.dart'; // CORRECT

// ❌ Backward compatibility shim
@deprecated
Future<void> oldFetch() => fetch(); // FORBIDDEN

// ✅ Update call sites directly and keep APIs canonical
Future<void> fetch() async { ... } // CORRECT
```


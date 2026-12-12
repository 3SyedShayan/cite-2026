# Screen Structure — Beat Scroll

> Follow the folder layout and part-file wiring below when creating new screens.

---

## Choosing the Right Structure

```
Does the screen have ephemeral UI state (text input, forms, focus nodes, tab controllers)?
  YES → Include _state.dart (_ScreenState extends ChangeNotifier)
  NO  → Omit _state.dart (dispatch directly to FeatureCubit.c(context) from widgets)

Does the screen have text input / form fields?
  YES → With Forms (add static/_form_keys.dart, _form_data.dart)
  NO  → Without Forms

Does the screen need full-screen loading overlay, toast alerts, or cubit side effects?
  YES → Add listeners/ (part files: _submit.dart, etc.)

Is the screen small (< 100–120 lines) with only 1–2 private subwidgets?
  YES → Keep private classes directly in <screen_name>.dart (prevents file sprawl)
  NO  → Decompose subwidgets into widgets/_<widget>.dart
```

---

## Standard Screen Directory & Multi-Screen Features

A feature module (`lib/features/core/<feature_name>/` or `lib/features/support/<feature_name>/`) can contain **multiple screens** (e.g. hub directory, detail view, full catalog, creation form):

```
lib/features/<feature_name>/
├── views/
│   ├── <screen_name_1>/        # e.g., communities (Main hub/directory)
│   │   ├── <screen_name_1>.dart # Entry: imports, part declarations, pure composition
│   │   ├── _state.dart          # _ScreenState extends ChangeNotifier (ephemeral UI state)
│   │   ├── static/              # (only if form screen: _form_keys.dart, _form_data.dart)
│   │   ├── listeners/           # (only if cubit side-effects needed: _{action}.dart)
│   │   └── widgets/             # Private widget classes (part files: _header.dart, _filter.dart)
│   │
│   ├── <screen_name_2>/        # e.g., community_detail (Detail screen)
│   │   ├── <screen_name_2>.dart
│   │   ├── _state.dart
│   │   └── widgets/             # (_hero_image.dart, _stats_card.dart)
│   │
│   └── <screen_name_3>/        # e.g., all_communities (Full catalog/search)
│       ├── <screen_name_3>.dart
│       ├── _state.dart
│       └── widgets/
│
└── widgets/                     # ⭐️ FEATURE-SHARED WIDGETS
    ├── <feature>_card.dart      # Reusable domain widget across 2+ screens (e.g. CommunityCard)
    └── <feature>_tile.dart      # Public class with own imports (not a part file)
```

All files inside `<screen_name>/widgets/` are `part of '<screen_name>.dart'`.
Widgets placed in `<feature_name>/widgets/` are **feature-level shared widgets** (public classes, standalone imports).

---

## 🛑 Invariant: Pure Screen Composition

The main screen file (`<screen_name>.dart`) is strictly a **layout composition coordinator**. It contains:
- Library imports and optional `part` file declarations.
- The root `StatelessWidget` (wrapping with `ChangeNotifierProvider<_ScreenState>` only if `_ScreenState` is needed).
- The `_Body` widget, which arranges high-level child widgets (`_Header`, `_ContentCard`, `_Footer`, etc.).

**Strict Rules:**
1. **No Deep Inlined Widget Trees:** Do not nest dozens of rows, columns, containers, or buttons in `<screen_name>.dart`.
2. **Private Classes Only:** Never return widgets from helper functions (`Widget _buildHeader() => ...` is forbidden). Always create a private class (`class _Header extends StatelessWidget`).
3. **Pragmatic Extraction:** For complex or multi-tab screens, extract subwidgets into `widgets/_<widget_name>.dart`. For small screens (< 100–120 lines total), private classes can live directly in `<screen_name>.dart` to avoid unnecessary file bloat.
4. **No Direct Business Logic:** The screen never calls Firebase, repos, or makes asynchronous network calls directly. User actions are delegated to `_ScreenState.s(context)` (if forms/ephemeral state) or directly to `DomainCubit.c(context)`.

---

## 1. Without Forms

```dart
// home.dart
import 'package:flutter/material.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:provider/provider.dart';
import 'package:beat_scroll/ui/widgets/core/screen/screen.dart';

part '_state.dart';
part 'widgets/_header.dart';
part 'widgets/_content_card.dart';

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
      keyboardHandler: false,
      child: SafeArea(
        child: ListView(
          padding: Space.h.t20,
          children: const [
            _Header(),
            Space.y.t24,
            _ContentCard(),
          ],
        ),
      ),
    );
  }
}
```

```dart
// _state.dart
part of 'home.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  // local UI state here
}
```

---

## 2. With Forms

```dart
// login.dart
part '_state.dart';
part 'static/_form_keys.dart';
part 'static/_form_data.dart';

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

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);

    return Screen(
      formKey: screenState.formKey,
      initialFormValue: _FormData.initialValues(),
      keyboardHandler: true,    // always true on form screens
      child: SafeArea(child: /* fields */),
    );
  }
}
```

```dart
// static/_form_keys.dart
part of '../login.dart';

class _FormKeys {
  static const email    = 'email';
  static const password = 'password';
}
```

```dart
// static/_form_data.dart
part of '../login.dart';

class _FormData {
  static Map<String, dynamic> initialValues() {
    if (!kDebugMode) return {};
    return {
      _FormKeys.email:    'test@example.com',
      _FormKeys.password: 'Password123!',
    };
  }
}
```

```dart
// _state.dart (form screen)
part of 'login.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  final formKey = GlobalKey<FormBuilderState>();

  void onSubmit(BuildContext context) {
    final form = formKey.currentState!;
    if (!form.saveAndValidate()) return;
    context.dismissKeyboard();
    // UserCubit.c(context).login(form.value[_FormKeys.email], form.value[_FormKeys.password]);
  }
}
```

See `/building-forms` skill for the full form widget API.

---

## 3. Listeners and Consumers

### BlocConsumer (loading overlay + react to result)

Use when the action has a loading state the screen should display.

Create `listeners/_<action>.dart` as a part file of the screen:

```dart
part of '../login.dart';

class _LoginListener extends StatelessWidget {
  const _LoginListener();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserCubit, UserState>(
      listenWhen: (a, b) => a.login != b.login,
      listener: (_, state) {
        if (state.login.isFailed) {
          UIFlash.error(context, state.login.fault?.message ?? 'Failed');
        }
        if (state.login.isSuccess) {
          AppRoutes.home.pushReplace(context);
        }
      },
      builder: (context, state) {
        return FullScreenLoader(loading: state.login.isLoading);
      },
    );
  }
}
```

Attach in the main screen file:

```dart
part 'listeners/_login.dart';

// In _Body.build:
Screen(
  overlayBuilders: const [_LoginListener()],
  ...
)
```

### BlocListener (react only, no loading UI)

Create `listeners/_<action>.dart` with a `BlocListener`:

---

## 4. Private Widgets & Screen Decomposition

Extract private subwidgets into `widgets/_<name>.dart` as part files of the screen:

Rules:
- All screen-specific subwidgets are **private** (`class _Header extends StatelessWidget`).
- Never extract to function widgets (`Widget _buildHeader()`) — always named classes.
- Use `part of '../<screen_name>.dart'` (or `part of '<screen_name>.dart'` if adjacent).
- **Complex Screen Decomposition:** If a screen has multiple tabs, views, or logical sections (e.g., `WidgetShowcaseScreen`), break each distinct function/tab/section into its own dedicated private widget file under `widgets/` (e.g., `_playground_tab.dart`, `_badge_section.dart`, `_forms_section.dart`, `_dummy_screen_content.dart`, `_dummy_screen_skeleton.dart`). The main file remains a pure composition coordinator of 100–150 lines.

---

## Screen Widget API

All screens use `Screen` (not raw `Scaffold`) from `lib/ui/widgets/core/screen/screen.dart`:

```dart
Screen(
  formKey: screenState.formKey,               // pass for form screens
  initialFormValue: _FormData.initialValues(),
  keyboardHandler: true,                      // true on ALL form screens
  overlayBuilders: const [                    // ALL listeners/consumers
    _LoginListener(),
  ],
  belowBuilders: const [...],                 // behind the content stack
  appBar: /* optional PreferredSizeWidget */,
  floatingActionButton: /* optional */,
  child: /* your screen body */,
)
```

---

## Adding a Screen to the Router

After generating:

1. **Add route constant** in `lib/router/routes.dart`:
```dart
static const myScreen = '/my-screen';
```

2. **Register route** in `lib/router/router.dart`:
```dart
// Static route (simple push)
AppRoutes.myScreen: (_) => const MyScreen(),

// Or FadeRoute (for main nav screens)
case AppRoutes.myScreen:
  return FadeRoute(child: const MyScreen(), settings: settings);
```

3. **Register cubit** (if new) in `lib/app.dart` under `// bloc-initiate-start`:
```dart
BlocProvider(create: (_) => MyCubit()),
```

---

## Common Pitfalls

| Mistake | Fix |
|---|---|
| Bypassing the standard folder layout | Follow `views/<screen>/` + `part` files |
| Inline field name strings (`'email'`) | Move to `_FormKeys.email` |
| Firebase/HTTP in `_ScreenState` | Move to a Cubit |
| Missing `keyboardHandler: true` on form screens | Always set it |
| Using raw `Scaffold` | Use `Screen` from `lib/shared/widgets/core/screen/` |
| Loading state in a `BlocListener` | Switch to `BlocConsumer` with `FullScreenLoader` |
| Not calling `App.init(context)` at top of build | Always call it first |
| Using or creating barrel files for imports | Always import the concrete source file directly |
| Writing backward compatibility shims or `@deprecated` wrappers | Migrate call sites directly and keep screen/widget code canonical |


# Dart Code Conventions — Beat Scroll

Follow these rules for every file you touch.

---

## Widgets

### Private Widget Classes — Always, No Exceptions

Never return a widget from a function. Always create a private class:

```dart
// WRONG
Widget _buildHeader() => Text('Hello');

// CORRECT
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => Text('Hello');
}
```

### File Organization

Split large screens into subwidget files within the feature view:

```
lib/features/auth/views/
  login_screen.dart     — assembles main view; connects to controller
  widgets/
    _body.dart          — class _Body extends StatelessWidget
    _header.dart        — class _Header extends StatelessWidget
```

### Widget Extraction Threshold & The 3-Tier Hierarchy

The "always a private class" rule above governs HOW to extract, not WHEN. **Don't extract widgets that aren't worth extracting** — a single Row or a one-line Container should be inlined in its parent.

Extract a widget according to the **3-Tier Hierarchy**:

1. **Tier 1 — Screen-Private Widget** (`views/<screen>/widgets/_<name>.dart`):
   - Extract if subtree has **≥5 child widgets** (counting every node), OR
   - Subtree is **≥30 lines** of build code, OR
   - Represents a distinct logical section or tab (e.g. `_forms_section.dart`, `_badge_section.dart`).
   - Defined as a private class with `part of '<screen>.dart'`.

2. **Tier 2 — Feature-Level Shared Widget** (`features/<feature>/widgets/<name>.dart`):
   - When a widget is reused across **≥2 screens within the same feature** (or exported to another feature's view like Explore), and depends on domain models (e.g., `CommunityCard`, `EventTile`, `MemberRow`).
   - Defined as a public class with its own standalone file and imports (not a part file).

3. **Tier 3 — App-Wide Design System Widget** (`lib/shared/widgets/<category>/`):
   - When a widget is generic across the entire application and has **zero domain knowledge** (knows nothing about `Community`, `Event`, or `Internship`).
   - Must use the **`App` prefix** (`AppButton`, `AppBadge`, `AppFormTextInput`, `AppShimmer`).

---

## Motion, Shimmer & Animation Invariants

Follow these rules to maintain a tasteful, fluid, and non-intrusive UI experience:

1. **Skeleton Loading First (`AppShimmer`)**:
   - Every asynchronous loading screen or widget must render an `AppShimmer` skeleton approximating the destination content.
   - Do not display blank white/empty screens or solitary spinner wheels for primary screen loading.

2. **Decent & Tasteful Motion (Never Overused)**:
   - Keep motion purposeful (guiding focus, spatial continuity, feedback). Never animate decorative elements randomly.
   - Keep displacement offsets small (10–20px); avoid long flying or bouncing effects on feed cards.
   - Never stack multiple competing animations on the same widget.

3. **Duration Tokens from `AppProps`**:
   - Zero raw milliseconds in animation definitions. Always use:
     - `AppProps.quick` (100ms) — micro-interactions, selection changes.
     - `AppProps.fast` (200ms) — icons, badge toggles, expand/collapse trays.
     - `AppProps.medium` (300ms) — state transitions, feed card cascades.
     - `AppProps.normal` (500ms) — modal dialogues and sheet entrances.

4. **Smooth State Transitions (`AnimatedSwitcher`)**:
   - When switching from `AppShimmer` skeleton to loaded content (or empty to populated), wrap the transition in `AnimatedSwitcher(duration: AppProps.medium)` with distinct `ValueKey`s on the children to prevent abrupt layout jumping.

5. **List & Feed Card Entrance (`.withBottomAnimation()`)**:
   - In scrollable feeds and card lists, chain `.withBottomAnimation()` to provide subtle, auto-staggered (+100ms) entry.

6. **Fluent Animation Extensions**:
   - Prefer fluent chained extensions (`.withBottomAnimation()`, `.withEntranceFader()`, `.withScaleAnimation()`, `.withRippleEffect()`, `.withShimmer()`, `.withLinearProgress()`, `.withAnimatedOpacity()`, `.withAnimatedSize()`) over deeply nested widget wrappers.



## File Size Limits

| File type | Max lines | Action if exceeded |
|---|---|---|
| UI / screen files | 200–250 | Split into `part` files or extract private widget classes |
| Functions / methods | 30–50 | Refactor into smaller helpers or private methods |

Use `part` / `part of` to split large files while keeping them in the same compile unit.

---

## Dart Style

### Always Use

```dart
// Trailing commas (enables auto-formatting)
MyWidget(
  child: Text('hello'),
)

// Arrow syntax for simple single-expression functions
String get label => 'Hello';

// const wherever possible
const SizedBox(height: 16)
const Text('Static text')

// Getters instead of no-param methods that return values
String get formattedDate => ...   // correct
String formattedDate() => ...     // avoid
```

### Dot Shorthands for Enums and Static Members

Use leading-dot shorthand (`.value`) when the type is inferred from context:

```dart
AppButton(
  style: .primary,
  size: .medium,
  state: isExpired ? .disabled : .def,
)
```

**Rules:**
- Works when the expected type is unambiguous from the parameter or variable declaration
- Works in ternary expressions: `condition ? .valueA : .valueB`
- Works in equality comparisons on the right-hand side: `style == .primary` ✓
- Does NOT work as a standalone expression statement

**Beat Scroll enums to always use shorthands for:**

| Enum | Values |
|---|---|
| `AppButtonStyle` | `.primary` `.secondary` `.creamy` |
| `AppButtonSize` | `.small` `.medium` `.large` |
| `AppButtonState` | `.def` `.disabled` `.pressed` |
| `AppButtonRadius` | `.normal` `.round` |
| `AppFormState` | `.def` `.focused` `.disabled` |
| `BlocAction` | `.def` `.loading` `.success` `.failed` `.cancelled` |

### Never Use

```dart
// Deprecated color API
color.withOpacity(0.5)   // WRONG — deprecated

// Use instead:
color.withValues(alpha: 0.5)   // correct
```

```dart
// Barrel files / Aggregator exports
export 'user.dart';      // WRONG — barrel files are strictly forbidden
export 'event.dart';

// Use instead:
// Import the exact source file directly at each call site:
import 'package:beat_scroll/features/core/auth/models/user.dart'; // correct
```

```dart
// Backward compatibility shims / deprecated wrappers
@deprecated
void oldMethod() => newMethod(); // WRONG — no backward compatibility shims

// Use instead:
// Refactor all callers directly to the new API and remove the legacy code.
```

---

## Imports & Modularity: Zero Barrel Files

Beat Scroll strictly prohibits **barrel files** (`index.dart`, `models.dart`, `<feature>.dart` re-exporting internal files with `export '...'`).

### Rules:
1. **Direct Imports Only**: Every file must import only the exact file declaring the symbols it requires.
2. **No Aggregator Files**: Never create `index.dart` or `<folder>.dart` files whose sole purpose is to re-export other files.
3. **No Re-exporting External Packages**: Do not re-export external packages or third-party dependencies through barrel files.
4. **Why Barrel Files are Forbidden**:
   - They obscure the true dependency graph of the codebase.
   - They increase the risk of cyclic dependencies.
   - They slow down static analysis and incremental compilation.
   - They pollute autocomplete and can accidentally leak private or domain-specific APIs across unrelated modules.

```dart
// WRONG — importing via a barrel file
import 'package:beat_scroll/features/core/communities/models/models.dart';

// CORRECT — importing directly from the source file
import 'package:beat_scroll/features/core/communities/models/community.dart';
```

---

## Code Evolution: Zero Backward Compatibility

Beat Scroll does not maintain **backward compatibility layers**, legacy wrappers, deprecated fallbacks, or migration shims.

### Rules:
1. **No Deprecation Wrappers**: When renaming or updating a method, class, parameter, or property, **never** leave behind a `@deprecated` wrapper or forwarding shim.
2. **Atomic Upgrades**: Update all callers across the codebase directly in the same change or PR, and delete obsolete code immediately.
3. **Canonical Modern APIs**: Always use the current, canonical Flutter and Dart APIs (e.g. `color.withValues(alpha:)`, switch expressions, dot shorthands). Never keep older code paths "for backward compatibility".
4. **Clean Domain & Database Contracts**: If a Firestore model or schema changes, update the parser and model cleanly without adding multi-era schema fallbacks unless specifically required for active live data migration.
5. **Why Backward Compatibility is Forbidden**:
   - Maintaining compatibility shims adds unnecessary boilerplate and dead code.
   - It obscures the single source of truth and fragments coding conventions across features.
   - It creates tech debt that slows down development and testing.

---

## State Management

- Use **BLoC/Cubit** (`flutter_bloc`) for domain features and business logic
- Use **Riverpod** (`flutter_riverpod`) for global/infrastructure services, overlays, and reactive singletons
- **GetX is strictly forbidden** across the codebase (no `GetxController`, `Rx`, `Get.find`, `Get.put`, or `Obx`)
- Never use `setState` for API calls or asynchronous operations
- UI widgets are pure view: they read cubit or provider state and dispatch actions, nothing else
- Never put API calls, Firebase calls, or formatting logic in a widget's `build()` method

```dart
// WRONG — Firebase in build
@override
Widget build(BuildContext context) {
  final snap = await FirebaseFirestore.instance.collection('x').get(); // NO
  return Text(snap.docs.first.id);
}

// CORRECT — cubit handles it, widget just reads state
@override
Widget build(BuildContext context) {
  return BlocBuilder<MyCubit, MyState>(
    builder: (context, state) => Text(state.someField.data?.label ?? ''),
  );
}
```

---

## Forms

- Use `flutter_form_builder` for all form handling — no custom form state
- Keep field name strings in `static/_form_keys.dart` — never inline strings
- Always use `Screen(keyboardHandler: true)` on form screens
- Call `form.saveAndValidate()` before reading `form.value`
- Call `context.dismissKeyboard()` before dispatching to cubit

---

## Async / Error Handling

### Every async cubit method must be wrapped in try/catch

```dart
// WRONG
Future<void> login(String email, String password) async {
  final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(...);
  emit(state.copyWith(login: state.login.toSuccess(data: cred.user)));
}

// CORRECT
Future<void> login(String email, String password) async {
  emit(state.copyWith(login: state.login.toLoading()));
  try {
    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(...);
    emit(state.copyWith(login: state.login.toSuccess(data: cred.user)));
  } on FirebaseAuthException catch (e, st) {
    emit(state.copyWith(login: state.login.toFailed(
      fault: FirebaseAuthFault.fromFirebaseAuthException(e, st),
    )));
  } catch (e, st) {
    if (e is Fault) {
      emit(state.copyWith(login: state.login.toFailed(fault: e)));
    } else {
      emit(state.copyWith(login: state.login.toFailed(
        fault: Fault.fromObjectAndStackTrace(e, st),
      )));
    }
  }
}
```

### Always throw typed Fault subclasses — never raw exceptions

| Situation | Fault to throw |
|---|---|
| `FirebaseAuthException` | `FirebaseAuthFault.fromFirebaseAuthException(e, st)` |
| `FirebaseException` | `FirebaseFault.fromFirebase(e, st)` |
| `DioException` (HTTP) | `HttpFault.fromDioException(e, st)` |
| Unknown / catch-all | `Fault.fromObjectAndStackTrace(object, st)` |
| Custom domain error | `CustomFault(faultInfo, st)` |

The `if (e is Fault) rethrow;` / re-emit guard prevents double-wrapping a `Fault` that propagated from a nested call.

### Never fire-and-forget in cubits

```dart
// WRONG — exception is swallowed
repository.doSomething();

// CORRECT
await repository.doSomething();
```

---

## Logging

Never use `print()`. Use the `.appLog()` extension:

```dart
'Something happened'.appLog(level: AppLogLevel.info, tag: 'MyTag');
someError.appLog(level: AppLogLevel.error, tag: 'CubitName');
```

---

## Documentation Comments

Use `///` only for non-obvious "why" — not "what":

```dart
// WRONG — narrates the obvious
/// Builds the widget tree
@override
Widget build(BuildContext context) { ... }

// CORRECT — explains a non-obvious constraint
/// Noto Nastaliq Urdu must be loaded before rendering Arabic-script text
Widget _buildUrduText(String text) { ... }
```

---

## Iteration in the Widget Tree — `.map()`, never `for`

Never build a list of widgets with a `for` loop (`for (...) ...[]`). Always
map over the collection. This is non-negotiable, including for fixed-count
loops.

```dart
// WRONG
Row(
  children: [
    for (int i = 0; i < actions.length; i++) ...[
      if (i > 0) const _Divider(),
      Expanded(child: _ActionButton(action: actions[i])),
    ],
  ],
)

// CORRECT — simple map
Column(children: items.map((item) => _ItemTile(item: item)).toList())

// CORRECT — need the index and/or separators between items
Row(
  children: actions
      .asMap()
      .entries
      .expand((e) => [
            if (e.key > 0) const _Divider(),
            Expanded(child: _ActionButton(action: e.value)),
          ])
      .toList(),
)
```

## Lists

Use `ListView.builder` for any list that could exceed ~5 items:

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => _ItemTile(item: items[index]),
)
```

---

## Equatable

All BLoC states must implement `Equatable` with a complete `props` list:

```dart
class MyState extends Equatable {
  final BlocState<User> login;
  final BlocState<UserData> fetchProfile;

  const MyState({required this.login, required this.fetchProfile});

  @override
  List<Object?> get props => [login, fetchProfile]; // EVERY field
}
```

Missing a field in `props` causes silent rebuild failures.

---

## Pre-Completion Checklist

Before marking any task done:

- [ ] `dart analyze` passes — zero new errors or warnings
- [ ] No functions returning widgets (use private classes)
- [ ] No `setState` / Firebase calls in `_ScreenState` — delegate to Cubits
- [ ] No `print()` statements — use `.appLog()` from `lib/services/logging/app_log.dart`
- [ ] No hardcoded Firestore collections — use `Collections.*` from `lib/services/firebase/collections.dart`
- [ ] Critical user events & errors tracked via `.trackUserAction()` and `EnhancedCrashlytics`
- [ ] No hardcoded colors, font sizes, or pixel values (use `AppTheme.c.*`, `AppText.*`, `Space.*`)
- [ ] `color.withOpacity()` replaced with `color.withValues(alpha:)`
- [ ] Enum named parameters use dot shorthands (`.primary` not `AppButtonStyle.primary`)
- [ ] All BLoC states include complete `props` list
- [ ] Every async cubit method is wrapped in try/catch
- [ ] All `throw` statements use a typed `Fault` subclass (see `docs/architecture/SERVICES.md`)
- [ ] `App.init(context)` is called at the top of every `build()` method
- [ ] Loading states use `AppShimmer` skeleton matching content (never blank screens or solitary spinners)
- [ ] State transitions between shimmer and content use `AnimatedSwitcher(duration: AppProps.medium)`
- [ ] No raw millisecond values in animation durations — all use `AppProps.*` (`quick`, `fast`, `medium`, `normal`)
- [ ] Zero barrel files: all imports are direct from concrete source files (no `export '...'` aggregator files)
- [ ] Zero backward compatibility: no deprecated shims, legacy wrappers, or dual-compatibility layers retained or introduced



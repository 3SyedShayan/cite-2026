# Widget Catalogue — Beat Scroll

> Always check this catalogue before writing custom UI. If a widget already exists, use it.

Shared global widgets live in `lib/shared/widgets/` (organized into `core/`, `design/`, `forms/`, `feedback/`, `headless/`, and `animations/`). Import via direct path.

---

## Core Widgets

### `Screen` — `lib/shared/widgets/core/screen/screen.dart`

**Every screen must use this wrapper.** Provides: Scaffold, status bar styling, `FormBuilder` integration, keyboard dismissal, back-button interception, and automatic `BottomBar` for the five main nav routes.

```dart
Screen(
  formKey: screenState.formKey,              // wraps child in FormBuilder
  initialFormValue: _FormData.initialValues(),
  keyboardHandler: true,                     // dismiss keyboard on tap outside
  canPop: false,                             // prevent back navigation
  onBackPressed: () => ...,                  // called when back attempted
  overlayBuilders: const [_MyListener()],    // listeners float above content
  belowBuilders: const [...],                // rendered behind content
  appBar: /* optional PreferredSizeWidget */,
  floatingActionButton: /* optional */,
  child: _Body(),
)
```

The main bottom-bar routes (`/home`, `/communities`, `/events`, `/internships`, `/chats`) render `BottomBar` automatically — no manual wiring needed.

---

### `AppButton` — `lib/shared/widgets/core/buttons/button.dart`

**The primary button in the app.** Never use `ElevatedButton`, `TextButton`, or `InkWell` for primary actions.

> **Extending AppButton** — the button follows the data-driven widget pattern. Files in `lib/shared/widgets/core/buttons/`: `_enums.dart` (styles/sizes/states), `_model.dart` (surface + text color holders), `_data.dart` (theme-aware map functions). To add a new style, add the enum value and a new entry in `_mapPropsToData()`.

```dart
AppButton(
  label: 'Continue',
  icon: LucideIcons.arrow_right,
  style: .primary,
  size: .medium,
  state: isLoading ? .disabled : .def,
  onTap: _onSubmit,
)
```

| Param | Type | Notes |
|---|---|---|
| `style` | `AppButtonStyle` | `.primary`, `.secondary`, `.creamy` |
| `size` | `AppButtonSize` | `.small`, `.medium`, `.large` |
| `state` | `AppButtonState` | `.def`, `.disabled`, `.pressed` |
| `borderRadius` | `AppButtonRadius` | `.normal`, `.round` |
| `label` | `String?` | Supply at least one of `label` or `icon` |
| `icon` | `IconData?` | Lucide icon |
| `mainAxisSize` | `MainAxisSize` | `.max` (full width) or `.min` (hug content) |
| `onTap` | `VoidCallback?` | Null = disabled appearance |

---

### `AppBackButton` — `lib/shared/widgets/core/buttons/app_back_button.dart`

**Standard circular pop/back button.** Automatically pops the current navigator route or triggers a custom `onTap`:

```dart
AppBackButton(
  onTap: () => context.pop(), // optional override
)
```

---

### `AppIconButton` — `lib/shared/widgets/core/buttons/app_icon_button.dart`

**The standard icon-only button.** A circular `subBackground` tap target wrapping a single icon, with optional active state, tooltip, and indicator dot. Use for header/toolbar actions — don't hand-roll an `AppTouch` + `Container` + `Icon` or raw `IconButton`.

```dart
AppIconButton(
  icon: LucideIcons.settings_2,
  tooltip: 'Settings',
  isActive: false,
  showDot: hasActiveFilters,
  onTap: () => _openSettings(),
)
```

---

### `AppPageHeader` — `lib/shared/widgets/core/header/app_page_header.dart`

**Unified top header for all screens.** Provides two distinct visual tiers:
- `AppPageHeader.tab(...)` for the 4 root bottom-nav tabs (`Explore`, `Chats`, `Internships`, `Alumni`) using `AppText.h1b` (26px) + `AppText.b2` subtitle.
- `AppPageHeader.page(...)` for pushed sub-screens (`Events`, `Communities`, `Settings`, `Notifications`, `About & Legal`, `AlumniDetail`) using `AppBackButton` + `AppText.h3b` (16px) + optional subtitle.

Both variants support `actions` (`AppIconButton` / pill actions) and an animated expandable `searchField` controlled via `showSearch`.

```dart
AppPageHeader.tab(
  title: 'Internships',
  subtitle: 'Explore career & campus roles',
  showSearch: state.isSearching,
  searchField: AppFormTextInput(...),
  actions: [
    AppIconButton(icon: Icons.search_rounded, onTap: state.toggleSearching),
  ],
)
```

---

### `AppSectionHeader` — `lib/shared/widgets/core/header/app_section_header.dart`

**Consistent section heading.** Supports `AppSectionHeaderStyle.primary` (`AppText.h3b` for feed/detail sections) and `AppSectionHeaderStyle.subtle` (`AppText.b2b` in `subText` for settings/form groups), with an optional trailing action link (`See All`).

```dart
AppSectionHeader(
  title: 'Communities',
  padding: Space.h.t20,
  onActionTap: () => AppRoutes.communities.push(context),
)
```

---

### `BottomBar` — `lib/shared/widgets/core/bottom_bar/bottom_bar.dart`

Tab navigation bar for the five main Beat Scroll routes:
- **Explore** (`AppRoutes.home`)
- **Communities** (`AppRoutes.communities`)
- **Events** (`AppRoutes.events`)
- **Internships** (`AppRoutes.internships`)
- **Chats** (`AppRoutes.chats`)

Rendered automatically by `Screen` on those routes. Long-pressing the `BottomBar` in debug/development builds opens the **Alice HTTP & Network Inspector** (`AppAlice.ins.showInspector()`).

---

## Design Widgets

### `AppModalBase` — `lib/shared/widgets/design/modals/app_modal_base.dart`

**Standard bottom-sheet base.** Compose via named params with rounded corners, dragger handle, action buttons, scrollable body, and automatic keyboard inset handling:

```dart
showAppModalSheet(
  context,
  builder: (_) => AppModalBase(
    icon: const Icon(LucideIcons.log_out),
    title: 'Sign out?',
    subtitle: 'Your session will be closed on this device.',
    actions: [
      AppButton(label: 'Sign out', style: .primary, onTap: onConfirm, mainAxisSize: .max),
      AppButton(label: 'Cancel', style: .creamy, onTap: onCancel, mainAxisSize: .max),
    ],
  ),
);
```

---

### `AppAlertBase` & `showAppAlert` — `lib/shared/widgets/design/alerts/app_alert_base.dart`

**Standard centered dialog.** The centered counterpart to `AppModalBase`:

```dart
showAppAlert(
  context,
  icon: const Icon(LucideIcons.log_out),
  title: 'Sign out of Beat Scroll?',
  subtitle: 'Your saved data and attendance stay saved.',
  actions: [
    AppAlertAction(label: 'Cancel', onTap: () => Navigator.pop(context)),
    AppAlertAction(label: 'Sign out', isDestructive: true, onTap: onConfirm),
  ],
);
```

---

### `AppBadge` — `lib/shared/widgets/design/misc/app_badge.dart`

Compact status badge / pill used for roles, statuses, and tags across Beat Scroll:

```dart
AppBadge(label: 'ADMIN', variant: AppBadgeVariant.primary, icon: LucideIcons.shield)
AppBadge(label: 'VERIFIED', variant: AppBadgeVariant.success, icon: LucideIcons.circle_check)
AppBadge(label: 'PAID', variant: AppBadgeVariant.accent)
AppBadge(label: 'PENDING', variant: AppBadgeVariant.warning, showDot: true)
```

---

### `AppEmptyState` — `lib/shared/widgets/design/misc/app_empty_state.dart`

**Unified empty-state view** for directories, inboxes, and filtered lists. Renders a tinted circular icon container, `AppText.h3b` title, `AppText.b2` description, and an optional `AppButton` CTA.

```dart
AppEmptyState(
  icon: LucideIcons.message_circle,
  title: 'No chats yet',
  subtitle: 'Join a community to start chatting.',
  actionLabel: 'Browse Communities',
  onAction: () => AppRoutes.communities.push(context),
)
```

---

### `AppShimmer` — `lib/shared/widgets/design/shimmer/app_shimmer.dart`

**Standard loading skeleton.** Used across features for placeholder shimmer effects. Whenever asynchronous data is loading (feeds, detail views, profiles), prefer an `AppShimmer` layout matching the destination content over generic spinners.

```dart
// Custom skeleton layout wrapping placeholder shapes
AppShimmer(
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppShimmer.rectangular(width: double.infinity, height: 160),
      Space.y.t12,
      AppShimmer.rectangular(width: 180, height: 20),
      Space.y.t08,
      AppShimmer.circular(radius: 20),
    ],
  ),
)

// Factory helpers:
AppShimmer.rectangular(width: 120, height: 16, borderRadius: 4.radius())
AppShimmer.circular(radius: 24)
```

> **State Transition Rule**: Pair shimmer skeletons with `AnimatedSwitcher(duration: AppProps.medium)` when replacing shimmer with loaded content so data smoothly cross-fades into place without jarring layout pops.


---

### `SafeCachedAvatar` — `lib/shared/widgets/design/avatar/safe_cached_avatar.dart`

**Domain-guarded network avatar.** Rejects non-image redirect URLs (e.g. drive/docs/shorteners) and falls back to a provided child safely.

```dart
SafeCachedAvatar(
  imageUrl: user.photoUrl,
  radius: 20,
  fallbackChild: Text(user.initials),
)
```

---

### `DecorativeCircles` — `lib/shared/widgets/design/decorations/decorative_circles.dart`

**Branded minimal background layer.** Used in hero / splash / gate backgrounds inside a `Stack`.

```dart
Stack(
  children: [
    const DecorativeCircles(),
    _Content(),
  ],
)
```

---

## Form Widgets

Full details in the `/building-forms` skill. Quick reference:

### `AppFormTextInput` — `lib/shared/widgets/forms/text_input/text_input.dart`

Text input for `FormBuilder` forms. Always use a `_FormKeys` constant for `name`.

```dart
AppFormTextInput(
  name: _FormKeys.email,
  heading: 'Email',
  placeholder: 'you@example.com',
  prefixIcon: LucideIcons.mail,
  keyboardType: TextInputType.emailAddress,
  textInputAction: TextInputAction.next,
  validators: FormBuilderValidators.compose([
    FormBuilderValidators.required(),
    FormBuilderValidators.email(),
  ]),
)
```

Password field:

```dart
AppFormTextInput(
  name: _FormKeys.password,
  heading: 'Password',
  obscureText: true,
  onObscureTap: () {},   // toggles visibility — icon handled internally
  prefixIcon: LucideIcons.lock,
  validators: FormBuilderValidators.minLength(8),
)
```

---

### `AppFormDateInput` — `lib/shared/widgets/forms/date/date_input.dart`

Date picker input for `FormBuilder` forms.

```dart
AppFormDateInput(
  name: _FormKeys.dob,
  heading: 'Date of Birth',
)
```

---

### `AppFormChipsInput` — `lib/shared/widgets/forms/chips_input/chips_input.dart`

Multi-select chip input for `FormBuilder` forms.

```dart
AppFormChipsInput(
  name: _FormKeys.subjects,
  heading: 'Subjects',
  // options configured internally or passed as needed
)
```

---

### `AppChoiceChip` — `lib/shared/widgets/forms/chips/app_choice_chip.dart`

**Theme-aware choice chip.** Used for tag filters and single/multi-selection affordances.

```dart
AppChoiceChip(
  label: Text('Technology'),
  selected: isSelected,
  onSelected: (selected) => setState(() => isSelected = selected),
)
```

---

## Feedback Widgets

Shared user notification and banner components in `lib/shared/widgets/feedback/`.

### `AppSnackbars` & `SnackbarService` — `lib/shared/widgets/feedback/app_snackbars.dart`

**Global toast notification utility.** Shows styled floating snackbars at the bottom for success, error, warning, and info with tactile haptics, theme token styling, and optional action buttons. Backed by `SnackbarService` provided via `ChangeNotifierProvider` at app root with `context.snackbar` extension support.

```dart
// Static facade (context-free)
AppSnackbars.success('Profile updated successfully!');
AppSnackbars.error('Unable to connect to server.', title: 'Network Error');
AppSnackbars.warning('Your session will expire in 5 minutes.');
AppSnackbars.info('New message arrived.', title: 'Update');
AppSnackbars.hideCurrent();

// Provider-based usage
context.snackbar.showSuccess('Item added to cart');
```

---

### `AppErrorBanner` — `lib/shared/widgets/feedback/app_error_banner.dart`

**Inline dismissible error banner.** Used above forms to display validation or submission errors.

```dart
AppErrorBanner(
  message: 'Invalid credentials provided.',
  onDismiss: () => ...,
)
```

---

Pick the right starting point based on what the input does:

| The new input… | Starting point |
|---|---|
| Triggers a picker/modal to select a value (date, time, colour, location…) | Copy `date_input.dart` — it wraps `AppFormTextInputContent` with a read-only controller and a custom `_handleTap` |
| Accepts free text but with a custom keyboard type, mask, or suffix | Add props to `AppFormTextInput` directly, or use `AppFormTextInputContent` standalone |
| Has a fundamentally different interaction model (chips, toggle grid, slider, rating…) | Build a new widget wrapping `FormBuilderField<T>` directly, like `chips_input.dart` |

**Rule:** always embed the new widget in a `FormBuilderField<T>` so it participates in `saveAndValidate()`, validation, and reset. Never manage form state manually.

The forms system also follows the data-driven pattern (ADR-010). State colours (`def`, `pressed`, `disabled`) live in `_data.dart` — extend that map when adding new states, not the widget's `build()` method.

---

## Headless Widgets

These render no UI — they manage behavior only.

### `FocusHandler` — `lib/shared/widgets/headless/focus_handler.dart`

Dismisses keyboard when tapping outside a text field.

```dart
FocusHandler(child: Column(...))
```

`Screen(keyboardHandler: true)` wraps the child in `FocusHandler` automatically — no manual wrapping needed at screen level.

---

### `AppTouch` — `lib/shared/widgets/headless/app_touch.dart`

Consistent tap target with scaling and haptic feedback. Used by `AppBackButton` and `AppIconButton`, and useful for custom interactive cards:

```dart
AppTouch(
  onTap: () => ...,
  child: _MyCard(),
)
```

---

### `ScrollColumnExpandable` — `lib/shared/widgets/headless/scroll_column_expandable.dart`

A `Column` inside a `SingleChildScrollView` that expands to fill the viewport and scrolls when content overflows. Ideal for sticky CTAs:

```dart
ScrollColumnExpandable(
  children: [
    _Header(),
    _FormFields(),
    const Spacer(),
    _SubmitButton(),
  ],
)
```

---

### `KeepAlivePageView` — `lib/shared/widgets/headless/keep_alive_page_view.dart`

Keeps tab/page widgets alive when switching tabs using `AutomaticKeepAliveClientMixin`.

```dart
KeepAlivePageView(
  child: _TabContent(),
)
```

---

## Animations

All shared animation primitives reside in `lib/shared/widgets/animations/`. Beat Scroll pairs these primitives with Flutter's built-in implicit animations to provide a responsive, polished user experience without visual noise.

### 🌟 Design Philosophy: Tasteful & Decent Motion
1. **Purpose First**: Motion must guide user attention (e.g., orientation, spatial hierarchy, state continuity). Never animate simply for decoration.
2. **Never Overused**: Avoid animating every element on a screen simultaneously. Never stack conflicting animations (e.g., avoid combining bounce, rotation, and slide on a single card).
3. **Fast & Subtle**: Keep translation offsets short (10–20px) and durations crisp using `AppProps` tokens.
4. **Token Invariants**: Never hardcode raw milliseconds in animation widgets. Always use `AppProps`:
   - `AppProps.quick` (100ms) — Micro-interactions, button presses, checkbox checks.
   - `AppProps.fast` (200ms) — Icon switches, badge pop-ins, simple fades.
   - `AppProps.medium` (300ms) — State transitions (`AnimatedSwitcher`), card entrances.
   - `AppProps.normal` (500ms) — Modal and bottom sheet reveals.

---

### Shared Animation Primitives (`lib/shared/widgets/animations/`)

Every animation primitive in Beat Scroll exposes fluent extension methods on `Widget` (and numeric types where applicable) for unnested, clean composition:

| Primitive / Extension | File Path | Best Used For |
|---|---|---|
| `.withBottomAnimation()` | `lib/shared/widgets/animations/bottom_animation.dart` | Staggered entrance for list cards and feeds (built-in 100ms cascading delay). |
| `EntranceFader` / `.withEntranceFader()` | `lib/shared/widgets/animations/entrance_fader.dart` | Page headers, hero intros, and sheet bodies with subtle upward fade. |
| `ScaleAnimatedWidget` / `.withScaleAnimation()` | `lib/shared/widgets/animations/scale_animation.dart` | High-emphasis single elements (e.g. Floating Action Button, success checkmark). |
| `AnimatedLinearProgress` / `.withLinearProgress()` / `double.toAnimatedLinearProgress()` | `lib/shared/widgets/animations/linear_progress.dart` | Animated linear progress indicator or progress bar docked to any card/widget. |
| `RippleEffect` / `.withRippleEffect()` | `lib/shared/widgets/animations/ripple_effect/` | Pulsing beacon with waves radiating from any button, icon, or live indicator. |
| `AppShimmer` / `.withShimmer()` | `lib/shared/widgets/design/shimmer/app_shimmer.dart` | Shimmer loading effect directly chained onto any skeleton layout or placeholder. |
| `.withAnimatedOpacity()`, `.withAnimatedSize()`, `.withAnimatedSwitcher()` | `lib/shared/widgets/animations/implicit_animations.dart` | Fluent wrappers for Flutter's built-in implicit animations. |

#### Fluent Extension Usage Examples

```dart
// 1. Cascading feed card entrance (auto-staggered delay)
_EventCard(event: event).withBottomAnimation();

// 2. Screen header entry
_HeaderSection().withEntranceFader(
  duration: AppProps.medium,
  offset: const Offset(0.0, 16.0),
);

// 3. Floating action button pop-in
_CreatePostButton().withScaleAnimation(
  duration: AppProps.medium,
);

// 4. Pulsing beacon around live button / icon
const Icon(Icons.mic, color: Colors.white).withRippleEffect(
  size: 32,
  onPressed: _onMicTap,
);

// 5. Docking progress bar onto an active card
_UploadCard().withLinearProgress(
  value: uploadProgress,
  minHeight: 4,
);

// 6. Converting progress double directly into a widget
0.75.toAnimatedLinearProgress();

// 7. Shimmer loading state toggle
_ProfileCardSkeleton().withShimmer(enabled: state.isLoading);
```

---

### Flutter Implicit Animations Guide

Beat Scroll supports both explicit widget composition and fluent extension wrappers for Flutter's implicit animations:

#### 1. `AnimatedSwitcher` / `.withAnimatedSwitcher()` — Shimmer to Content & State Swaps
Always use `AnimatedSwitcher` when transitioning between loading skeletons (`AppShimmer`) and populated data, or between empty and loaded lists, to eliminate harsh visual pops:

```dart
// Declarative:
AnimatedSwitcher(
  duration: AppProps.medium,
  switchInCurve: Curves.easeOutCubic,
  switchOutCurve: Curves.easeInCubic,
  child: state.isLoading
      ? const _FeedShimmerSkeleton(key: ValueKey('loading'))
      : _FeedList(items: state.items, key: const ValueKey('loaded')),
)

// Or fluent wrapper:
(state.isLoading ? _shimmerSkeleton : _contentView)
    .withAnimatedSwitcher(duration: AppProps.medium);
```

#### 2. `AnimatedContainer` & `AnimatedSize` / `.withAnimatedSize()` — Expand/Collapse Trays
When toggling filters, accordions, or expanding tags, use `AnimatedSize` (or `.withAnimatedSize()`) to avoid abrupt height jumps:

```dart
_FilterOptions()
    .withAnimatedSize(duration: AppProps.fast);
```

#### 3. `AnimatedOpacity` / `.withAnimatedOpacity()` — Secondary Control Toggles
When toggling the visibility of auxiliary buttons (such as batch action bars or scroll-to-top buttons) without altering the layout geometry:

```dart
_ScrollToTopButton(onTap: _scrollToTop)
    .withAnimatedOpacity(visible: showScrollToTop);
```

---

## Image Memory Constraints (OOM Prevention & Scrolling Performance)

When rendering network images using `CachedNetworkImage` or `Image.network`, **never render unconstrained bitmaps**. Decoding large images (e.g. 2000×2000px uploaded from modern smartphone cameras) at full size causes massive RAM spikes, GPU memory thrashing, and Android Out-Of-Memory (OOM) crashes in scrollable lists.

### Mandatory Cache Constraint Rules
Always pass `memCacheWidth` and/or `memCacheHeight` matching the layout display density:

| Image Context | Display Dimensions | Mandatory `memCacheWidth` / `memCacheHeight` |
|---|---|---|
| **Avatar / Tile Thumbnail** | $\le 60 \times 60\,\text{px}$ | `memCacheWidth: 150`, `memCacheHeight: 150` |
| **Feed Card Banner** | $\le 300 \times 180\,\text{px}$ | `memCacheWidth: 600`, `memCacheHeight: 360` |
| **Detail Hero / Fullscreen** | Full screen width | `memCacheWidth: 1080` |

### Implementation Pattern
```dart
CachedNetworkImage(
  imageUrl: imageUrl,
  fit: BoxFit.cover,
  // ⚡ Crucial: scales down bitmap in RAM before decoding into GPU memory
  memCacheWidth: 150,
  memCacheHeight: 150,
  placeholder: (_, __) => AppShimmer(...),
  errorWidget: (_, __, ___) => Icon(LucideIcons.users),
)
```



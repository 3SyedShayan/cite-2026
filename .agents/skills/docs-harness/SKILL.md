---
name: docs-harness
description: >-
  Executes the Beat Scroll documentation context harness workflow. Use whenever planning, implementing,
  refactoring, or reviewing any feature, screen, widget, state management, or tests in beat_scroll.
---

# Beat Scroll Documentation Context Harness

This skill guides the agent through the context verification and execution lifecycle using the `/docs` documentation suite.

## Step 1: Pre-Execution Context Retrieval
Before generating or altering any code, read the relevant documentation files based on the task:

1. **Router**: Inspect [docs/INDEX.md](docs/INDEX.md) to confirm all relevant documentation paths.
2. **Target Domain Docs**:
   - **Screen creation / modification**: Read [docs/screens/STRUCTURE.md](docs/screens/STRUCTURE.md) and [docs/screens/FLOWS.md](docs/screens/FLOWS.md).
   - **Shared widgets**: Read [docs/widgets/CATALOGUE.md](docs/widgets/CATALOGUE.md).
   - **Design tokens**: Read [docs/conventions/CONFIGS.md](docs/conventions/CONFIGS.md).
   - **Cubit / Bloc**: Read [docs/conventions/STATE_MANAGEMENT.md](docs/conventions/STATE_MANAGEMENT.md).
   - **Style & Widget thresholds**: Read [docs/conventions/DART.md](docs/conventions/DART.md).
   - **Firebase & Services**: Read [docs/architecture/FIREBASE.md](docs/architecture/FIREBASE.md) and [docs/architecture/SERVICES.md](docs/architecture/SERVICES.md).
   - **Testing**: Read [docs/TESTING.md](docs/TESTING.md).

## Step 2: Implementation Constraints
Adhere strictly to:
- Feature-first structure: `lib/features/<core|support>/<feature>/[views|viewmodel|repositories|models]`
- State management split: use `provider` (`ChangeNotifier`) for feature-internal state, `flutter_bloc` (`Cubit`/`Bloc`) for connecting different features / shared domain state, and `flutter_riverpod` for global infrastructure overlays.
- Never write functions returning widgets (`Widget _buildSomething()`). Always use private classes (`class _Something extends StatelessWidget`).
- Only extract a private widget class if subtree has >= 5 child widgets, >= 30 lines, or is reused.
- Use `Space.*` and `AppTheme.c.*` exclusively for spacing and colors.
- Use `Fault` subclasses for error propagation.

## Step 3: Post-Implementation Verification Seam
1. Check the relevant checklist in [docs/feat-checklist/](docs/feat-checklist/INDEX.md).
2. Run `dart analyze` or `flutter analyze` using `run_command` or static analysis MCP tool.
3. If Freezed models or generated files were added or modified, run `dart run build_runner build --delete-conflicting-outputs`.
4. Verify zero barrel files and ensure direct imports are maintained.

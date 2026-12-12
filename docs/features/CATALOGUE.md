# Feature Catalogue — Beat Scroll

> Document each feature's scope, user value, key models, and data sources before building screens or cubits.

---

## Starter Features

| Feature | Location | Tier | Purpose |
|---|---|---|---|
| **Splash** | `lib/features/core/splash/` | Tier B | Completes `app_bootstrap_duration` trace and routes to Home |
| **Home** | `lib/features/core/home/` | Tier B | Starter workspace screen verifying shared UI & `AppSnackbars` |
| **Connectivity** | `lib/features/support/connectivity/` | Tier B | Global `NetworkConnectivityOverlay` + `networkConnectivityProvider` backed by `ConnectivityService` |

---

## Adding New Features

For each new domain feature added under `lib/features/core/<feature>/` (or `lib/features/support/<feature>/`):
1. Document its scope, key models, Firestore collections (`Collections.*`), and screen flows here.
2. Add a checklist file under `docs/feat-checklist/<feature>.md` and register it in [docs/feat-checklist/INDEX.md](../feat-checklist/INDEX.md).
3. Register its routes in `lib/router/routes.dart` & `lib/router/router.dart` and update [docs/screens/FLOWS.md](../screens/FLOWS.md).

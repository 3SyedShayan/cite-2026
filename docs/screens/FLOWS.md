# Screen Flows — Beat Scroll

> Map of all registered routes in `lib/router/routes.dart` and user navigation transitions.

---

## Route Inventory

| Route Constant | Path | Screen | Transition |
|---|---|---|---|
| `AppRoutes.splash` | `/splash` | `SplashScreen` | Initial route (`appRoutes`) |
| `AppRoutes.home` | `/home` | `HomeScreen` | `FadeRoute` (`onGenerateRoutes`) |

---

## Navigation Flow

```
App Launch (bootstrap)
  │
  ▼
SplashScreen (/splash)
  │ stops appStartupTrace, clears stack via AppRoutes.home.pushAndClear(context)
  ▼
HomeScreen (/home)
```

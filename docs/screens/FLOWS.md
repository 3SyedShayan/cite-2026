# Screen Flows — Detox

> Map of all registered routes in `lib/router/routes.dart` and user navigation transitions.

---

## Route Inventory

| Route Constant | Path | Screen | Transition |
|---|---|---|---|
| `AppRoutes.splash` | `/splash` | `SplashScreen` | Initial route (`appRoutes`) |
| `AppRoutes.login` | `/login` | `LoginScreen` | Static route (`appRoutes`) |
| `AppRoutes.home` | `/home` | `HomeScreen` | `FadeRoute` (`onGenerateRoutes`) |
| `AppRoutes.settings` | `/settings` | `SettingsScreen` | Static route (`appRoutes`) |
| `AppRoutes.placeDetail` | `/place-detail` | `PlaceDetailScreen` | Dynamic route (`onGenerateRoutes`) |
| `AppRoutes.favourites` | `/favourites` | `FavouritesScreen` | Static route (`appRoutes`) |
| `AppRoutes.pointsHistory` | `/points-history` | `PointsHistoryScreen` | Static route (`appRoutes`) |
| `AppRoutes.leaderboard` | `/leaderboard` | `LeaderboardScreen` | Static route (`appRoutes`) |

---

## Navigation Flow

```
App Launch (bootstrap + LocalNotificationHandler.init)
  │
  ▼
SplashScreen (/splash)
  ├── [unauthenticated] ──▶ LoginScreen (/login)
  │                              │ Google Sign-In success
  │                              │ (startObserving FocusCubit + SettingsCubit)
  │                              ▼
  └── [authenticated] ─────▶ HomeScreen (/home) — 4-Tab Shell
                                 ├── Tab 0: DashboardTab ──▶ SettingsScreen (/settings) [incl. University Dropdown]
                                 │            │                  └── Sign out ──▶ LoginScreen (/login)
                                 │            ├──▶ PointsHistoryScreen (/points-history)
                                 │            └──▶ LeaderboardScreen (/leaderboard)
                                 ├── Tab 1: FocusScreen
                                 ├── Tab 2: ProgressScreen ──▶ PointsHistoryScreen / LeaderboardScreen
                                 └── Tab 3: PlacesScreen
                                        ├── List / Google Map toggle
                                        ├── FavouritesScreen (/favourites)
                                        └── PlaceDetailScreen (/place-detail)
```

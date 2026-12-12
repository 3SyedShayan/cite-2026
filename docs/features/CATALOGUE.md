# Feature Catalogue — Detox

> Document each feature's scope, user value, key models, and data sources before building screens or cubits.

---

## Project Context Brief

**DETOX** is a mobile application helping students overcome social media distractions through structured focus sessions, progress tracking, consistency rewards, and discovering nearby study spots.

- **Delivery Cadence:** Features are implemented incrementally, **one feature at a time** as directed by the user.
- **Confirmed Product Decisions:**
  - **Authentication:** Google Sign-In only (`google_sign_in` + `firebase_auth`).
  - **Places Provider:** Paid **Google Places API**.
  - **Nearby Places View (List vs. Map):** Deferred — to be decided when building the Nearby Study Places feature.
  - **Debug Focus Timer Option:** A short-duration / fast-forward test shortcut may be included strictly behind `kDebugMode` and a single isolated toggle so it can be disabled or removed cleanly before release.

---

## Starter Features

| Feature | Location | Tier | Purpose |
|---|---|---|---|
| **Splash** | `lib/features/core/splash/` | Tier B | Completes `app_bootstrap_duration` trace and routes to Home |
| **Home** | `lib/features/core/home/` | Tier B | Starter workspace screen verifying shared UI & `AppSnackbars` |
| **Connectivity** | `lib/features/support/connectivity/` | Tier B | Global `NetworkConnectivityOverlay` + `networkConnectivityProvider` backed by `ConnectivityService` |

---

## Planned Core Features

| Feature | Target Module | Status | Summary |
|---|---|---|---|
| **Accounts & Persistence** | `lib/features/core/auth/` | Implemented | Google Sign-In only (`google_sign_in` v7), logout cleanup, and persistent `users/{uid}` Firestore profile |
| **Home Dashboard** | `lib/features/core/home/` | Implemented | 4-tab shell, daily study time, completed sessions, daily goal progress, streak summary |
| **Focus Timer & Daily Goals** | `lib/features/core/focus/` | Implemented | Daily study goal setting, 25/45/60 min presets (+ debug shortcut), wall-clock timer controls, notifications & logging |
| **Progress & Rewards** | `lib/features/core/progress/`, `rewards/` | Implemented | Activity heatmap (`1M`/`3M`/`6M`), local-date streaks, points (XP) engine, levels, 16 badges, daily quests & paginated XP history |
| **University Leaderboard** | `lib/features/core/leaderboard/` | Implemented | Curated universities (`NUST`, `PAF-IAST`, `COMSATS`, `FAST`), single Settings dropdown, University Rank Card & Monday-start live weekly leaderboard |
| **Settings & Theme** | `lib/features/support/settings/` | Implemented | Live Light/Dark/System `ThemeMode` persistence, daily study goal chips, week start, completion alert toggle |
| **Home Screen Widgets** | `lib/features/support/home_widgets/` | Implemented | Native Android (`AppWidgetProvider`) & iOS (`WidgetKit`) motivation widgets: Daily Focus & Streak + Daily Quote & Quest, midnight rollover, deep links & Settings previews |
| **Nearby Study Places** | `lib/features/core/places/` | Implemented | GPS permission + pinned NUST University (`33.645572, 72.990344`) anchor, Google Places API (New), Haversine distance, search & category filters, List + Google Maps toggle |
| **Favourites & Reviews** | `lib/features/core/favourites/`, `reviews/` | Implemented | Place Details, offline-resilient My Favourites (`users/{uid}/favourites`), validated 1–5 star ratings & text reviews (`reviews/{placeId}_{uid}`) |
| **Admin / Review Management** *(Optional)* | `lib/features/core/admin/` | Optional | Review moderation screen if prioritized later |

### Feature Scope Details

1. **Accounts & Persistence (`auth/`)**
   - Sign in and sign out exclusively via **Google Sign-In** (`firebase_auth` + `google_sign_in`).
   - Auto-provision a `users/{uid}` Firestore document on first login and persist each user's focus sessions, daily goal progress, points/streaks, badges, favourites, and reviews across sessions.
   - Gate startup routing in `SplashScreen` (authenticated → Home, unauthenticated → Login) and wire cubit resets into `SignOutCleanupRegistry`.

2. **Home Dashboard (`home/`)**
   - Display daily study time, completed session count, daily goal progress, and current streak/points summary.
   - Provide clear navigation entry points into Focus Timer, Progress & Rewards, Nearby Places, and My Favourites.

3. **Focus Timer & Daily Goals (`focus/`)**
   - Set and edit a daily study goal (minutes).
   - Pick a session duration (`25`, `45`, or `60` minutes) and control the timer (`Start`, `Pause`, `Resume`, `Complete`, `Reset`).
   - Use wall-clock timestamps (`targetEndAt` while running, `remainingSeconds` while paused) recalculated via `WidgetsBindingObserver`, paired with `flutter_local_notifications` for completion alerts.
   - Log completed sessions to Firestore and update daily study time, completed session count, and goal progress.
   - Support an isolated, easily disableable/removable `kDebugMode` short-duration/fast-forward option for testing & demos.

4. **Progress & Rewards (`rewards/`)**
   - Award points on focus session completion.
   - Track at least one consistency mechanic — local-calendar-date (`YYYY-MM-DD`) study streaks, milestone badges, and/or daily challenges.

5. **Nearby Study Places (`places/`)**
   - Obtain user GPS coordinates (e.g., via `geolocator`) and query the **paid Google Places API** for nearby libraries, study centres, and suitable cafés.
   - Display place details, calculate distance (Haversine or equivalent), sort by proximity, and support keyword search + category filters.
   - Cache responses via `TtlCache` for performance and graceful offline fallback.
   - Presentation mode (List vs. Map or toggle) will be decided when starting this feature.

6. **Place Details, Favourites & Reviews (`places/`, `favourites/`, `reviews/`)**
   - **Place Details:** Show place metadata, distance, favourite toggle, average star rating, and user reviews.
   - **My Favourites:** Save/remove favourite places per account, storing lightweight place snapshots for offline availability.
   - **Reviews:** Submit validated star ratings (1–5) + text reviews that persist per account and render on Place Details.

7. **(Optional) Admin / Review Management**
   - Optional moderation view for managing submitted reviews if needed after core features ship.

---

## Planned Screens Overview

| Screen | Status | Key Responsibilities |
|---|---|---|
| **Login (Google Sign-In)** | Planned | Google Sign-In flow, loading/error states |
| **Home Dashboard** | Planned | Daily goal progress, study time, session count, streak/points, quick actions |
| **Focus Timer** | Planned | Goal editor, 25/45/60m presets, Start/Pause/Resume/Complete controls, session logging |
| **Progress & Rewards** | Planned | Points summary, consistency streaks, badges / daily challenge progress |
| **Nearby Places** | Planned | Proximity-sorted study spots, search + category filters *(List/Map TBD)* |
| **Place Details** | Planned | Distance, place details, favourite toggle, star ratings & reviews |
| **My Favourites** | Planned | Saved study spots list with offline snapshot support and quick removal |
| **Admin / Review Management** | Optional | Optional review moderation if prioritized later |

---

## Planned Firestore Data Layout

All collection names must be registered in `Collections` (`lib/services/firebase/collections.dart`):

- `users/{uid}` — Profile metadata, `dailyGoalMinutes`, `totalPoints`, `weeklyPoints`, `weeklyKey`, `level`, `currentStreak`, `longestStreak`, `lastStudyDate` (`YYYY-MM-DD` local date key), `totalSessionsCompleted`, `totalFocusedMinutes`, `unlockedBadges`, `badgeUnlockedAt`, `communityId`.
- `users/{uid}/sessions/{sessionId}` — `plannedMinutes`, `completedMinutes`, `pointsAwarded`, `dateKey`, `startedAt`, `completedAt`.
- `users/{uid}/point_events/{eventId}` — Immutable XP ledger (`type`, `points`, `title`, `description`, `dateKey`, `referenceId`, `createdAt`).
- `communities/{communityId}/members/{uid}` — Denormalized public leaderboard entry (`uid`, `displayName`, `photoUrl`, `totalPoints`, `weeklyPoints`, `weeklyKey`, `level`, `rankTitle`, `currentStreak`, `topBadgeId`, `joinedAt`, `updatedAt`).
- `users/{uid}/favourites/{placeId}` — Cached place snapshot (`placeId`, `name`, `category`, `address`, `lat`, `lng`, etc.) + `savedAt`.
- `reviews/{reviewId}` — Top-level collection (`placeId`, `placeName`, `userId`, `userName`, `rating`, `comment`, `createdAt`) enabling queries by place, by user, and optional admin moderation.

---

## Reliability, Edge Cases & Acceptance Goals

### Reliability & Edge Cases
- Render clear `AppShimmer` loading states for async data (never blank screens or raw solitary spinners).
- Handle denied/permanently denied/disabled GPS gracefully with clear explanation and settings/retry actions.
- Handle offline state (`NetworkConnectivityOverlay` + cached fallback), Places API failures, empty search/filter results, and invalid review inputs cleanly without crashing.

### Key Acceptance Goals
1. Students can set goals, run focus timers, and track study time + points.
2. Students can find nearby study spots, compare details/distances, save favourites, and rate/review places.
3. Helpful fallback messages appear whenever GPS, internet, or Places data is unavailable.

---

## Adding New Features

For each new domain feature added under `lib/features/core/<feature>/` (or `lib/features/support/<feature>/`):
1. Document its scope, key models, Firestore collections (`Collections.*`), and screen flows here.
2. Add a checklist file under `docs/feat-checklist/<feature>.md` and register it in [docs/feat-checklist/INDEX.md](../feat-checklist/INDEX.md).
3. Register its routes in `lib/router/routes.dart` & `lib/router/router.dart` and update [docs/screens/FLOWS.md](../screens/FLOWS.md).

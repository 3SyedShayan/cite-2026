# Caching & Delta Sync Architecture — Beat Scroll

> Source of truth for client-side caching, Firestore read optimization, and timestamp-based delta synchronization across Beat Scroll.
> Designed to reduce Cloud Firestore read operations by **90%–98%**, deliver **instant (0ms) UI response** for cached entities, and eliminate stale data bugs.

---

## 🏛️ Guiding Architectural Principles

1. **Direct Delta Querying with `lastSearchTime`**:
   The client avoids fetching full collections on every app open. Instead, it tracks the timestamp of its last successful query (`lastSearchTime`) and queries only documents updated after that moment:
   ```dart
   .where('updatedAt', isGreaterThan: lastSearchTime)
   ```
2. **Zero-Result Query Billing Guarantee**:
   In Cloud Firestore, executing a query that matches **0 results** costs exactly **1 read** (the query evaluation fee). When nothing has changed across the campus, checking for updates costs only **1 read total** rather than $N$ reads for all documents in the collection.
3. **Decoupled Catalog Metadata vs. Deep Subcollections**:
   Public discovery metadata (name, bio, theme, member count) is stored in the top-level collection doc and synced across all communities/events. Deep content (chats, posts, team members) is isolated in subcollections and fetched strictly on-demand.
4. **Offline-First with Write-Through Invalidation**:
   User actions (e.g., creating an event, joining a community) update the local cache immediately (optimistic UI) and write-through to the server. Manual pull-to-refresh (`RefreshIndicator`) provides an explicit escape hatch to bypass cache and force a server sync.
5. **Clean Session Purge on Logout**:
   When a user logs out, all local cache layers (in-memory TTL cache, persistent storage sync timestamps, and Firestore offline persistence) are completely purged via `CacheService.ins.clearAll()`.

---

## 📊 Read Cost & Performance Analysis

| Scenario (50 Communities, 5,000 Students) | Traditional Fetch (No Caching) | Delta Sync Architecture (`lastSearchTime`) | Cost Savings |
|---|---|---|---|
| **App Open (No updates made)** | 5,000 × 50 = **250,000 reads** | 5,000 × 1 = **5,000 reads** | **98.0% reduction** |
| **App Open (2 communities edited)** | 5,000 × 50 = **250,000 reads** | 5,000 × 2 = **10,000 reads** | **96.0% reduction** |
| **Tab Switching (within session)** | 50 reads per tab switch | **0 reads** (Memory TTL hit) | **100% reduction** |
| **UI Render Latency** | 400ms – 1,200ms (Network round-trip) | **0ms – 15ms** (Local memory/disk hit) | **Instant UI** |

---

## 🏗️ The 3-Tier Multi-Layer Caching Stack

```mermaid
graph TD
    UI["UI Layer (_ScreenState & Widgets)"]
    
    subgraph Tier1["Tier 1: In-Memory TTL Cache (lib/services/cache/)"]
        Mem["TtlCache (Fastest: 0ms, Process Memory)"]
    end

    subgraph Tier2["Tier 2: Local Persistence & Timestamp Store"]
        Prefs["SharedPreferences (lastSearchTime Store)"]
        Disk["Firestore Native Disk Persistence (LRU Cache)"]
    end

    subgraph Tier3["Tier 3: Remote Cloud Firestore"]
        Cloud["Cloud Firestore (Source of Truth)"]
    end

    UI -->|"1. Read request"| Mem
    Mem -->|"Cache Hit (within TTL)"| UI
    Mem -->|"Cache Miss / Expired"| Prefs
    Prefs -->|"2. Read lastSearchTime"| Cloud
    Cloud -->|"3. Delta query: updatedAt &gt; lastSearchTime"| Disk
    Cloud -->|"Returns modified docs (or 0 docs)"| Mem
    Mem -->|"4. Merges into local catalog"| UI
```

### Layer Breakdown

1. **Tier 1: In-Memory TTL Cache (`lib/services/cache/ttl_cache.dart`)**:
   - Short-lived in-process memory map storing parsed models.
   - Prevents duplicate queries during the same user session when switching back and forth between navigation tabs (e.g. Explore $\leftrightarrow$ Communities $\leftrightarrow$ Profile).
   - Configurable per-domain TTL (e.g. 5 minutes for Communities, 3 minutes for Market, 10 minutes for Events).
2. **Tier 2: Local Persistence & Timestamp Store (Option A: Firestore Native SQLite Disk + SharedPreferences)**:
   - **SharedPreferences**: Persists lightweight sync metadata only (`lastSearchTime` ISO-8601 strings and viewed story IDs). Avoids heavy JSON serialization lag in SharedPreferences.
   - **Firestore Native SQLite Disk (`persistenceEnabled: true`)**: Serves as the persistent local document store. On cold boot or offline launches, base catalogs are read from local disk via `Source.cache` with zero network overhead.
3. **Tier 3: Remote Cloud Firestore**:
   - Authoritative source of truth.
   - Receives collection-level delta queries and returns only mutated documents.

---

## 🔄 Delta Sync & Read Lifecycle

```mermaid
sequenceDiagram
    autonumber
    actor User
    participant View as Screen View / State
    participant Cubit as FeatureCubit
    participant Repo as FeatureRepo
    participant Cache as Local Cache & Prefs
    participant FS as Cloud Firestore

    User->>View: Opens Communities Directory
    View->>Cubit: loadCommunities()
    Cubit->>Repo: fetchCommunities()

    alt Memory Cache Valid (TTL not expired)
        Repo->>Cache: Check In-Memory TTL
        Cache-->>Repo: Return cached list (0ms)
        Repo-->>Cubit: Emit cached items (0 Firestore reads)
        Cubit-->>View: Render UI instantly
    else Memory Cache Expired / Cold Start
        Repo->>Cache: Read local catalog & lastSearchTime
        Cache-->>Repo: Return local items + lastSearchTime

        opt Has Local Items
            Repo-->>Cubit: Emit local items immediately (stale-while-revalidate)
            Cubit-->>View: Render cached UI (No blank screen/shimmer)
        end

        Repo->>FS: Query where('updatedAt' > lastSearchTime)
        
        alt 0 Documents Updated
            FS-->>Repo: Empty snapshot (Billed as exactly 1 read)
            Repo->>Cache: Update lastSearchTime = now()
        else N Documents Updated
            FS-->>Repo: Modified documents (Billed as N reads)
            Repo->>Cache: Merge modified into local catalog
            Repo->>Cache: Update lastSearchTime = now()
            Repo-->>Cubit: Emit updated catalog
            Cubit-->>View: Smoothly update UI
        end
    end
```

---

## 📦 Document Schema & Field Separation

To ensure delta synchronization does not cause unnecessary re-fetches, data is strictly separated into **Catalog Metadata** and **Deep Subcollections**.

### 1. The Community Catalog Document (`communities/{communityId}`)
Only contains metadata needed to display directory tiles, search cards, and the basic header:

```json
{
  "id": "item_001",
  "name": "Google Developer Student Club",
  "description": "Campus tech society for Google technologies, hackathons, and workshops.",
  "category": "Technology",
  "type": "society",
  "profileImageUrl": "https://storage.googleapis.com/.../avatar.webp",
  "themeColor": "#4285F4",
  "memberCount": 384,
  "isAutoJoin": false,
  "isDeleted": false,
  "createdAt": "2026-01-15T10:00:00.000Z",
  "updatedAt": "2026-10-27T18:30:00.000Z"
}
```

### 2. What Must and Must Not Bump `updatedAt`

| Event / Action | Does it update `updatedAt`? | Rationale |
|---|---|---|
| Admin edits community name, bio, or banner | **YES** | Public catalog appearance changed; all students need the update. |
| Admin changes society category or type | **YES** | Filter indexing changed; directory must reflect new category. |
| Community is soft-deleted | **YES** (`isDeleted: true`) | Client needs to see this document in delta query to evict it. |
| User sends a message in community chat | **NO** | Messages live in `communities/{id}/messages/`. Does not affect directory. |
| User reacts to a feed post | **NO** | Post reactions live in `posts/{id}` or `feed/`. Zero effect on community catalog. |
| Member count updates | **Throttled / Batch** | Member count increments should either update via distributed counters or avoid triggering immediate re-syncs. |

---

## 🗑️ Deletion Architecture & Tombstone Cleanup Strategy

Because Cloud Firestore cannot return non-existent documents in `where('updatedAt', '>', lastSearchTime)` after a hard delete (`doc.delete()`), Beat Scroll adopts a **two-pronged deletion and tombstone strategy**:

### 1. Primary Strategy: Soft Deletes with Unfiltered Delta Queries
When a community, event, or listing is deleted by an admin:
```dart
await FirebaseFirestore.instance.collection('communities').doc(id).update({
  'isDeleted': true,
  'isActive': false,
  'updatedAt': FieldValue.serverTimestamp(),
});
```

#### The Query Filtering Rule:
- **Initial Sync / Pull-to-Refresh (`lastSearchTime == null`)**:
  - Queries active items only (`where('isActive', isEqualTo: true)`).
  - Historical tombstones are completely bypassed and never downloaded on fresh installs.
- **Subsequent Delta Sync (`lastSearchTime != null`)**:
  - Queries mutated items by timestamp only: `where('updatedAt', isGreaterThan: bufferTime)`.
  - **Crucial Rule**: Does NOT filter by `isActive == true` at the Firestore level so that soft-deleted or deactivated tombstones are returned!
  - When the client receives the delta query:
```dart
for (final doc in snapshot.docs) {
  final item = CommunityModel.fromSnapshot(doc);
  if (item.isDeleted || !item.isActive || !item.canShowInListings) {
    localCatalog.removeWhere((c) => c.id == item.id);
  } else {
    localCatalog.upsert(item);
  }
}
```

### 2. Clock Skew Buffer & Overlap Margin
To prevent documents written near the sync boundary or with client device clock drift from being permanently skipped:
- Queries subtract an overlap buffer (default: `1 minute`) from `lastSearchTime`:
  ```dart
  final bufferTime = CacheService.ins.getBufferedSearchTime(lastSearchTime);
  ```
- The local catalog merge deduplicates documents by `id`.

### 3. Collection-Level Sync vs Tab Filtering
- Catalogs are synced **once at the collection level** for the entire university, without category/type query parameters at the Firestore level.
- Category filtering ("Tech", "Sports", "Academic"), type filtering (Society, Group, Department), and search queries are performed **100% in-memory in Dart** (`filteredCommunities`).
- Eliminates multi-query billing spikes and removes the need for multiple composite Firestore indexes across category tabs.

### 4. Background Tombstone Pruning (Cloud Functions)
- Soft-deleted tombstones (`isDeleted: true`) older than 60 days are permanently purged by a scheduled Cloud Function, keeping the database lean.

---

## ⚡ Mutation Lifecycle & Invalidation Rules

When a user mutates data locally on their device:

```mermaid
graph LR
    User["User Action"] --> Action{"Action Type"}
    
    Action -->|"Create / Edit Community"| WriteThrough["Write-Through Cache<br/>1. Save to Firestore<br/>2. Put in Local Cache<br/>3. Emit to Cubit"]
    
    Action -->|"Join / Leave Community"| Optimistic["Optimistic State Toggle<br/>1. Toggle state.isJoined locally<br/>2. Update Firestore subcollection<br/>3. Rollback if error"]
    
    Action -->|"Pull-to-Refresh"| FullFetch["Force Refresh<br/>1. Ignore lastSearchTime<br/>2. Fetch full collection<br/>3. Reset lastSearchTime = now()"]
```

### Invariant Rules for Mutations:
1. **Never wait for delta sync on local writes**: When the current user creates or updates a community, insert the returned model directly into the local `TtlCache` and Cubit state immediately.
2. **Never wipe lists on error**: If a delta fetch fails due to network outage, retain all existing local items and surface a subtle offline toast/snackbar.

---

## 🧹 Session Invalidation & Logout Purge Protocol

Logging out or resetting a session invokes a centralized 3-tier purge via `CacheService.ins.clearAll()`:

1. **Centralized Purge Triggers**:
   - `SignOutCleanupRegistry` handlers & `CacheService.ins.clearAll()`: Purges caches and resets sync state when a user signs out.

2. **3-Tier Eviction Pipeline in `CacheService.clearAll()`**:
   - **Tier 1 (Memory)**: Calls `TtlCache.clearAll()` to purge all in-memory domain models.
   - **Tier 2 (Metadata)**: Clears all `sp_sync_last_search_*` timestamps and metadata in `SharedPreferences`.
   - **Tier 3 (Disk)**: Calls `FirebaseFirestore.instance.clearPersistence()` to flush SQLite disk cache for the prior session.

---

## 🌐 App-Wide Caching & Firebase Call Reduction Blueprint

Delta synchronization and TTL caching extend across every feature in Beat Scroll. Below is the domain-by-domain strategy for minimizing Firestore read operations:

### 1. Campus Events (`features/core/events/`)
- **Delta Sync + Date Windowing**:
  - Events directory queries only mutated events: `.where('updatedAt', isGreaterThan: lastSearchTime)`.
  - Client prunes past events locally (`endDate < now()`) during list mapping.
  - Zero reads when browsing the events calendar across sessions if nothing was modified.
- **RSVP & Registration**:
  - User's registered event IDs are cached in local session state.
  - When student registers: Optimistic UI toggle + write-through to `events/{id}/attendees/{uid}`. No re-fetching of the events list.

### 2. Campus Stories (`features/core/stories/`)
- **Strict 24-Hour Time Filter**:
  - Query only unexpired stories: `.where('expiresAt', isGreaterThan: Timestamp.fromDate(now))`.
- **In-Memory Session TTL (5 Minutes)**:
  - Stories feed is cached in memory with a 5-minute TTL (`_communityStoriesCache`). Switching between Home, Explore, and Stories triggers **0 Firestore reads**.
- **100% Local Viewed Tracker**:
  - `viewedStoryIds` are tracked locally in `SharedPreferences` via `StoryViewCache` (capped at 500 entries with automatic pruning).
  - Tapping and viewing a story marks it as viewed locally. **Zero Firestore read/write overhead** for viewing stories.
- **Dedicated 24-Hour Disk Media Cache (`StoriesCacheManager`)**:
  - Stories images, link previews, and YouTube thumbnails are cached via a dedicated `StoriesCacheManager` (extending `CacheManager with ImageCacheManager`) with `stalePeriod: Duration(hours: 26)` and `maxNrOfCacheObjects: 100`.
  - Ephemeral story media does not compete with or evict long-lived app assets (user avatars, community banners) in `DefaultCacheManager`.
  - Automatically sweeps expired story files after 26 hours, preventing disk storage bloat.
  - Registered with `CacheService.registerPurgeHandler` and `SignOutCleanupRegistry` to immediately empty on user sign-out.
- **Memory Optimization (OOM Prevention)**:
  - `CachedNetworkImage` with strict bounds (`memCacheWidth`, `memCacheHeight` clamped to screen viewport) prevents out-of-memory crashes.
  - `VideoPool` streams video on-demand, caching at most 2 video controllers in memory and disposing controllers on viewer exit.

### 3. Internships Board (`features/core/internships/`)
- **Infrequent Mutation Delta Sync**:
  - Internships are published/edited 1–2 times per day by campus admins.
  - Delta query: `.where('updatedAt', isGreaterThan: lastSearchTime)`.
  - In-memory TTL of 30 minutes; persists catalog locally so students browse offline instantly.

### 4. Alumni Directory & Success Stories (`features/core/alumni/`)
- **Unified Delta Sync (`lastSearchTime`)**:
  - Success stories and alumni profiles are high-quality editorial content that changes infrequently (1–2 times a month).
  - Uses `sp_sync_last_search_alumni` to track delta updates: `.where('updatedAt', isGreaterThan: bufferTime)`.
  - Costs **only 1 read** for the entire directory when nothing was updated.
  - In-memory TTL of **24 hours**; local disk persistence with native SQLite offline cache.
  - Career path filtering (`CareerPath.all`, `tech`, `entrepreneurship`, etc.) performed **100% in-memory in Dart**.

### 5. User Profiles & Author References (Massive Read Reduction)
One of the most common causes of Firestore billing spikes is fetching user profiles for every item in a list (posts, comments, community members, chat messages):
- **Denormalization Pattern**:
  - In posts, comments, stories, and chat messages, always embed lightweight author snapshot fields:
    ```json
    {
      "authorId": "uid_123",
      "authorName": "Syed Shayan",
      "authorAvatarUrl": "https://storage.googleapis.com/.../avatar.webp"
    }
    ```
  - **Zero extra reads**: Rendering a list of 50 posts requires 50 reads total, not $50 + 50 = 100$ reads!
- **In-Memory User Cache (`Map<String, UserModel>`)**:
  - For screens requiring full user profile sheets (e.g., Member Directory, Profile tap), cache loaded profiles in `UserMemoryCache`.
  - If 10 comments or messages are by the same user, the database is queried only once.
- **Current User Profile**:
  - Loaded once on authentication boot, stored in global auth/user state (`UserState`).
  - Updated via local write-through on profile edit. Never maintain an unthrottled real-time snapshot listener on the user doc.

### 6. Real-Time Chats & Messaging (`features/core/chat/`)
- **Bounded Real-Time Stream (Last 30 Messages Only)**:
  - Stream query: `.collection('messages').orderBy('createdAt', descending: true).limit(30).snapshots()`.
  - Never listen to the entire chat history.
- **One-Time Cursor Queries for Historical Scroll**:
  - When scrolling up in chat, load older messages with one-time `get()` queries (`.startAfterDocument(lastDoc).limit(30)`).
  - Do NOT expand the real-time listener bounds when scrolling backward.
- **Conversation Summary Document**:
  - `conversations/{id}` stores summary metadata: `lastMessageText`, `lastSenderId`, and `lastMessageTime`.
  - The Chat Inbox screen listens only to `conversations.where('memberIds', arrayContains: currentUserId)`. Rendering the inbox costs 1 read per active conversation, rather than querying message subcollections.
- **Subscription Lifecycle Discipline**:
  - All Firestore stream subscriptions MUST be cancelled immediately when the user navigates away (`_ScreenState.dispose()` or Cubit close).

### 7. Campus Feed & Discussions (`features/core/feed/`)
- **Cursor-Based Pagination (`PaginatedList<PostModel>`)**:
  - Paginate in chunks of 20 with `.startAfterDocument(cursor)`.
- **Counters & Optimistic Reactions**:
  - Like count and comment count are numeric fields on the post document.
  - User liking a post toggles local state immediately (optimistic UI) and writes to `posts/{id}/likes/{uid}` in the background. Does not re-fetch the post document.

### 8. Static University Master Data
- Campus departments, degree programs, campus buildings, and community categories:
  - Seeded in local JSON assets and supplemented with a 7-day TTL cache or Firebase Remote Config.
  - Zero regular Firestore queries.

---

## 🏛️ Architectural Placement: Where Caching & Mutations Strictly Belong

A frequent architectural question in feature development is:  
**"Why was caching in Internships placed in `services/service.dart`, and where should caching, edit, and delete operations strictly live?"**

### 1. Legacy vs. Modernized Feature Context
* **Modernized Domains (`communities`, `alumni`)**:  
  Migrated to the 4-part **Repository Pattern** (`repositories/<feature>_repo.dart`). Their caching, delta queries, and write-through evictions are cleanly coordinated in the repository.
* **Legacy Domains (`internships`, `events`)**:  
  Originally authored with a monolithic `services/service.dart` consumed directly by GetX controllers. Caching was placed inside `service.dart` as an interim step to deliver immediate Firebase read reductions without waiting for a full architecture rewrite.
* **Target Invariant**:  
  When migrating legacy domains, caching and mutation coordination **must be moved out of `services/` and into `repositories/<feature>_repo.dart`**.

---

### 2. The Repository Layer: The Single Best Place for Caching

In Clean Architecture and Beat Scroll conventions, the **Repository Layer (`repositories/<feature>_repo.dart`)** is the single source of truth for domain data:

```
┌─────────────────────────────────────────────────────────────────┐
│ 1. View / Screen State (_state.dart)                            │
│    Captures user action (pull-to-refresh, button tap)           │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Calls Cubit / Controller
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│ 2. Viewmodel / Cubit (cubit.dart)                               │
│    Manages UI state (loading, error, filtered view)             │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Calls FeatureRepo.ins.fetch()
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│ 3. Repository Facade (repositories/<feature>_repo.dart)        │
│    ⭐ GOLD STANDARD FOR CACHING & WRITE-THROUGH                 │
│    - Coordinates Tier 1 (TtlCache in memory: 0ms)               │
│    - Coordinates Tier 2 (Option A: Firestore SQLite Disk)       │
│    - Coordinates Tier 3 (Delta query on cache miss/expiration)  │
│    - Keeps data providers dumb and viewmodels clean             │
└───────────────────────────────┬─────────────────────────────────┘
                                │ Delegates raw network I/O
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│ 4. Data Provider (_<feature>_data_provider.dart)                │
│    "Dumb" I/O layer: executes raw Firestore SDK calls &         │
│    translates errors to Fault subtypes                          │
└─────────────────────────────────────────────────────────────────┘
```

#### Why Caching MUST NOT Live in Viewmodels or Services:
* ❌ **NOT in Viewmodels (Cubits/Controllers)**: If caching lived in a screen controller, navigating to another screen (e.g. from Directory to Detail or Admin) would mean the other screen cannot access the cached list and must make redundant network calls. Viewmodels must only manage ephemeral UI state.
* ❌ **NOT in low-level Services or DataProviders**: Data providers must remain "dumb" I/O workers that execute database queries and wrap exceptions in `Fault`. Mixing cache expiration policies and memory maps into low-level Firestore calls violates Single Responsibility.

---

### 3. The 3-Step Mutation Architecture (Create, Edit, Delete)

Mutations must always follow this strict 3-step pipeline:

#### Step 1: In the Viewmodel / Cubit ➔ *Optimistic UI Update*
```dart
// viewmodel/cubit.dart
Future<void> deleteItem(String id) async {
  final previousState = state.items;
  
  // 1. Instant 0ms feedback: remove from UI immediately
  emit(state.copyWith(items: state.items.where((i) => i.id != id).toList()));

  try {
    // 2. Delegate to Repository
    await FeatureRepo.ins.deleteItem(id);
  } catch (fault) {
    // 3. Rollback UI on network/server failure
    emit(state.copyWith(items: previousState));
    UIFlash.error(fault.message);
  }
}
```

#### Step 2: In the Repository Facade ➔ *Write-Through Cache Eviction*
```dart
// repositories/<feature>_repo.dart
Future<void> deleteItem(String id) async {
  // 1. Tell backend to persist deletion
  await _<Feature>Provider.deleteItem(id);

  // 2. Evict/Update in Tier 1 in-memory cache immediately
  _catalogCache.get('all')?.removeWhere((item) => item.id == id);
  _detailCache.invalidate(id);
}
```

#### Step 3: In the Data Provider ➔ *Raw Cloud Firestore Execution*
```dart
// repositories/<feature>_data_provider.dart
static Future<void> deleteItem(String id) async {
  try {
    await _collectionRef.doc(id).update({
      'isDeleted': true,
      'isActive': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  } on FirebaseException catch (e, st) {
    throw FirebaseFault.fromFirebase(e, st);
  } catch (e, st) {
    if (e is Fault) rethrow;
    throw UnknownFault('Failed to delete item: $e', st);
  }
}
```

---

### 4. Legacy Migration Blueprint (`internships` & `events`)

When refactoring `internships` and `events` from legacy `services/service.dart` into the 4-part repository pattern:

1. **Create `lib/features/core/<feature>/repositories/`**:
   * `<feature>_repo.dart`: Public singleton facade (`<Feature>Repo.ins`). Owns `_catalogCache = TtlCache(...)`, `_detailCache = TtlCache(...)`, and delta query coordination.
   * `<feature>_data_provider.dart`: `part of '<feature>_repo.dart';`. Contains private `_<Feature>Provider` talking to `_firestore.collection(...)` and throwing `Fault`.
   * `<feature>_parser.dart`: `part of '<feature>_repo.dart';`. Pure data mappings and deserialization.
   * `<feature>_mocks.dart`: `part of '<feature>_repo.dart';`. Offline fixtures for fast local development and unit tests.
2. **Deprecate & Delete `services/service.dart`**:
   * Move all Firestore read/write logic into `_<Feature>Provider`.
   * Move in-memory caching logic into `<Feature>Repo`.
3. **Migrate Controllers/Cubits**:
   * Replace `_service.fetch...()` calls with `FeatureRepo.ins.fetch...()`.
   * Wire optimistic mutations with error rollbacks.

---

## 🛠️ Implementation Blueprint

### File Layout
```
lib/
├── services/
│   └── cache/
│       ├── ttl_cache.dart             # Generic In-Memory TTL Cache container
│       ├── cache_policy.dart          # CachePolicy (cacheFirst, networkFirst, delta)
│       ├── local_store_service.dart   # SharedPreferences persistence wrapper for timestamps & JSON
│       └── user_memory_cache.dart     # In-memory author/user profile LRU cache
└── features/core/communities/
    └── repositories/
        ├── communities_repo.dart      # Facade coordinating cache + data provider
        ├── communities_data_provider.dart # Firestore queries (with delta search)
        └── communities_parser.dart    # Mapping & delta list merging
```

### Core API Signatures

```dart
// lib/services/cache/ttl_cache.dart
class TtlCache<K, V> {
  V? get(K key);
  void set(K key, V value, {Duration? ttl});
  void invalidate(K key);
  void clear();
  static void clearAll();
}

// In Data Provider:
static Future<DeltaResult<CommunityModel>> fetchCommunitiesDelta({
  DateTime? lastSearchTime,
});
```

---

## ✅ Feature Implementation Checklist

Before rolling out delta caching to any feature domain:
- [ ] Add `updatedAt` (`FieldValue.serverTimestamp()`) and `isDeleted` (`bool`) to the Firestore schema and domain entity model.
- [ ] Verify Firestore index on `updatedAt ASC` exists for delta queries.
- [ ] Implement `TtlCache` in the repository facade for instant in-session tab hits.
- [ ] Implement `lastSearchTime` persistence in `LocalStoreService`.
- [ ] Wire `Pull-to-Refresh` (`RefreshIndicator`) to bypass `lastSearchTime` and force a full re-sync.
- [ ] Implement write-through optimistic updates on local mutations (Create / Edit / Join / Leave).
- [ ] Hook into `AuthCubit.logout()` to execute `CacheService.clearAll()` on sign-out or campus switch.
- [ ] Add unit tests verifying:
  - Cache hit returns local data with 0 repository network calls.
  - Delta updates merge correctly with existing cached items.
  - Soft-deleted items are pruned from the list.
  - Session logout clears all in-memory and persisted sync data.

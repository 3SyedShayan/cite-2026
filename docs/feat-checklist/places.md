# Nearby Study Places, Favourites & Reviews — Feature Checklist

- [x] Domain utilities (`NustLocationConfig`, `DistanceCalculator`, `PlaceCategoryClassifier`) implemented as pure, deterministic Dart classes
- [x] Domain models (`StudyPlace`, `UserLocation`, `FavouritePlace`, `PlaceReview`) use `@freezed` + `json_serializable` (`build_runner` run cleanly)
- [x] Firestore collections registered in `lib/services/firebase/collections.dart` (`Collections.users`, `Collections.favourites`, `Collections.reviews`) with composite index in `firestore.indexes.json`
- [x] `LocationService` wraps `geolocator` checks (`serviceDisabled`, `permissionDenied`, `permissionDeniedForever`) and pins verified coordinates to NUST University (`33.645572, 72.990344`) in `kDebugMode` while using live device GPS in release builds
- [x] `PlacesRepo` sends coordinates and selected category (`includedTypes` + targeted query) to Google Places API (New) via `BaseApi`, `TtlCache` (10m), `SharedPreferences` offline fallback, and `AppPerformance.trace`
- [x] `FavouritesRepo` and `ReviewsRepo` catch SDK exceptions and throw typed `Fault` subtypes, using `runOptimisticWrite`
- [x] `PlacesCubit`, `FavouritesCubit`, and `ReviewsCubit` use `BlocState<T>`, `Equatable` with complete `props`, `SignOutCleanupRegistry`, and `AnalyticsService`
- [x] Screens (`PlacesScreen`, `PlaceDetailScreen`, `FavouritesScreen`) use `Screen`, `App.init(context)`, `AppTheme.c.*`, `AppText.*`, `Space.*`, `AppShimmer` + `AnimatedSwitcher(duration: AppProps.medium)`
- [x] API keys stored strictly in gitignored `.env.local.json`, `android/local.properties`, and `ios/Flutter/Secrets.xcconfig` (zero tracked hardcoded keys)
- [x] Unit tests and widget tests added under `test/features/core/{places,favourites,reviews}/`
- [x] `flutter analyze` and `flutter test` pass with 0 issues

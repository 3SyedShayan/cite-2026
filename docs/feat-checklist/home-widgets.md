# Home Screen Widgets Checklist

Feature: `lib/features/support/home_widgets/` (`DetoxMotivationWidget` + `DetoxQuoteWidget`)

## Architecture & Sync
- [x] Tier B support module with direct imports (zero barrel files)
- [x] `MotivationWidgetSnapshot` persists `detox_*` keys via `home_widget`
- [x] `HomeWidgetService` deduplicates writes (excludes `tickNow` ticks), schedules Android midnight updates, and resets on sign-out via `SignOutCleanupRegistry`
- [x] `HomeWidgetSyncListener` mounted in `HomeScreen` bridges `AuthCubit`, `FocusCubit`, `RewardsCubit`, and `SettingsCubit`

## Native Platforms
- [x] Android `DetoxMotivationWidgetProvider` & `DetoxQuoteWidgetProvider` with light/dark `widget_colors.xml`, `HomeWidgetLaunchIntent`, and `HomeWidgetBackgroundIntent` quote shuffle
- [x] iOS `DetoxWidgets` WidgetKit extension target (`group.com.example.cite2026`), live session countdown (`Text(..., style: .timer)`), Lock Screen `accessoryRectangular`, and iOS 17+ `NextQuoteIntent`

## Verification
- [x] Unit tests for `MotivationQuotes` and `HomeWidgetService`
- [x] Widget test for Settings `HOME SCREEN WIDGETS` section
- [x] `dart analyze`, `flutter test`, `flutter build apk --debug`, and `flutter build ios --simulator --no-codesign`

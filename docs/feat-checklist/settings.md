# Feature Checklist — Settings & Theme (`settings`)

- [x] `AppSettings` Freezed model (`themeMode`, `dailyGoalMinutes`, `remindersEnabled`, `weekStartMonday`, `progressRange`)
- [x] Warm Cream Light & Warm Charcoal Dark theme tokens (`_colors.dart`, `_theme_model.dart`, `_theme_data.dart`, `_material.dart`, `_typography.dart`) + `Bricolage` & `Hanken` fonts
- [x] `SettingsRepo` persists `themeMode` across `clearLocalPreferences()` on sign-out and syncs user preferences to `users/{uid}`
- [x] `MaterialApp` wired to live `ThemeMode` via `BlocSelector<SettingsCubit, SettingsState, ThemeMode>`
- [x] `SettingsScreen` renders `_AccountCard` (with `SafeCachedAvatar`), `_ThemeModeSection`, `_DailyGoalSection`, and `_PreferencesSection`
- [x] Unit tests for `SettingsCubit` theme persistence and sign-out preservation

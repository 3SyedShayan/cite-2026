# Feature Checklist — Settings & Theme (`settings`)

- [x] `AppSettings` Freezed model (`themeMode`, `dailyGoalMinutes`, `focusAlertsEnabled`, `dailyGoalReminderEnabled`, `dailyGoalReminderHour`, `dailyGoalReminderMinute`, `weekStartMonday`, `progressRange`)
- [x] Warm Cream Light & Warm Charcoal Dark theme tokens (`_colors.dart`, `_theme_model.dart`, `_theme_data.dart`, `_material.dart`, `_typography.dart`) + `Bricolage` & `Hanken` fonts
- [x] `SettingsRepo` persists `themeMode` across `clearLocalPreferences()` on sign-out and syncs user preferences to `users/{uid}`
- [x] `MaterialApp` wired to live `ThemeMode` via `BlocSelector<SettingsCubit, SettingsState, ThemeMode>` and syncs `focusAlertsEnabled` to `FocusCubit`
- [x] `SettingsScreen` renders `_AccountCard` (with `SafeCachedAvatar`), `_ThemeModeSection`, `_DailyGoalSection`, `UniversityDropdownTile`, `_NotificationsSection` (focus completion toggle + daily study goal reminder toggle & time picker), and `_PreferencesSection`
- [x] Unit & widget tests for `SettingsCubit` and `SettingsScreen` notification controls

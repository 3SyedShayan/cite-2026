# Feature Checklist — Progress & Heatmap (`progress`)

- [x] `ProgressRange` (`1m`, `3m`, `6m`) ported and persisted via `SettingsCubit`
- [x] `AppActivityHeatmap` shared widget ported under `lib/shared/widgets/design/heatmap/`
- [x] `ProgressScreen` derives 0..4 heatmap levels from `FocusCubit` sessions vs `dailyGoalMinutes`
- [x] Shimmer skeleton (`_ProgressShimmer`) and empty state (`_ProgressEmptyBody`) wrapped in `AnimatedSwitcher(duration: AppProps.medium)`
- [x] `StreakCalculator` uses local calendar date keys (`YYYY-MM-DD`)

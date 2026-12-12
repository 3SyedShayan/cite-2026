# Feature Checklists — Detox

Add a checklist markdown file here for each domain feature to track completion criteria and verification.

## Active Checklists

- [Authentication (`auth.md`)](auth.md)
- [Focus Timer (`focus.md`)](focus.md)
- [Progress & Heatmap (`progress.md`)](progress.md)
- [Rewards & Weekly Leaderboard (`rewards.md`)](rewards.md)
- [Settings & Theme (`settings.md`)](settings.md)
- [Home Screen Widgets (`home-widgets.md`)](home-widgets.md)
- [Nearby Study Places, Favourites & Reviews (`places.md`)](places.md)

---

## Feature Checklist Template

When creating a new feature `<feature>.md` in `docs/feat-checklist/`:

- [ ] Domain models use `@freezed` + `json_serializable` (run `dart run build_runner build --delete-conflicting-outputs`)
- [ ] Collections registered in `lib/services/firebase/collections.dart` (no raw strings)
- [ ] Repository catches SDK exceptions and throws typed `Fault` subtypes
- [ ] Cubit uses `BlocState<T>` and `Equatable` with complete `props`
- [ ] Screens use `Screen`, `App.init(context)`, `AppTheme.c.*`, `AppText.*`, `Space.*`
- [ ] Loading states use `AppShimmer` + `AnimatedSwitcher(duration: AppProps.medium)`
- [ ] Unit tests for repository/cubit and widget tests for screens added under `test/`
- [ ] `flutter analyze` and `flutter test` pass with 0 issues

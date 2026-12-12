part of 'splash.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  _ScreenState(BuildContext context) {
    unawaited(_init(context));
  }

  Future<void> _init(BuildContext context) async {
    final splashDelay = Future<void>.delayed(AppProps.normal);

    final authCubit = AuthCubit.c(context);
    final favouritesCubit = FavouritesCubit.c(context);
    final focusCubit = FocusCubit.c(context);
    final rewardsCubit = RewardsCubit.c(context);
    final settingsCubit = SettingsCubit.c(context);
    final user = authCubit.state.user;

    if (user != null) {
      unawaited(favouritesCubit.startObserving(user.uid));
      unawaited(focusCubit.startObserving(user.uid));
      unawaited(rewardsCubit.startObserving(user.uid));
      final settingsFuture = settingsCubit.startObserving(user.uid);
      await Future.wait([
        splashDelay,
        settingsFuture.timeout(
          const Duration(seconds: 2),
          onTimeout: () => settingsCubit.state.settings,
        ),
      ]);
      appStartupStopwatch?.stop();
      try {
        await appStartupTrace?.stop();
      } catch (_) {}
      final initialWidgetDest = await HomeWidgetService.ins
          .consumeInitialDestination()
          .timeout(const Duration(milliseconds: 500), onTimeout: () => null);
      if (initialWidgetDest != null) {
        unawaited(
          AnalyticsService.ins.logEvent('home_widget_opened', {
            'target_tab': initialWidgetDest.name,
            'cold_start': true,
          }),
        );
      }
      if (!context.mounted) return;
      unawaited(
        AppRoutes.home.pushAndClear(
          context,
          arguments: initialWidgetDest?.tabIndex ?? 0,
        ),
      );
    } else {
      await splashDelay;
      appStartupStopwatch?.stop();
      try {
        await appStartupTrace?.stop();
      } catch (_) {}
      if (!context.mounted) return;
      unawaited(AppRoutes.login.pushAndClear(context));
    }
  }
}

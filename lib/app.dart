import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/bindings/app_core_binding.dart';
import 'package:detox/core/services/analytics_service.dart';
// bloc-imports-start
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/places/viewmodel/cubit.dart';
import 'package:detox/features/core/reviews/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
// bloc-imports-end
import 'package:detox/features/support/connectivity/views/widgets/network_connectivity_overlay.dart';
import 'package:detox/router/router.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/services/logging/route_logger.dart';

class MainMobileApp extends StatelessWidget {
  const MainMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ...AppCoreBinding.providers,
        // bloc-initiate-start
        BlocProvider(create: (_) => AuthCubit()),
        BlocProvider(create: (_) => SettingsCubit()),
        BlocProvider(create: (_) => FocusCubit()),
        BlocProvider(create: (_) => RewardsCubit()),
        BlocProvider(create: (_) => LeaderboardCubit()),
        BlocProvider(create: (_) => PlacesCubit()),
        BlocProvider(create: (_) => FavouritesCubit()),
        BlocProvider(create: (_) => ReviewsCubit()),
        // bloc-initiate-end
      ],
      child: const _AppShell(),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> with WidgetsBindingObserver {
  final RouteLogger _routeLogger = RouteLogger();

  /// Tracks when the app entered the foreground so we can log total
  /// foreground duration when the app goes to background.
  DateTime? _foregroundStart;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foregroundStart = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        FocusCubit.c(context).setFocusAlertsEnabled(
          SettingsCubit.c(context).state.settings.focusAlertsEnabled,
        ),
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      _foregroundStart = DateTime.now();
      unawaited(FocusCubit.c(context).onAppResumed());
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      FocusCubit.c(context).onAppPaused();
      if (state == AppLifecycleState.paused && _foregroundStart != null) {
        final ms = DateTime.now().difference(_foregroundStart!).inMilliseconds;
        unawaited(
          context.read<AnalyticsService>().logEvent('app_foreground_time', {
            'duration_ms': ms,
          }),
        );
        _foregroundStart = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final analytics = context.read<AnalyticsService>();

    return BlocListener<SettingsCubit, SettingsState>(
      listenWhen: (prev, curr) =>
          prev.settings.focusAlertsEnabled != curr.settings.focusAlertsEnabled,
      listener: (context, settingsState) {
        unawaited(
          FocusCubit.c(context).setFocusAlertsEnabled(
            settingsState.settings.focusAlertsEnabled,
          ),
        );
      },
      child: BlocSelector<SettingsCubit, SettingsState, ThemeMode>(
        selector: (s) => AppTheme.parseMode(s.settings.themeMode),
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'Detox',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: materialLightTheme,
            darkTheme: materialDarkTheme,
            navigatorKey: navigator,
            scaffoldMessengerKey: scaffoldMessengerKey,
            routes: appRoutes,
            onGenerateRoute: onGenerateRoutes,
            initialRoute: AppRoutes.splash,
            navigatorObservers: [
              _routeLogger,
              analytics.observer,
            ],
            builder: (context, child) {
              App.init(context);
              return NetworkConnectivityOverlay(
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}

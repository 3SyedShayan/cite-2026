import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/core/bindings/app_core_binding.dart';
import 'package:beat_scroll/core/services/analytics_service.dart';
// bloc-imports-start
// bloc-imports-end
import 'package:beat_scroll/features/support/connectivity/views/widgets/network_connectivity_overlay.dart';
import 'package:beat_scroll/router/router.dart';
import 'package:beat_scroll/router/routes.dart';
import 'package:beat_scroll/services/logging/route_logger.dart';

class MainMobileApp extends StatelessWidget {
  const MainMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ...AppCoreBinding.providers,
        // bloc-initiate-start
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
    } else if (state == AppLifecycleState.paused && _foregroundStart != null) {
      final ms = DateTime.now().difference(_foregroundStart!).inMilliseconds;
      unawaited(
        context.read<AnalyticsService>().logEvent('app_foreground_time', {
          'duration_ms': ms,
        }),
      );
      _foregroundStart = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final analytics = context.read<AnalyticsService>();

    return MaterialApp(
      title: 'Beat Scroll',
      debugShowCheckedModeBanner: false,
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
  }
}

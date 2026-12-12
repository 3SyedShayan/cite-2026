import 'package:flutter/material.dart';
import 'package:detox/features/core/auth/views/login/login.dart';
import 'package:detox/features/core/favourites/views/favourites/favourites.dart';
import 'package:detox/features/core/home/views/home/home.dart';
import 'package:detox/features/core/leaderboard/views/leaderboard/leaderboard.dart';
import 'package:detox/features/core/places/models/study_place.dart';
import 'package:detox/features/core/places/views/place_detail/place_detail.dart';
import 'package:detox/features/core/rewards/views/points_history/points_history.dart';
import 'package:detox/features/core/splash/views/splash/splash.dart';
import 'package:detox/features/support/settings/views/settings/settings.dart';

import 'routes.dart';

final navigator = GlobalKey<NavigatorState>();
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

final appRoutes = <String, WidgetBuilder>{
  AppRoutes.splash: (_) => const SplashScreen(),
  AppRoutes.login: (_) => const LoginScreen(),
  AppRoutes.settings: (_) => const SettingsScreen(),
  AppRoutes.pointsHistory: (_) => const PointsHistoryScreen(),
  AppRoutes.leaderboard: (_) => const LeaderboardScreen(),
  AppRoutes.favourites: (_) => const FavouritesScreen(),
};

Route<dynamic>? onGenerateRoutes(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.home:
      final initialTab = settings.arguments is int ? settings.arguments as int : 0;
      return FadeRoute(
        child: HomeScreen(initialTabIndex: initialTab),
        settings: settings,
      );
    case AppRoutes.placeDetail:
      final place = settings.arguments;
      if (place is StudyPlace) {
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PlaceDetailScreen(place: place),
        );
      }
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const FavouritesScreen(),
      );
    default:
      return null;
  }
}

class FadeRoute extends PageRouteBuilder {
  final Widget child;

  @override
  final RouteSettings settings;

  FadeRoute({required this.child, required this.settings})
    : super(
        settings: settings,
        pageBuilder: (context, ani1, ani2) => child,
        transitionsBuilder: (context, ani1, ani2, child) {
          return FadeTransition(opacity: ani1, child: child);
        },
      );
}

/// A bottom-to-top slide route (slides back down on dismiss).
class SlideUpRoute extends PageRouteBuilder {
  final Widget child;

  @override
  final RouteSettings settings;

  SlideUpRoute({required this.child, required this.settings})
    : super(
        settings: settings,
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (context, ani1, ani2) => child,
        transitionsBuilder: (context, ani1, ani2, child) {
          final curved = CurvedAnimation(
            parent: ani1,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          );
        },
      );
}

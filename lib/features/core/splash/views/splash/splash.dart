import 'dart:async';

import 'package:flutter/material.dart';
import 'package:beat_scroll/configs/configs.dart';
import 'package:beat_scroll/core/bootstrap/bootstrap.dart';
import 'package:beat_scroll/router/routes.dart';
import 'package:beat_scroll/shared/widgets/core/screen/screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_finishBootstrapAndNavigate());
    });
  }

  Future<void> _finishBootstrapAndNavigate() async {
    appStartupStopwatch?.stop();
    try {
      await appStartupTrace?.stop();
    } catch (_) {}

    await Future<void>.delayed(AppProps.normal);
    if (!mounted) return;
    unawaited(AppRoutes.home.pushAndClear(context));
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      child: Center(
        child: Padding(
          padding: Space.a.t24,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: Space.a.t20,
                decoration: BoxDecoration(
                  color: AppTheme.c.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.bolt_rounded,
                  size: 40,
                  color: AppTheme.c.primary,
                ),
              ),
              Space.y.t20,
              Text(
                'Beat Scroll',
                style: AppText.h1b.cl(AppTheme.c.text),
              ),
              Space.y.t08,
              Text(
                'Initializing application...',
                style: AppText.b2.cl(AppTheme.c.subText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

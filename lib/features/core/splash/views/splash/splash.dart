import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/bootstrap/bootstrap.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/favourites/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/home_widgets/services/home_widget_service.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';

part '_state.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (ctx) => _ScreenState(ctx),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    _ScreenState.s(context);

    return Screen(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.c.screenGradient,
        ),
        child: Center(
          child: Padding(
            padding: Space.a.t24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: Space.a.t20,
                  decoration: BoxDecoration(
                    color: AppTheme.c.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 44,
                    color: AppTheme.c.primary,
                  ),
                ),
                Space.y.t20,
                Text(
                  'Detox',
                  style: AppText.h1b.cl(AppTheme.c.text),
                ),
                Space.y.t08,
                Text(
                  'Focus over distraction',
                  style: AppText.b2.cl(AppTheme.c.subText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

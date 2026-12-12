import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/views/focus/focus.dart';
import 'package:detox/features/core/focus/widgets/active_focus_banner.dart';
import 'package:detox/features/core/home/views/dashboard/dashboard.dart';
import 'package:detox/features/core/places/views/places/places.dart';
import 'package:detox/features/core/progress/views/progress/progress.dart';
import 'package:detox/features/core/rewards/widgets/reward_celebration_listener.dart';
import 'package:detox/features/support/home_widgets/widgets/home_widget_sync_listener.dart';
import 'package:detox/router/router.dart';
import 'package:detox/services/notifications/local.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';

part '_state.dart';
part 'widgets/_bottom_nav_bar.dart';
part 'widgets/_nav_bar_item.dart';

class HomeScreen extends StatelessWidget {
  final int initialTabIndex;

  const HomeScreen({super.key, this.initialTabIndex = 0});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (_) => _ScreenState(initialIndex: initialTabIndex),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context, true);

    return Screen(
      bottomNavigationBar: const _BottomNavBar(),
      belowBuilders: [
        const RewardCelebrationListener(),
        HomeWidgetSyncListener(onSelectTab: screenState.selectTab),
      ],
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.c.screenGradient,
        ),
        child: Column(
          children: [
            Expanded(
              child: IndexedStack(
                index: screenState.currentIndex,
                children: [
                  DashboardTab(
                    onStartFocus: () => screenState.selectTab(1),
                  ),
                  if (screenState.isVisited(1))
                    const FocusScreen()
                  else
                    const SizedBox.shrink(),
                  if (screenState.isVisited(2))
                    const ProgressScreen()
                  else
                    const SizedBox.shrink(),
                  if (screenState.isVisited(3))
                    const PlacesScreen()
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
            if (screenState.currentIndex != 1)
              ActiveFocusBanner(
                onTapBanner: () => screenState.selectTab(1),
                onComplete: () => FocusCubit.c(context).completeSession(),
              ),
          ],
        ),
      ),
    );
  }
}

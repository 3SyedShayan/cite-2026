import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/home_widgets/services/home_widget_service.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';

/// Cross-feature coordinator mounted in [HomeScreen] that keeps native home
/// screen widgets in sync with Focus, Rewards, Auth, and Settings state, and
/// routes widget deep links to the requested Home tab.
class HomeWidgetSyncListener extends StatefulWidget {
  final ValueChanged<int> onSelectTab;

  const HomeWidgetSyncListener({
    super.key,
    required this.onSelectTab,
  });

  @override
  State<HomeWidgetSyncListener> createState() => _HomeWidgetSyncListenerState();
}

class _HomeWidgetSyncListenerState extends State<HomeWidgetSyncListener> {
  StreamSubscription<HomeWidgetDestination>? _clickSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_syncFromCubits(context));
    });
    _clickSub = HomeWidgetService.ins.destinationStream.listen(
      _handleDestination,
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    unawaited(_clickSub?.cancel());
    super.dispose();
  }

  void _handleDestination(HomeWidgetDestination destination) {
    if (!mounted) return;
    widget.onSelectTab(destination.tabIndex);
    unawaited(
      AnalyticsService.ins.logEvent('home_widget_opened', {
        'target_tab': destination.name,
      }),
    );
  }

  Future<void> _syncFromCubits(BuildContext context) {
    final authState = AuthCubit.c(context).state;
    final focusState = FocusCubit.c(context).state;
    final rewardsState = RewardsCubit.c(context).state;
    final settingsState = SettingsCubit.c(context).state;

    return HomeWidgetService.ins.syncFromState(
      isSignedIn: authState.user != null,
      focusState: focusState,
      rewardsState: rewardsState,
      settings: settingsState.settings,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listenWhen: (prev, curr) => prev.user?.uid != curr.user?.uid,
          listener: (context, _) => unawaited(_syncFromCubits(context)),
        ),
        BlocListener<FocusCubit, FocusState>(
          listenWhen: (prev, curr) =>
              prev.sessions != curr.sessions ||
              prev.activeSession != curr.activeSession,
          listener: (context, _) => unawaited(_syncFromCubits(context)),
        ),
        BlocListener<RewardsCubit, RewardsState>(
          listenWhen: (prev, curr) =>
              prev.profile != curr.profile ||
              prev.levelInfo != curr.levelInfo ||
              prev.dailyQuests != curr.dailyQuests,
          listener: (context, _) => unawaited(_syncFromCubits(context)),
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (prev, curr) =>
              prev.settings.dailyGoalMinutes !=
                  curr.settings.dailyGoalMinutes ||
              prev.settings.themeMode != curr.settings.themeMode,
          listener: (context, _) => unawaited(_syncFromCubits(context)),
        ),
      ],
      child: const SizedBox.shrink(),
    );
  }
}

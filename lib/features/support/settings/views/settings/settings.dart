import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/widgets/university_dropdown_tile.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/support/home_widgets/domain/motivation_quotes.dart';
import 'package:detox/features/support/home_widgets/services/home_widget_service.dart';
import 'package:detox/features/support/settings/models/app_settings.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/services/notifications/local.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/core/header/app_page_header.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/avatar/safe_cached_avatar.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';

part '_state.dart';
part 'widgets/_account_card.dart';
part 'widgets/_daily_goal_section.dart';
part 'widgets/_home_widgets_section.dart';
part 'widgets/_notifications_section.dart';
part 'widgets/_preferences_section.dart';
part 'widgets/_theme_mode_tile.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ChangeNotifierProvider<_ScreenState>(
      create: (_) => _ScreenState(),
      child: const _Body(),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context);

    return Screen(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.c.screenGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader.page(title: 'Settings'),
              Expanded(
                child: BlocBuilder<AuthCubit, AuthState>(
                  builder: (context, authState) {
                    final user = authState.user;
                    final uid = user?.uid;

                    return BlocBuilder<SettingsCubit, SettingsState>(
                      builder: (context, settingsState) {
                        final settings = settingsState.settings;

                        return ListView(
                          padding: Space.h.t20,
                          children: [
                            Space.y.t08,
                            _AccountCard(
                              userEmail: user?.email,
                              displayName: user?.displayName,
                              photoUrl: user?.photoUrl,
                              syncState: authState.syncState,
                              onSignOut: () => screenState.signOut(context),
                            ),
                            Space.y.t20,
                            _ThemeModeSection(
                              themeMode: settings.themeMode,
                              onChanged: (mode) =>
                                  SettingsCubit.c(context).setThemeMode(mode),
                            ),
                            Space.y.t20,
                            _DailyGoalSection(
                              dailyGoalMinutes: settings.dailyGoalMinutes,
                              onGoalChanged: (minutes) => SettingsCubit.c(
                                context,
                              ).setDailyGoalMinutes(minutes, uid),
                            ),
                            Space.y.t20,
                            const UniversityDropdownTile(),
                            Space.y.t20,
                            _NotificationsSection(
                              settings: settings,
                              onToggleFocusAlerts: (enabled) => screenState
                                  .toggleFocusAlerts(context, enabled),
                              onToggleDailyGoalReminder: (enabled) =>
                                  screenState.toggleDailyGoalReminder(
                                    context,
                                    enabled,
                                  ),
                              onPickDailyGoalReminderTime: () => screenState
                                  .pickDailyGoalReminderTime(context),
                            ),
                            Space.y.t20,
                            _PreferencesSection(
                              settings: settings,
                              uid: uid,
                            ),
                            Space.y.t20,
                            const _HomeWidgetsSection(),
                            if (kDebugMode) ...[
                              Space.y.t20,
                              const _DebugRewardsSection(),
                            ],
                            Space.y.t24,
                            Center(
                              child: Text(
                                'Detox',
                                style: AppText.l1.cl(AppTheme.c.inkMuted),
                              ),
                            ),
                            Space.y.t24,
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DebugRewardsSection extends StatelessWidget {
  const _DebugRewardsSection();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DEBUG TOOLS',
          style: AppText.l1b
              .cl(AppTheme.c.inkFaint)
              .copyWith(letterSpacing: 1.2),
        ),
        Space.y.t12,
        Container(
          padding: Space.a.t16,
          decoration: AppProps.cardSpecDecoration(),
          child: Column(
            children: [
              AppButton(
                label: 'Simulate +100 XP',
                icon: Icons.bug_report_rounded,
                style: .creamy,
                size: .small,
                mainAxisSize: .max,
                onTap: () {
                  unawaited(
                    RewardsCubit.c(context).simulateDebugReward(points: 100),
                  );
                  SnackbarService.instance.showSuccess(
                    'Granted +100 debug XP!',
                    context: context,
                  );
                },
              ),
              Space.y.t08,
              AppButton(
                label: 'Test Daily Goal Notification',
                icon: Icons.notifications_rounded,
                style: .creamy,
                size: .small,
                mainAxisSize: .max,
                onTap: () async {
                  await LocalNotificationHandler.ins.requestPermissions();
                  await LocalNotificationHandler.ins
                      .triggerDailyGoalReminderNow();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

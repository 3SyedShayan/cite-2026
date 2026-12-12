import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/domain/debug_focus_config.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/widgets/badge_unlock_sheet.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';

/// Cross-feature coordinator mounted in [HomeScreen] that bridges focus session
/// completions -> [RewardsCubit], profile updates -> [LeaderboardCubit], and
/// reward celebrations -> snackbars/modals across all tabs.
class RewardCelebrationListener extends StatefulWidget {
  const RewardCelebrationListener({super.key});

  @override
  State<RewardCelebrationListener> createState() =>
      _RewardCelebrationListenerState();
}

class _RewardCelebrationListenerState extends State<RewardCelebrationListener> {
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncInitialState();
    });
  }

  void _syncInitialState() {
    final focusState = FocusCubit.c(context).state;
    final settingsState = SettingsCubit.c(context).state;
    final rewardsCubit = RewardsCubit.c(context);
    rewardsCubit.syncFromFocusSessions(
      sessions: focusState.sessions,
      dailyGoalMinutes: settingsState.settings.dailyGoalMinutes,
    );

    final uid = AuthCubit.c(context).state.user?.uid;
    final profile = rewardsCubit.state.profile;
    if (uid != null && profile != null) {
      unawaited(
        LeaderboardCubit.c(context).syncCommunity(
          uid: uid,
          communityId: profile.communityId,
          totalWeeklyPoints: profile.weeklyPoints,
          profileWeeklyKey: profile.weeklyKey,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<FocusCubit, FocusState>(
          listenWhen: (prev, curr) => prev.complete != curr.complete,
          listener: (context, focusState) {
            if (!focusState.complete.isSuccess ||
                focusState.complete.data == null) {
              return;
            }
            final record = focusState.complete.data!;
            final dailyGoal =
                SettingsCubit.c(context).state.settings.dailyGoalMinutes;
            final isDebug =
                kEnableDebugFocusTimer &&
                record.plannedMinutes == 1 &&
                record.completedMinutes == 1;

            unawaited(
              RewardsCubit.c(context).onFocusSessionCompleted(
                session: record,
                allSessions: focusState.sessions,
                dailyGoalMinutes: dailyGoal,
                isDebugSession: isDebug,
              ),
            );
          },
        ),
        BlocListener<FocusCubit, FocusState>(
          listenWhen: (prev, curr) => prev.sessions != curr.sessions,
          listener: (context, focusState) {
            final dailyGoal =
                SettingsCubit.c(context).state.settings.dailyGoalMinutes;
            RewardsCubit.c(context).syncFromFocusSessions(
              sessions: focusState.sessions,
              dailyGoalMinutes: dailyGoal,
            );
          },
        ),
        BlocListener<SettingsCubit, SettingsState>(
          listenWhen: (prev, curr) =>
              prev.settings.dailyGoalMinutes != curr.settings.dailyGoalMinutes,
          listener: (context, settingsState) {
            final sessions = FocusCubit.c(context).state.sessions;
            RewardsCubit.c(context).syncFromFocusSessions(
              sessions: sessions,
              dailyGoalMinutes: settingsState.settings.dailyGoalMinutes,
            );
          },
        ),
        BlocListener<RewardsCubit, RewardsState>(
          listenWhen: (prev, curr) =>
              prev.profile?.communityId != curr.profile?.communityId ||
              prev.profile?.weeklyPoints != curr.profile?.weeklyPoints ||
              prev.profile?.weeklyKey != curr.profile?.weeklyKey,
          listener: (context, rewardsState) {
            final uid = AuthCubit.c(context).state.user?.uid;
            final profile = rewardsState.profile;
            if (uid == null || profile == null) return;
            unawaited(
              LeaderboardCubit.c(context).syncCommunity(
                uid: uid,
                communityId: profile.communityId,
                totalWeeklyPoints: profile.weeklyPoints,
                profileWeeklyKey: profile.weeklyKey,
              ),
            );
          },
        ),
        BlocListener<RewardsCubit, RewardsState>(
          listenWhen: (prev, curr) =>
              prev.pendingCelebration != curr.pendingCelebration,
          listener: (context, rewardsState) async {
            final celebration = rewardsState.pendingCelebration;
            if (celebration == null) return;

            final mins = celebration.sessionMinutes;
            final xp = celebration.pointsAwarded;
            if (mins != null && xp > 0) {
              SnackbarService.instance.showSuccess(
                'Logged $mins min focus session · +$xp XP!',
                context: context,
              );
            } else if (mins != null) {
              SnackbarService.instance.showSuccess(
                'Logged $mins min focus session!',
                context: context,
              );
            } else if (xp > 0) {
              SnackbarService.instance.showSuccess(
                '+$xp XP earned!',
                context: context,
              );
            }

            if (celebration.hasModalCelebration && !_sheetOpen) {
              _sheetOpen = true;
              try {
                await showBadgeUnlockSheet(
                  context,
                  grantResult: celebration,
                );
              } finally {
                _sheetOpen = false;
              }
            }

            if (context.mounted) {
              RewardsCubit.c(context).acknowledgeCelebration();
            }
          },
        ),
      ],
      child: const SizedBox.shrink(),
    );
  }
}

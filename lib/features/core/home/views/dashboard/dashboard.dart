import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/widgets/university_rank_card.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/widgets/level_xp_card.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/animations/animated_text.dart';
import 'package:detox/shared/widgets/core/buttons/app_icon_button.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';

class DashboardTab extends StatelessWidget {
  final VoidCallback onStartFocus;

  const DashboardTab({
    super.key,
    required this.onStartFocus,
  });

  String _greetingFor(DateTime now, String? displayName) {
    final hour = now.hour;
    final base = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    final firstName = displayName?.trim().split(RegExp(r'\s+')).firstOrNull;
    if (firstName != null && firstName.isNotEmpty) {
      return '$base, $firstName';
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final now = DateTime.now();

    return Screen(
      scaffoldBackgroundColor: Colors.transparent,
      child: SafeArea(
        child: BlocBuilder<AuthCubit, AuthState>(
          builder: (context, authState) {
            final greeting = _greetingFor(now, authState.user?.displayName);

            return BlocBuilder<SettingsCubit, SettingsState>(
              builder: (context, settingsState) {
                final dailyGoal = settingsState.settings.dailyGoalMinutes;

                return BlocBuilder<FocusCubit, FocusState>(
                  builder: (context, focusState) {
                    if (focusState.fetch.isLoading) {
                      return const _DashboardShimmer();
                    }

                    final todayMinutes = focusState.todayMinutes;
                    final completedCount = focusState.todayCompletedCount;
                    final streak = focusState.streakStats(now);

                    return ListView(
                      padding: Space.h.t20,
                      children: [
                        Space.y.t16,
                        Row(
                          children: [
                            Expanded(
                              child: AppAnimatedText(
                                text: greeting,
                                style: AppText.h1b.cl(AppTheme.c.text),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Space.x.t12,
                            AppIconButton(
                              icon: Icons.settings_rounded,
                              tooltip: 'Settings',
                              onTap: () => AppRoutes.settings.push(context),
                            ),
                          ],
                        ),
                        Space.y.t20,
                        _DailyGoalProgressCard(
                          todayMinutes: todayMinutes,
                          dailyGoalMinutes: dailyGoal,
                          completedCount: completedCount,
                          currentStreak: streak.current,
                        ),
                        Space.y.t16,
                        BlocBuilder<RewardsCubit, RewardsState>(
                          builder: (context, rewardsState) {
                            return LevelXpCard(
                              levelInfo: rewardsState.levelInfo,
                              weeklyPoints: rewardsState.weeklyPointsFor(now),
                              actionLabel: 'History',
                              onActionTap: () =>
                                  AppRoutes.pointsHistory.push(context),
                            );
                          },
                        ),
                        Space.y.t16,
                        const UniversityRankCard(),
                        Space.y.t16,
                        _QuickStartCard(
                          hasActiveSession: focusState.hasActiveSession,
                          onStartFocus: onStartFocus,
                        ),
                        Space.y.t24,
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _DailyGoalProgressCard extends StatelessWidget {
  final int todayMinutes;
  final int dailyGoalMinutes;
  final int completedCount;
  final int currentStreak;

  const _DailyGoalProgressCard({
    required this.todayMinutes,
    required this.dailyGoalMinutes,
    required this.completedCount,
    required this.currentStreak,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final goal = dailyGoalMinutes <= 0 ? 60 : dailyGoalMinutes;
    final progress = (todayMinutes / goal).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final showFlame = StreakCalculator.shouldShowStreakFlame(currentStreak);

    return Container(
      padding: Space.a.t20,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'TODAY\'S STUDY GOAL',
                style: AppText.l1b
                    .cl(AppTheme.c.inkFaint)
                    .copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Container(
                padding: Space.sym(8, 4),
                decoration: BoxDecoration(
                  color: AppTheme.c.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showFlame) ...[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: AppTheme.c.accent,
                      ),
                      Space.x.t04,
                    ],
                    Text(
                      '${currentStreak}d streak',
                      style: AppText.l1b.cl(AppTheme.c.accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Space.y.t16,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$todayMinutes', style: AppText.stat.cl(AppTheme.c.text)),
              Space.x.t04,
              Text(
                '/ $goal min',
                style: AppText.b1.cl(AppTheme.c.subText),
              ),
              const Spacer(),
              Text(
                '$percent%',
                style: AppText.h3b.cl(
                  progress >= 1.0 ? AppTheme.c.success : AppTheme.c.accent,
                ),
              ),
            ],
          ),
          Space.y.t12,
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.c.emptyCell,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1.0 ? AppTheme.c.success : AppTheme.c.accent,
              ),
            ),
          ),
          Space.y.t12,
          Text(
            '$completedCount ${completedCount == 1 ? 'session' : 'sessions'} completed today',
            style: AppText.b2.cl(AppTheme.c.subText),
          ),
        ],
      ),
    );
  }
}

class _QuickStartCard extends StatelessWidget {
  final bool hasActiveSession;
  final VoidCallback onStartFocus;

  const _QuickStartCard({
    required this.hasActiveSession,
    required this.onStartFocus,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      padding: Space.a.t20,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            hasActiveSession ? 'Focus Session Active' : 'Ready to Study?',
            style: AppText.h3b.cl(AppTheme.c.text),
          ),
          Space.y.t08,
          Text(
            hasActiveSession
                ? 'Jump back into your running timer to pause, resume, or complete your session.'
                : 'Start a distraction-free focus timer and build your daily study streak.',
            style: AppText.b2.cl(AppTheme.c.subText),
          ),
          Space.y.t16,
          AppButton(
            label: hasActiveSession ? 'Open Focus Timer' : 'Start Focus Session',
            icon: Icons.timer_rounded,
            style: .primary,
            size: .medium,
            mainAxisSize: .max,
            onTap: onStartFocus,
          ),
        ],
      ),
    );
  }
}

class _DashboardShimmer extends StatelessWidget {
  const _DashboardShimmer();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ListView(
      padding: Space.h.t20,
      children: [
        Space.y.t16,
        Row(
          children: [
            AppShimmer.rectangular(
              width: 190,
              height: 30,
              borderRadius: BorderRadius.circular(8),
            ),
            const Spacer(),
            AppShimmer.circular(radius: 18),
          ],
        ),
        Space.y.t20,
        AppShimmer.rectangular(
          width: double.infinity,
          height: 156,
          borderRadius: BorderRadius.circular(18),
        ),
        Space.y.t20,
        AppShimmer.rectangular(
          width: double.infinity,
          height: 140,
          borderRadius: BorderRadius.circular(18),
        ),
      ],
    );
  }
}

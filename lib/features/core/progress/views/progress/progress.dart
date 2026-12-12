import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/widgets/university_rank_card.dart';
import 'package:detox/features/core/progress/domain/progress_range.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/widgets/badge_grid.dart';
import 'package:detox/features/core/rewards/widgets/daily_quests_card.dart';
import 'package:detox/features/core/rewards/widgets/level_xp_card.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/heatmap/app_activity_heatmap.dart';
import 'package:detox/shared/widgets/design/misc/app_empty_state.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';

part '_state.dart';
part 'widgets/_activity_heatmap_card.dart';
part 'widgets/_momentum_summary_row.dart';
part 'widgets/_progress_empty_body.dart';
part 'widgets/_progress_header.dart';
part 'widgets/_progress_shimmer.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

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
    final screenState = _ScreenState.s(context, true);
    final now = DateTime.now();
    final endDay = DateTime(now.year, now.month, now.day);

    return Screen(
      scaffoldBackgroundColor: Colors.transparent,
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          final settings = settingsState.settings;
          final range = ProgressRange.fromKey(settings.progressRange);
          final startDay = DateTime(
            endDay.year,
            endDay.month,
            endDay.day - (range.days - 1),
          );

          return BlocBuilder<FocusCubit, FocusState>(
            builder: (context, focusState) {
              if (focusState.fetch.isLoading) {
                return AnimatedSwitcher(
                  duration: AppProps.medium,
                  child: const _ProgressShimmer(
                    key: ValueKey('progress_shimmer'),
                  ),
                );
              }

              final sessions = focusState.sessions;
              final dailyMinutes = focusState.dailyMinutesMap;
              final streak = focusState.streakStats(now);

              var activeDaysInRange = 0;
              var totalRangeMinutes = 0;
              for (var i = 0; i < range.days; i++) {
                final day = DateTime(
                  startDay.year,
                  startDay.month,
                  startDay.day + i,
                );
                final mins =
                    dailyMinutes[StreakCalculator.formatDateKey(day)] ?? 0;
                if (mins > 0) {
                  activeDaysInRange += 1;
                  totalRangeMinutes += mins;
                }
              }

              final consistencyPercent =
                  ((activeDaysInRange / range.days) * 100).round().clamp(
                    0,
                    100,
                  );

              return BlocBuilder<RewardsCubit, RewardsState>(
                builder: (context, rewardsState) {
                  return AnimatedSwitcher(
                    duration: AppProps.medium,
                    child: SafeArea(
                      key: const ValueKey('progress_content'),
                      child: sessions.isEmpty
                          ? _ProgressEmptyBody(
                              range: range,
                              startDay: startDay,
                              endDay: endDay,
                              onRangeChanged: (r) =>
                                  screenState.onRangeChanged(context, r),
                              rewardsState: rewardsState,
                              now: now,
                            )
                          : ListView(
                              padding: Space.h.t20,
                              children: [
                                Space.y.t16,
                                _ProgressHeader(
                                  selectedRange: range,
                                  startDay: startDay,
                                  endDay: endDay,
                                  onRangeChanged: (r) =>
                                      screenState.onRangeChanged(context, r),
                                ),
                                Space.y.t16,
                                LevelXpCard(
                                  levelInfo: rewardsState.levelInfo,
                                  weeklyPoints: rewardsState.weeklyPointsFor(now),
                                  actionLabel: 'History',
                                  onActionTap: () =>
                                      AppRoutes.pointsHistory.push(context),
                                ),
                                Space.y.t16,
                                const UniversityRankCard(),
                                Space.y.t16,
                                _MomentumSummaryRow(
                                  consistencyPercent: consistencyPercent,
                                  currentStreak: streak.current,
                                  bestStreak: streak.best,
                                ),
                                Space.y.t16,
                                _ActivityHeatmapCard(
                                  range: range,
                                  today: endDay,
                                  weekStartsMonday: settings.weekStartMonday,
                                  dailyGoalMinutes: settings.dailyGoalMinutes,
                                  dailyMinutes: dailyMinutes,
                                  selectedDay: screenState.selectedDay,
                                  onDayTap: screenState.onDayTap,
                                  onClearSelectedDay:
                                      screenState.clearSelectedDay,
                                ),
                                Space.y.t16,
                                _RangeTotalsCard(
                                  totalMinutes: totalRangeMinutes,
                                  activeDays: activeDaysInRange,
                                  totalDays: range.days,
                                ),
                                Space.y.t16,
                                DailyQuestsCard(
                                  quests: rewardsState.dailyQuests,
                                ),
                                Space.y.t16,
                                BadgeGrid(badges: rewardsState.badges),
                                Space.y.t24,
                              ],
                            ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _RangeTotalsCard extends StatelessWidget {
  final int totalMinutes;
  final int activeDays;
  final int totalDays;

  const _RangeTotalsCard({
    required this.totalMinutes,
    required this.activeDays,
    required this.totalDays,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final hours = totalMinutes ~/ 60;
    final mins = totalMinutes % 60;
    final formattedTotal = hours > 0 ? '${hours}h ${mins}m' : '${mins}m';

    return Container(
      padding: Space.a.t16,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: Space.a.t12,
            decoration: BoxDecoration(
              color: AppTheme.c.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.timer_rounded,
              size: 22,
              color: AppTheme.c.primary,
            ),
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$formattedTotal focused',
                  style: AppText.h3b.cl(AppTheme.c.text),
                ),
                Space.y.t04,
                Text(
                  '$activeDays of $totalDays active study days',
                  style: AppText.b2.cl(AppTheme.c.subText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

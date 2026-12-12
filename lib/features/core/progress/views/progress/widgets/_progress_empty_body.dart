part of '../progress.dart';

class _ProgressEmptyBody extends StatelessWidget {
  final ProgressRange range;
  final DateTime startDay;
  final DateTime endDay;
  final ValueChanged<ProgressRange> onRangeChanged;
  final RewardsState rewardsState;
  final DateTime now;

  const _ProgressEmptyBody({
    required this.range,
    required this.startDay,
    required this.endDay,
    required this.onRangeChanged,
    required this.rewardsState,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return ListView(
      padding: Space.h.t20,
      children: [
        Space.y.t16,
        _ProgressHeader(
          selectedRange: range,
          startDay: startDay,
          endDay: endDay,
          onRangeChanged: onRangeChanged,
        ),
        Space.y.t16,
        LevelXpCard(
          levelInfo: rewardsState.levelInfo,
          weeklyPoints: rewardsState.weeklyPointsFor(now),
          actionLabel: 'History',
          onActionTap: () => AppRoutes.pointsHistory.push(context),
        ),
        Space.y.t16,
        const UniversityRankCard(),
        Space.y.t16,
        const AppEmptyState(
          icon: Icons.insights_rounded,
          title: 'Your Progress Starts Today',
          subtitle:
              'Complete a focus session to start building your study streak and activity heatmap.',
        ),
        Space.y.t16,
        DailyQuestsCard(quests: rewardsState.dailyQuests),
        Space.y.t16,
        BadgeGrid(badges: rewardsState.badges),
        Space.y.t24,
      ],
    );
  }
}

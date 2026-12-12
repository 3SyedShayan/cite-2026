import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/leaderboard/domain/university_catalog.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/widgets/university_picker_sheet.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/router/routes.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

/// Compact card showing the user's current weekly rank in their university,
/// or prompting them to pick a university from [UniversityCatalog].
class UniversityRankCard extends StatelessWidget {
  const UniversityRankCard({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return BlocBuilder<LeaderboardCubit, LeaderboardState>(
      builder: (context, leaderboardState) {
        if (!leaderboardState.hasJoinedCommunity) {
          return _JoinUniversityCard(
            onChoose: () => showUniversityPickerSheet(context),
          );
        }

        final uni = UniversityCatalog.byId(leaderboardState.communityId);
        final summary = leaderboardState.rankSummary;
        final isLoadingRank =
            leaderboardState.fetchRank.isLoading && summary == null;

        return BlocBuilder<RewardsCubit, RewardsState>(
          builder: (context, rewardsState) {
            final now = DateTime.now();
            final weeklyXp = rewardsState.weeklyPointsFor(now);
            final levelInfo = rewardsState.levelInfo;
            final weekLabel = WeekKeyCalculator.weekRangeLabel(now);

            return AppTouch(
              onTap: () => AppRoutes.leaderboard.push(context),
              child: Container(
                padding: Space.a.t20,
                decoration: AppProps.cardSpecDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: Space.sym(8, 4),
                          decoration: BoxDecoration(
                            color: AppTheme.c.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(
                              AppProps.radiusMd,
                            ),
                          ),
                          child: Text(
                            uni?.shortName ?? 'UNIVERSITY',
                            style: AppText.l1b.cl(AppTheme.c.accent),
                          ),
                        ),
                        Space.x.t08,
                        Expanded(
                          child: Text(
                            'THIS WEEK · $weekLabel',
                            style: AppText.l1.cl(AppTheme.c.inkFaint),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: AppTheme.c.subText,
                        ),
                      ],
                    ),
                    Space.y.t12,
                    if (isLoadingRank)
                      AppShimmer.rectangular(
                        width: 180,
                        height: 28,
                        borderRadius: BorderRadius.circular(AppProps.radiusMd),
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            summary != null && summary.isActiveThisWeek
                                ? '#${summary.myRank}'
                                : 'Unranked',
                            style: AppText.h1b.cl(AppTheme.c.text),
                          ),
                          Space.x.t08,
                          if (summary != null)
                            Expanded(
                              child: Text(
                                summary.isActiveThisWeek
                                    ? 'of ${summary.totalMembers} ${summary.totalMembers == 1 ? 'student' : 'students'}'
                                    : 'Complete a session to rank this week',
                                style: AppText.b2.cl(AppTheme.c.subText),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    Space.y.t12,
                    Row(
                      children: [
                        Text(
                          'Lv ${levelInfo.level} · $weeklyXp XP this week',
                          style: AppText.b2b.cl(AppTheme.c.primary),
                        ),
                        const Spacer(),
                        Text(
                          'Leaderboard',
                          style: AppText.l1b.cl(AppTheme.c.subText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _JoinUniversityCard extends StatelessWidget {
  final VoidCallback onChoose;

  const _JoinUniversityCard({required this.onChoose});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      padding: Space.a.t20,
      decoration: AppProps.cardSpecDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: Space.a.t08,
                decoration: BoxDecoration(
                  color: AppTheme.c.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppProps.radiusMd),
                ),
                child: Icon(
                  Icons.school_rounded,
                  size: 18,
                  color: AppTheme.c.primary,
                ),
              ),
              Space.x.t12,
              Expanded(
                child: Text(
                  'University Leaderboard',
                  style: AppText.h3b.cl(AppTheme.c.text),
                ),
              ),
            ],
          ),
          Space.y.t08,
          Text(
            'Join your university community to compete on the live weekly leaderboard.',
            style: AppText.b2.cl(AppTheme.c.subText),
          ),
          Space.y.t16,
          AppButton(
            label: 'Choose University',
            icon: Icons.school_rounded,
            style: .creamy,
            size: .small,
            mainAxisSize: .max,
            onTap: onChoose,
          ),
        ],
      ),
    );
  }
}

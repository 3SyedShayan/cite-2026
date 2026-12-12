import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/core/leaderboard/domain/university_catalog.dart';
import 'package:detox/features/core/leaderboard/models/leaderboard_entry.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/widgets/university_picker_sheet.dart';
import 'package:detox/features/core/rewards/domain/badge_catalog.dart';
import 'package:detox/features/core/rewards/domain/week_key_calculator.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/animations/bottom_animation.dart';
import 'package:detox/shared/widgets/core/buttons/app_icon_button.dart';
import 'package:detox/shared/widgets/core/header/app_page_header.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/avatar/safe_cached_avatar.dart';
import 'package:detox/shared/widgets/design/misc/app_empty_state.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';

part '_state.dart';
part 'widgets/_leaderboard_row.dart';
part 'widgets/_leaderboard_shimmer.dart';
part 'widgets/_my_rank_sticky_bar.dart';
part 'widgets/_podium_header.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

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
    final screenState = _ScreenState.s(context);
    final myUid = AuthCubit.c(context, true).state.user?.uid ?? '';
    final weekRange = WeekKeyCalculator.weekRangeLabel(DateTime.now());

    return Screen(
      overlayBuilders: const [_LeaderboardErrorListener()],
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.c.screenGradient,
        ),
        child: SafeArea(
          child: BlocBuilder<LeaderboardCubit, LeaderboardState>(
            builder: (context, state) {
              final uni = UniversityCatalog.byId(state.communityId);

              return Column(
                children: [
                  AppPageHeader.page(
                    title: uni?.shortName ?? 'University Leaderboard',
                    subtitle: 'This Week ($weekRange)',
                    actions: [
                      if (state.hasJoinedCommunity)
                        _LiveSyncBadge(isFromCache: state.isFromCache),
                      AppIconButton(
                        icon: Icons.school_rounded,
                        tooltip: 'Switch University',
                        onTap: () => showUniversityPickerSheet(context),
                      ),
                    ],
                  ),
                  Expanded(
                    child: _LeaderboardBodyContent(
                      state: state,
                      myUid: myUid,
                      screenState: screenState,
                    ),
                  ),
                  if (state.hasJoinedCommunity &&
                      state.allEntries.isNotEmpty &&
                      !state.allEntries.any((e) => e.uid == myUid))
                    _MyRankStickyBar(
                      rank: state.rankSummary?.myRank,
                      totalMembers: state.rankSummary?.totalMembers,
                      weeklyPoints:
                          RewardsCubit.c(
                            context,
                            true,
                          ).state.weeklyPointsFor(DateTime.now()),
                      level: RewardsCubit.c(context, true).state.levelInfo.level,
                      rankTitle:
                          RewardsCubit.c(
                            context,
                            true,
                          ).state.levelInfo.rankTitle,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LeaderboardBodyContent extends StatelessWidget {
  final LeaderboardState state;
  final String myUid;
  final _ScreenState screenState;

  const _LeaderboardBodyContent({
    required this.state,
    required this.myUid,
    required this.screenState,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);

    if (!state.hasJoinedCommunity) {
      return AppEmptyState(
        icon: Icons.school_rounded,
        title: 'No university selected',
        subtitle:
            'Pick your university to join the live weekly leaderboard and compare points with classmates.',
        actionLabel: 'Choose University',
        actionIcon: Icons.school_rounded,
        onAction: () => showUniversityPickerSheet(context),
      );
    }

    final entries = state.allEntries;
    if (state.fetchBoard.isLoading && entries.isEmpty) {
      return AnimatedSwitcher(
        duration: AppProps.medium,
        child: const _LeaderboardShimmer(key: ValueKey('lb_shimmer')),
      );
    }

    if (state.fetchBoard.isFailed && entries.isEmpty) {
      return AppEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load leaderboard',
        subtitle: state.fetchBoard.errorMessage,
        actionLabel: 'Retry',
        actionIcon: Icons.refresh_rounded,
        onAction: () => screenState.onRefresh(),
      );
    }

    if (entries.isEmpty) {
      return const AppEmptyState(
        icon: Icons.emoji_events_rounded,
        title: 'New week, fresh leaderboard!',
        subtitle:
            'Be the first student from your university to complete a focus session this week.',
      );
    }

    final podiumEntries = entries.take(3).toList();
    final remainingEntries =
        entries.length > 3 ? entries.sublist(3) : const <LeaderboardEntry>[];

    return AnimatedSwitcher(
      duration: AppProps.medium,
      child: RefreshIndicator(
        key: const ValueKey('lb_content'),
        onRefresh: screenState.onRefresh,
        child: ListView.builder(
          controller: screenState.scrollController,
          padding: Space.h.t20 + Space.v.t12,
          itemCount:
              1 +
              remainingEntries.length +
              (state.hasMoreAfterTop ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: Space.b.t16,
                child: _PodiumHeader(
                  entries: podiumEntries,
                  myUid: myUid,
                ),
              );
            }

            final rowIndex = index - 1;
            if (rowIndex >= remainingEntries.length) {
              return Padding(
                padding: Space.v.t16,
                child: Center(
                  child: state.extraEntries.isLoadingMore
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : const SizedBox.shrink(),
                ),
              );
            }

            final entry = remainingEntries[rowIndex];
            final rank = rowIndex + 4;
            return Padding(
              padding: Space.b.t12,
              child: _LeaderboardRow(
                rank: rank,
                entry: entry,
                isCurrentUser: entry.uid == myUid,
              ).withBottomAnimation(),
            );
          },
        ),
      ),
    );
  }
}

class _LiveSyncBadge extends StatelessWidget {
  final bool isFromCache;

  const _LiveSyncBadge({required this.isFromCache});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final dotColor = isFromCache ? AppTheme.c.warning : AppTheme.c.success;
    final label = isFromCache ? 'CACHED' : 'LIVE';

    return Container(
      padding: Space.sym(8, 5),
      decoration: BoxDecoration(
        color: dotColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppProps.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          Space.x.t04,
          Text(label, style: AppText.l1b.cl(dotColor)),
        ],
      ),
    );
  }
}

class _LeaderboardErrorListener extends StatelessWidget {
  const _LeaderboardErrorListener();

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LeaderboardCubit, LeaderboardState>(
          listenWhen: (a, b) => a.switchUniversity != b.switchUniversity,
          listener: (_, state) {
            if (state.switchUniversity.isFailed) {
              AppSnackbars.error(state.switchUniversity.errorMessage);
            }
          },
        ),
        BlocListener<LeaderboardCubit, LeaderboardState>(
          listenWhen: (a, b) => a.fetchBoard != b.fetchBoard,
          listener: (_, state) {
            if (state.fetchBoard.isFailed && state.allEntries.isNotEmpty) {
              AppSnackbars.error(state.fetchBoard.errorMessage);
            }
          },
        ),
      ],
      child: const SizedBox.shrink(),
    );
  }
}

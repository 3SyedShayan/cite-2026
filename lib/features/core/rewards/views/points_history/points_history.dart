import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/models/point_event.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/animations/bottom_animation.dart';
import 'package:detox/shared/widgets/core/header/app_page_header.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/design/misc/app_empty_state.dart';
import 'package:detox/shared/widgets/design/shimmer/app_shimmer.dart';

part '_state.dart';
part 'widgets/_event_tile.dart';
part 'widgets/_history_shimmer.dart';

class PointsHistoryScreen extends StatelessWidget {
  const PointsHistoryScreen({super.key});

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

    return Screen(
      child: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.c.screenGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              const AppPageHeader.page(
                title: 'Points History',
                subtitle: 'Your XP ledger across sessions, quests & badges',
              ),
              Expanded(
                child: BlocBuilder<RewardsCubit, RewardsState>(
                  builder: (context, state) {
                    final history = state.history;

                    if (state.fetchHistory.isLoading && history.isEmpty) {
                      return AnimatedSwitcher(
                        duration: AppProps.medium,
                        child: const _HistoryShimmer(
                          key: ValueKey('history_shimmer'),
                        ),
                      );
                    }

                    if (state.fetchHistory.isFailed && history.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.cloud_off_rounded,
                        title: 'Could not load history',
                        subtitle: state.fetchHistory.errorMessage,
                        actionLabel: 'Retry',
                        actionIcon: Icons.refresh_rounded,
                        onAction: () => screenState.onRefresh(context),
                      );
                    }

                    if (history.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.stars_rounded,
                        title: 'No points earned yet',
                        subtitle:
                            'Complete a focus session to start earning XP, quests, and badges.',
                      );
                    }

                    return AnimatedSwitcher(
                      duration: AppProps.medium,
                      child: RefreshIndicator(
                        key: const ValueKey('history_list'),
                        onRefresh: () => screenState.onRefresh(context),
                        child: ListView.separated(
                          controller: screenState.scrollController,
                          padding: Space.h.t20 + Space.v.t12,
                          itemCount:
                              history.length + (history.hasMore ? 1 : 0),
                          separatorBuilder: (_, _) => Space.y.t12,
                          itemBuilder: (context, index) {
                            if (index >= history.length) {
                              return Padding(
                                padding: Space.v.t16,
                                child: Center(
                                  child: history.isLoadingMore
                                      ? const CircularProgressIndicator(
                                          strokeWidth: 2,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              );
                            }
                            return _EventTile(event: history.items[index])
                                .withBottomAnimation();
                          },
                        ),
                      ),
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

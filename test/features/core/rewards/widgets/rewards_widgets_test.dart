import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/repositories/auth_repo.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/models/rank_summary.dart';
import 'package:detox/features/core/leaderboard/repositories/leaderboard_repo.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/widgets/university_rank_card.dart';
import 'package:detox/features/core/rewards/domain/badge_catalog.dart';
import 'package:detox/features/core/rewards/domain/level_calculator.dart';
import 'package:detox/features/core/rewards/models/badge_progress.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';
import 'package:detox/features/core/rewards/repositories/rewards_repo.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/widgets/badge_grid.dart';
import 'package:detox/features/core/rewards/widgets/level_xp_card.dart';

class _MockAuthRepo extends Mock implements AuthRepo {}

class _MockRewardsRepo extends Mock implements RewardsRepo {}

class _MockLeaderboardRepo extends Mock implements LeaderboardRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> identifyUser({
    required String uid,
    Map<String, String>? userProperties,
  }) async {}

  @override
  Future<void> clearUser() async {}

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockAuthRepo authRepo;
  late _MockRewardsRepo rewardsRepo;
  late _MockLeaderboardRepo leaderboardRepo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;
  late StreamController<RewardProfile?> profileStream;

  setUp(() {
    authRepo = _MockAuthRepo();
    rewardsRepo = _MockRewardsRepo();
    leaderboardRepo = _MockLeaderboardRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();
    profileStream = StreamController<RewardProfile?>.broadcast();

    when(() => authRepo.currentUser).thenReturn(null);
    when(() => authRepo.authStateChanges()).thenAnswer((_) => const Stream.empty());
    when(() => rewardsRepo.observeProfile(any())).thenAnswer((_) => profileStream.stream);
    when(
      () => leaderboardRepo.fetchRankSummary(
        communityId: any(named: 'communityId'),
        uid: any(named: 'uid'),
        weeklyKey: any(named: 'weeklyKey'),
        myWeeklyPoints: any(named: 'myWeeklyPoints'),
        isActiveThisWeek: any(named: 'isActiveThisWeek'),
      ),
    ).thenAnswer(
      (inv) async => RankSummary(
        communityId: inv.namedArguments[#communityId] as String,
        weeklyKey: inv.namedArguments[#weeklyKey] as String,
        myRank: 3,
        totalMembers: 42,
        myWeeklyPoints: 120,
        isActiveThisWeek: true,
      ),
    );
  });

  tearDown(() async {
    await profileStream.close();
  });

  Widget wrapWithProviders(
    Widget child, {
    required AuthCubit authCubit,
    required RewardsCubit rewardsCubit,
    required LeaderboardCubit leaderboardCubit,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider.value(value: rewardsCubit),
        BlocProvider.value(value: leaderboardCubit),
      ],
      child: MaterialApp(
        theme: materialLightTheme,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
  }

  testWidgets('LevelXpCard renders level, rank title, and XP', (tester) async {
    final authCubit = AuthCubit(
      repo: authRepo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
    );
    final rewardsCubit = RewardsCubit(
      repo: rewardsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final leaderboardCubit = LeaderboardCubit(
      repo: leaderboardRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await authCubit.close();
      await rewardsCubit.close();
      await leaderboardCubit.close();
    });

    await tester.pumpWidget(
      wrapWithProviders(
        LevelXpCard(
          levelInfo: LevelCalculator.fromTotalPoints(320),
          weeklyPoints: 90,
          actionLabel: 'History',
          onActionTap: () {},
        ),
        authCubit: authCubit,
        rewardsCubit: rewardsCubit,
        leaderboardCubit: leaderboardCubit,
      ),
    );

    expect(find.text('LV 3'), findsOneWidget);
    expect(find.text('Deep Thinker'), findsOneWidget);
    expect(find.text('320'), findsOneWidget);
    expect(find.text('+90 XP this week'), findsOneWidget);
  });

  testWidgets('BadgeGrid filters by category via AppChoiceChip', (tester) async {
    final authCubit = AuthCubit(
      repo: authRepo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
    );
    final rewardsCubit = RewardsCubit(
      repo: rewardsRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final leaderboardCubit = LeaderboardCubit(
      repo: leaderboardRepo,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await authCubit.close();
      await rewardsCubit.close();
      await leaderboardCubit.close();
    });

    final badges = BadgeCatalog.all
        .map(
          (def) => BadgeProgress(
            definition: def,
            currentValue: def.id == 'first_session' ? 1 : 0,
            isUnlocked: def.id == 'first_session',
          ),
        )
        .toList();

    await tester.pumpWidget(
      wrapWithProviders(
        BadgeGrid(badges: badges),
        authCubit: authCubit,
        rewardsCubit: rewardsCubit,
        leaderboardCubit: leaderboardCubit,
      ),
    );

    expect(find.text('1 / ${BadgeCatalog.all.length} earned'), findsOneWidget);
    expect(find.text('First Spark'), findsOneWidget);

    await tester.tap(find.text('Streaks'));
    await tester.pumpAndSettle();

    expect(find.text('3-Day Spark'), findsOneWidget);
    expect(find.text('First Spark'), findsNothing);
  });

  testWidgets('UniversityRankCard shows Join CTA then #rank when synced', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 9);
    final authCubit = AuthCubit(
      repo: authRepo,
      cleanupRegistry: cleanupRegistry,
      analytics: analytics,
    );
    final rewardsCubit = RewardsCubit(
      repo: rewardsRepo,
      clock: () => now,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    final leaderboardCubit = LeaderboardCubit(
      repo: leaderboardRepo,
      clock: () => now,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(() async {
      await authCubit.close();
      await rewardsCubit.close();
      await leaderboardCubit.close();
    });

    await tester.pumpWidget(
      wrapWithProviders(
        const UniversityRankCard(),
        authCubit: authCubit,
        rewardsCubit: rewardsCubit,
        leaderboardCubit: leaderboardCubit,
      ),
    );

    expect(find.text('Choose University'), findsOneWidget);

    await leaderboardCubit.syncCommunity(
      uid: 'u1',
      communityId: 'nust',
      totalWeeklyPoints: 120,
      profileWeeklyKey: '2026-W50',
    );
    await tester.pumpAndSettle();

    expect(find.text('NUST'), findsOneWidget);
    expect(find.text('#3'), findsOneWidget);
    expect(find.text('of 42 students'), findsOneWidget);
  });
}

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/auth/models/auth_user.dart';
import 'package:detox/features/core/leaderboard/models/leaderboard_entry.dart';
import 'package:detox/features/core/leaderboard/models/rank_summary.dart';
import 'package:detox/features/core/leaderboard/repositories/leaderboard_repo.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';

class _MockLeaderboardRepo extends Mock implements LeaderboardRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockLeaderboardRepo repo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;
  late StreamController<LeaderboardLivePage> liveStream;

  final now = DateTime(2026, 12, 9, 12, 0);

  setUp(() {
    repo = _MockLeaderboardRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();
    liveStream = StreamController<LeaderboardLivePage>.broadcast();

    when(
      () => repo.switchUniversity(
        uid: any(named: 'uid'),
        oldCommunityId: any(named: 'oldCommunityId'),
        newCommunityId: any(named: 'newCommunityId'),
        memberPayload: any(named: 'memberPayload'),
      ),
    ).thenAnswer((_) async {});

    when(
      () => repo.fetchRankSummary(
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
        myRank: 2,
        totalMembers: 45,
        myWeeklyPoints: inv.namedArguments[#myWeeklyPoints] as int,
        isActiveThisWeek: inv.namedArguments[#isActiveThisWeek] as bool,
      ),
    );

    when(
      () => repo.observeTopWeeklyMembers(
        communityId: any(named: 'communityId'),
        weeklyKey: any(named: 'weeklyKey'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => liveStream.stream);
  });

  tearDown(() async {
    await liveStream.close();
  });

  LeaderboardCubit createCubit() {
    final cubit = LeaderboardCubit(
      repo: repo,
      clock: () => now,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('LeaderboardCubit', () {
    test('selectUniversity joins FAST, fetches rank summary, and switches cleanly', () async {
      final cubit = createCubit();
      const profile = RewardProfile(
        uid: 'u1',
        displayName: 'Ali',
        totalPoints: 260,
        weeklyPoints: 120,
        weeklyKey: '2026-W50',
      );
      const authUser = AuthUser(uid: 'u1', displayName: 'Ali');

      await cubit.selectUniversity(
        uid: 'u1',
        newCommunityId: 'fast',
        profile: profile,
        authUser: authUser,
      );

      expect(cubit.state.communityId, 'fast');
      expect(cubit.state.rankSummary?.myRank, 2);
      expect(cubit.state.rankSummary?.totalMembers, 45);

      await cubit.selectUniversity(
        uid: 'u1',
        newCommunityId: 'nust',
        profile: profile,
        authUser: authUser,
      );

      verify(
        () => repo.switchUniversity(
          uid: 'u1',
          oldCommunityId: 'fast',
          newCommunityId: 'nust',
          memberPayload: any(named: 'memberPayload'),
        ),
      ).called(1);
      expect(cubit.state.communityId, 'nust');
    });

    test('attaches and detaches live stream and resets on sign-out', () async {
      final cubit = createCubit();
      await cubit.syncCommunity(
        uid: 'u1',
        communityId: 'comsats',
        totalWeeklyPoints: 80,
        profileWeeklyKey: '2026-W50',
      );

      await cubit.attachLiveLeaderboard();
      expect(cubit.state.isLiveAttached, isTrue);

      liveStream.add(
        const LeaderboardLivePage(
          entries: [
            LeaderboardEntry(
              uid: 'u2',
              displayName: 'Sara',
              weeklyPoints: 140,
              level: 3,
            ),
            LeaderboardEntry(
              uid: 'u1',
              displayName: 'Ali',
              weeklyPoints: 80,
              level: 2,
            ),
          ],
          lastDoc: null,
          hasMore: false,
          isFromCache: false,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.allEntries.length, 2);
      expect(cubit.state.rankOfUid('u1'), 2);

      await cubit.detachLiveLeaderboard();
      expect(cubit.state.isLiveAttached, isFalse);

      await cleanupRegistry.runPreSignOut();
      expect(cubit.state.communityId, isNull);
      expect(cubit.state.allEntries, isEmpty);
    });
  });
}

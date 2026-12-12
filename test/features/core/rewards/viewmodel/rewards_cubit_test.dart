import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/core/lifecycle/sign_out_cleanup_registry.dart';
import 'package:detox/core/services/analytics_service.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/rewards/domain/points_calculator.dart';
import 'package:detox/features/core/rewards/models/point_event.dart';
import 'package:detox/features/core/rewards/models/reward_profile.dart';
import 'package:detox/features/core/rewards/repositories/rewards_repo.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';

class _MockRewardsRepo extends Mock implements RewardsRepo {}

class _FakeAnalytics extends AnalyticsService {
  _FakeAnalytics() : super.test(observer: NavigatorObserver());

  @override
  Future<void> logEvent(String name, [Map<String, Object>? params]) async {}
}

void main() {
  late _MockRewardsRepo repo;
  late SignOutCleanupRegistry cleanupRegistry;
  late _FakeAnalytics analytics;
  late StreamController<RewardProfile?> profileStream;

  final now = DateTime(2026, 12, 9, 12, 0);

  setUpAll(() {
    registerFallbackValue(
      RewardPlan(
        events: const [],
        updatedProfile: const RewardProfile(uid: 'u1'),
        result: PointsCalculator.planBackfill(
          profile: const RewardProfile(uid: 'u1'),
          allSessions: const [],
          dailyGoalMinutes: 60,
          now: DateTime(2026, 12, 9),
        ).result,
      ),
    );
  });

  setUp(() {
    repo = _MockRewardsRepo();
    cleanupRegistry = SignOutCleanupRegistry.forTesting();
    analytics = _FakeAnalytics();
    profileStream = StreamController<RewardProfile?>.broadcast();

    when(() => repo.observeProfile(any())).thenAnswer((_) => profileStream.stream);
    when(
      () => repo.commitRewardPlan(
        uid: any(named: 'uid'),
        plan: any(named: 'plan'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await profileStream.close();
  });

  RewardsCubit createCubit() {
    final cubit = RewardsCubit(
      repo: repo,
      clock: () => now,
      analytics: analytics,
      cleanupRegistry: cleanupRegistry,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('RewardsCubit', () {
    test('awards XP once per session ID and triggers celebration', () async {
      final cubit = createCubit();
      await cubit.startObserving('u1');
      profileStream.add(const RewardProfile(uid: 'u1'));
      await Future<void>.delayed(Duration.zero);

      final session = FocusSessionRecord(
        id: 'fs_1',
        plannedMinutes: 25,
        completedMinutes: 25,
        dateKey: '2026-12-09',
        startedAt: now.subtract(const Duration(minutes: 25)),
        completedAt: now,
      );

      await cubit.onFocusSessionCompleted(
        session: session,
        allSessions: [session],
        dailyGoalMinutes: 60,
      );
      await cubit.onFocusSessionCompleted(
        session: session,
        allSessions: [session],
        dailyGoalMinutes: 60,
      );

      verify(
        () => repo.commitRewardPlan(
          uid: 'u1',
          plan: any(named: 'plan'),
        ),
      ).called(1);

      expect(cubit.state.totalPoints, greaterThan(0));
      expect(cubit.state.pendingCelebration, isNotNull);

      cubit.acknowledgeCelebration();
      expect(cubit.state.pendingCelebration, isNull);
    });

    test('loads paginated point history and resets cleanly on sign-out', () async {
      final event = PointEvent(
        id: 'ev_1',
        type: PointEventType.session,
        points: 35,
        title: 'Focus Session (25m)',
        dateKey: '2026-12-09',
        createdAt: now,
      );
      when(
        () => repo.fetchPointEventsPage(
          uid: 'u1',
          limit: 20,
          cursor: null,
        ),
      ).thenAnswer(
        (_) async => PaginatedList<PointEvent>(items: [event], hasMore: false),
      );

      final cubit = createCubit();
      await cubit.startObserving('u1');
      await cubit.loadHistory(refresh: true);

      expect(cubit.state.history.items, [event]);

      await cleanupRegistry.runPreSignOut();
      expect(cubit.state.profile, isNull);
      expect(cubit.state.history.isEmpty, isTrue);
    });
  });
}

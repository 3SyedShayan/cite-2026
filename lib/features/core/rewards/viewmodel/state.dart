part of 'cubit.dart';

class RewardsState extends Equatable {
  final RewardProfile? profile;
  final LevelInfo levelInfo;
  final List<BadgeProgress> badges;
  final List<DailyQuest> dailyQuests;
  final BlocState<RewardProfile> fetch;
  final BlocState<RewardGrantResult> grant;
  final BlocState<PaginatedList<PointEvent>> fetchHistory;
  final PaginatedList<PointEvent> history;
  final RewardGrantResult? pendingCelebration;

  const RewardsState({
    this.profile,
    required this.levelInfo,
    this.badges = const [],
    this.dailyQuests = const [],
    required this.fetch,
    required this.grant,
    required this.fetchHistory,
    this.history = const PaginatedList.def(),
    this.pendingCelebration,
  });

  factory RewardsState.def() {
    const emptyProfile = RewardProfile(uid: '');
    final now = DateTime.now();
    return RewardsState(
      profile: null,
      levelInfo: LevelCalculator.fromTotalPoints(0),
      badges: BadgeEvaluator.evaluateAll(
        profile: emptyProfile,
        sessions: const [],
        dailyGoalMinutes: 60,
        asOf: now,
      ),
      dailyQuests: QuestEvaluator.evaluateForToday(
        profile: emptyProfile,
        sessions: const [],
        dailyGoalMinutes: 60,
        now: now,
      ),
      fetch: BlocState<RewardProfile>(),
      grant: BlocState<RewardGrantResult>(),
      fetchHistory: BlocState<PaginatedList<PointEvent>>(),
      history: const PaginatedList<PointEvent>.def(),
      pendingCelebration: null,
    );
  }

  int get totalPoints => profile?.totalPoints ?? 0;

  int weeklyPointsFor(DateTime now) {
    final currentWeek = WeekKeyCalculator.fromDate(now);
    final p = profile;
    if (p == null || p.weeklyKey != currentWeek) return 0;
    return p.weeklyPoints;
  }

  int get unlockedBadgeCount => badges.where((b) => b.isUnlocked).length;

  RewardsState copyWith({
    RewardProfile? profile,
    bool clearProfile = false,
    LevelInfo? levelInfo,
    List<BadgeProgress>? badges,
    List<DailyQuest>? dailyQuests,
    BlocState<RewardProfile>? fetch,
    BlocState<RewardGrantResult>? grant,
    BlocState<PaginatedList<PointEvent>>? fetchHistory,
    PaginatedList<PointEvent>? history,
    RewardGrantResult? pendingCelebration,
    bool clearPendingCelebration = false,
  }) {
    return RewardsState(
      profile: clearProfile ? null : (profile ?? this.profile),
      levelInfo: levelInfo ?? this.levelInfo,
      badges: badges ?? this.badges,
      dailyQuests: dailyQuests ?? this.dailyQuests,
      fetch: fetch ?? this.fetch,
      grant: grant ?? this.grant,
      fetchHistory: fetchHistory ?? this.fetchHistory,
      history: history ?? this.history,
      pendingCelebration: clearPendingCelebration
          ? null
          : (pendingCelebration ?? this.pendingCelebration),
    );
  }

  @override
  List<Object?> get props => [
    profile,
    levelInfo,
    badges,
    dailyQuests,
    fetch,
    grant,
    fetchHistory,
    history,
    pendingCelebration,
  ];
}

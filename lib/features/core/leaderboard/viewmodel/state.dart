part of 'cubit.dart';

class LeaderboardState extends Equatable {
  final String? communityId;
  final String weeklyKey;
  final RankSummary? rankSummary;
  final BlocState<RankSummary> fetchRank;
  final BlocState<void> switchUniversity;
  final List<LeaderboardEntry> topEntries;
  final DocumentSnapshot? topCursor;
  final bool hasMoreAfterTop;
  final PaginatedList<LeaderboardEntry> extraEntries;
  final BlocState<List<LeaderboardEntry>> fetchBoard;
  final bool isFromCache;
  final bool isLiveAttached;

  const LeaderboardState({
    this.communityId,
    required this.weeklyKey,
    this.rankSummary,
    required this.fetchRank,
    required this.switchUniversity,
    this.topEntries = const [],
    this.topCursor,
    this.hasMoreAfterTop = false,
    this.extraEntries = const PaginatedList.def(),
    required this.fetchBoard,
    this.isFromCache = false,
    this.isLiveAttached = false,
  });

  factory LeaderboardState.def() => LeaderboardState(
    communityId: null,
    weeklyKey: WeekKeyCalculator.fromDate(DateTime.now()),
    rankSummary: null,
    fetchRank: BlocState<RankSummary>(),
    switchUniversity: BlocState<void>(),
    topEntries: const [],
    topCursor: null,
    hasMoreAfterTop: false,
    extraEntries: const PaginatedList<LeaderboardEntry>.def(),
    fetchBoard: BlocState<List<LeaderboardEntry>>(),
    isFromCache: false,
    isLiveAttached: false,
  );

  bool get hasJoinedCommunity =>
      communityId != null && communityId!.isNotEmpty;

  /// Combined ordered list of live Top-50 entries plus cursor-paginated tail.
  List<LeaderboardEntry> get allEntries {
    if (extraEntries.isEmpty) return topEntries;
    final seen = {for (final e in topEntries) e.uid};
    final tail = [
      for (final e in extraEntries.items)
        if (!seen.contains(e.uid)) e,
    ];
    return [...topEntries, ...tail];
  }

  /// Returns 1-based rank in [allEntries] when present, else [rankSummary?.myRank].
  int? rankOfUid(String uid) {
    final idx = allEntries.indexWhere((e) => e.uid == uid);
    if (idx >= 0) return idx + 1;
    return rankSummary?.myRank;
  }

  LeaderboardState copyWith({
    String? communityId,
    bool clearCommunityId = false,
    String? weeklyKey,
    RankSummary? rankSummary,
    bool clearRankSummary = false,
    BlocState<RankSummary>? fetchRank,
    BlocState<void>? switchUniversity,
    List<LeaderboardEntry>? topEntries,
    DocumentSnapshot? topCursor,
    bool clearTopCursor = false,
    bool? hasMoreAfterTop,
    PaginatedList<LeaderboardEntry>? extraEntries,
    BlocState<List<LeaderboardEntry>>? fetchBoard,
    bool? isFromCache,
    bool? isLiveAttached,
  }) {
    return LeaderboardState(
      communityId: clearCommunityId ? null : (communityId ?? this.communityId),
      weeklyKey: weeklyKey ?? this.weeklyKey,
      rankSummary: clearRankSummary ? null : (rankSummary ?? this.rankSummary),
      fetchRank: fetchRank ?? this.fetchRank,
      switchUniversity: switchUniversity ?? this.switchUniversity,
      topEntries: topEntries ?? this.topEntries,
      topCursor: clearTopCursor ? null : (topCursor ?? this.topCursor),
      hasMoreAfterTop: hasMoreAfterTop ?? this.hasMoreAfterTop,
      extraEntries: extraEntries ?? this.extraEntries,
      fetchBoard: fetchBoard ?? this.fetchBoard,
      isFromCache: isFromCache ?? this.isFromCache,
      isLiveAttached: isLiveAttached ?? this.isLiveAttached,
    );
  }

  @override
  List<Object?> get props => [
    communityId,
    weeklyKey,
    rankSummary,
    fetchRank,
    switchUniversity,
    topEntries,
    topCursor,
    hasMoreAfterTop,
    extraEntries,
    fetchBoard,
    isFromCache,
    isLiveAttached,
  ];
}

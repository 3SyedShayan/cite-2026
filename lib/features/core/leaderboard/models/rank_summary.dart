import 'package:equatable/equatable.dart';

/// Lightweight summary for [UniversityRankCard] fetched via `count()` queries.
class RankSummary extends Equatable {
  final String communityId;
  final String weeklyKey;
  final int myRank;
  final int totalMembers;
  final int myWeeklyPoints;
  final bool isActiveThisWeek;

  const RankSummary({
    required this.communityId,
    required this.weeklyKey,
    required this.myRank,
    required this.totalMembers,
    required this.myWeeklyPoints,
    required this.isActiveThisWeek,
  });

  @override
  List<Object?> get props => [
    communityId,
    weeklyKey,
    myRank,
    totalMembers,
    myWeeklyPoints,
    isActiveThisWeek,
  ];
}

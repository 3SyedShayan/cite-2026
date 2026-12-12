part of '../leaderboard.dart';

class _MyRankStickyBar extends StatelessWidget {
  final int? rank;
  final int? totalMembers;
  final int weeklyPoints;
  final int level;
  final String rankTitle;

  const _MyRankStickyBar({
    required this.rank,
    required this.totalMembers,
    required this.weeklyPoints,
    required this.level,
    required this.rankTitle,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final rankLabel = weeklyPoints > 0 && rank != null ? '#$rank' : 'Unranked';
    final subLabel = totalMembers != null && weeklyPoints > 0
        ? 'of $totalMembers students · Lv $level $rankTitle'
        : 'Lv $level · Complete a session to rank this week';

    return Container(
      padding: Space.h.t20 + Space.v.t12,
      decoration: BoxDecoration(
        color: AppTheme.c.background,
        border: Border(
          top: BorderSide(color: AppTheme.c.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: Space.sym(10, 6),
            decoration: BoxDecoration(
              color: AppTheme.c.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppProps.radiusMd),
            ),
            child: Text(
              rankLabel,
              style: AppText.b1b.cl(AppTheme.c.primary),
            ),
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Your Position', style: AppText.b2b.cl(AppTheme.c.text)),
                Text(
                  subLabel,
                  style: AppText.l1.cl(AppTheme.c.subText),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Space.x.t08,
          Text(
            '$weeklyPoints XP',
            style: AppText.b1b.cl(AppTheme.c.primary),
          ),
        ],
      ),
    );
  }
}

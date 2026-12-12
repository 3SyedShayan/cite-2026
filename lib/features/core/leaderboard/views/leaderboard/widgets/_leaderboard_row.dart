part of '../leaderboard.dart';

class _LeaderboardRow extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  final bool isCurrentUser;

  const _LeaderboardRow({
    required this.rank,
    required this.entry,
    required this.isCurrentUser,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final name = entry.displayName?.trim();
    final label = (name == null || name.isEmpty) ? 'Student' : name;
    final initials = label.characters.first.toUpperCase();
    final topBadge = BadgeCatalog.byId(entry.topBadgeId);
    final showFlame = StreakCalculator.shouldShowStreakFlame(
      entry.currentStreak,
    );

    return Container(
      padding: Space.a.t12,
      decoration: BoxDecoration(
        color: isCurrentUser
            ? AppTheme.c.primary.withValues(alpha: 0.1)
            : AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(AppProps.radiusXl),
        border: Border.all(
          color: isCurrentUser
              ? AppTheme.c.primary.withValues(alpha: 0.45)
              : AppTheme.c.border,
          width: isCurrentUser ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '#$rank',
              style: AppText.b2b.cl(
                isCurrentUser ? AppTheme.c.primary : AppTheme.c.subText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          Space.x.t08,
          SafeCachedAvatar(
            imageUrl: entry.photoUrl ?? '',
            radius: 20,
            backgroundColor: AppTheme.c.primary.withValues(alpha: 0.12),
            fallbackChild: Text(
              initials,
              style: AppText.b2b.cl(AppTheme.c.primary),
            ),
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isCurrentUser ? '$label (You)' : label,
                        style: AppText.b1b.cl(
                          isCurrentUser ? AppTheme.c.primary : AppTheme.c.text,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (topBadge != null) ...[
                      Space.x.t04,
                      Icon(
                        topBadge.icon,
                        size: 14,
                        color: AppTheme.c.accent,
                      ),
                    ],
                  ],
                ),
                Space.y.t04,
                Row(
                  children: [
                    Text(
                      'Lv ${entry.level} · ${entry.rankTitle}',
                      style: AppText.l1.cl(AppTheme.c.subText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (showFlame) ...[
                      Space.x.t08,
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 12,
                        color: AppTheme.c.accent,
                      ),
                      Text(
                        '${entry.currentStreak}d',
                        style: AppText.l1b.cl(AppTheme.c.accent),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Space.x.t08,
          Container(
            padding: Space.sym(10, 5),
            decoration: BoxDecoration(
              color: AppTheme.c.subBackground,
              borderRadius: BorderRadius.circular(AppProps.radiusMd),
            ),
            child: Text(
              '${entry.weeklyPoints} XP',
              style: AppText.b2b.cl(AppTheme.c.text),
            ),
          ),
        ],
      ),
    );
  }
}

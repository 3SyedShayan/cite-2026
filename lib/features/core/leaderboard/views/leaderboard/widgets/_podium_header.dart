part of '../leaderboard.dart';

class _PodiumHeader extends StatelessWidget {
  final List<LeaderboardEntry> entries;
  final String myUid;

  const _PodiumHeader({
    required this.entries,
    required this.myUid,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    if (entries.isEmpty) return const SizedBox.shrink();

    final first = entries[0];
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return Container(
      padding: Space.a.t16,
      decoration: AppProps.cardSpecDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (second != null)
            Expanded(
              child: _PodiumSlot(
                rank: 2,
                entry: second,
                isCurrentUser: second.uid == myUid,
                avatarRadius: 24,
                accentColor: AppTheme.c.subText,
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
          Space.x.t08,
          Expanded(
            child: _PodiumSlot(
              rank: 1,
              entry: first,
              isCurrentUser: first.uid == myUid,
              avatarRadius: 30,
              accentColor: AppTheme.c.accent,
            ),
          ),
          Space.x.t08,
          if (third != null)
            Expanded(
              child: _PodiumSlot(
                rank: 3,
                entry: third,
                isCurrentUser: third.uid == myUid,
                avatarRadius: 22,
                accentColor: AppTheme.c.warning,
              ),
            )
          else
            const Expanded(child: SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _PodiumSlot extends StatelessWidget {
  final int rank;
  final LeaderboardEntry entry;
  final bool isCurrentUser;
  final double avatarRadius;
  final Color accentColor;

  const _PodiumSlot({
    required this.rank,
    required this.entry,
    required this.isCurrentUser,
    required this.avatarRadius,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final name = entry.displayName?.trim();
    final label = (name == null || name.isEmpty) ? 'Student' : name;
    final firstName = label.split(RegExp(r'\s+')).first;
    final initials = firstName.characters.first.toUpperCase();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: isCurrentUser ? AppTheme.c.primary : accentColor,
              width: 2.5,
            ),
          ),
          child: SafeCachedAvatar(
            imageUrl: entry.photoUrl ?? '',
            radius: avatarRadius,
            backgroundColor: accentColor.withValues(alpha: 0.14),
            fallbackChild: Text(
              initials,
              style: AppText.h3b.cl(accentColor),
            ),
          ),
        ),
        Space.y.t08,
        Container(
          padding: Space.sym(8, 2),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppProps.radiusSm),
          ),
          child: Text(
            '#$rank',
            style: AppText.l1b.cl(accentColor),
          ),
        ),
        Space.y.t04,
        Text(
          isCurrentUser ? '$firstName (You)' : firstName,
          style: AppText.b2b.cl(
            isCurrentUser ? AppTheme.c.primary : AppTheme.c.text,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        Space.y.t04,
        Text(
          'Lv ${entry.level} · ${entry.weeklyPoints} XP',
          style: AppText.l1.cl(AppTheme.c.subText),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

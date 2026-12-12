part of '../points_history.dart';

class _EventTile extends StatelessWidget {
  final PointEvent event;

  const _EventTile({required this.event});

  IconData _iconFor(PointEventType type) => switch (type) {
    PointEventType.session => Icons.timer_rounded,
    PointEventType.firstOfDay => Icons.wb_sunny_rounded,
    PointEventType.dailyGoal => Icons.flag_rounded,
    PointEventType.streak => Icons.local_fire_department_rounded,
    PointEventType.quest => Icons.task_alt_rounded,
    PointEventType.badge => Icons.emoji_events_rounded,
    PointEventType.debug => Icons.bug_report_rounded,
  };

  Color _accentFor(PointEventType type) => switch (type) {
    PointEventType.session => AppTheme.c.primary,
    PointEventType.firstOfDay => AppTheme.c.warning,
    PointEventType.dailyGoal => AppTheme.c.success,
    PointEventType.streak => AppTheme.c.accent,
    PointEventType.quest => AppTheme.c.primary,
    PointEventType.badge => AppTheme.c.accent,
    PointEventType.debug => AppTheme.c.subText,
  };

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final accent = _accentFor(event.type);
    final timeText = DateFormat('MMM d · h:mm a').format(event.createdAt.toLocal());

    return Container(
      padding: Space.a.t16,
      decoration: AppProps.cardSpecDecoration(),
      child: Row(
        children: [
          Container(
            padding: Space.a.t12,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppProps.radiusLg),
            ),
            child: Icon(_iconFor(event.type), size: 20, color: accent),
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: AppText.b1b.cl(AppTheme.c.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (event.description != null &&
                    event.description!.isNotEmpty) ...[
                  Space.y.t04,
                  Text(
                    event.description!,
                    style: AppText.l1.cl(AppTheme.c.subText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                Space.y.t04,
                Text(
                  timeText,
                  style: AppText.l1.cl(AppTheme.c.inkFaint),
                ),
              ],
            ),
          ),
          Space.x.t12,
          Container(
            padding: Space.sym(10, 5),
            decoration: BoxDecoration(
              color: AppTheme.c.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppProps.radiusMd),
            ),
            child: Text(
              '+${event.points} XP',
              style: AppText.b2b.cl(AppTheme.c.success),
            ),
          ),
        ],
      ),
    );
  }
}

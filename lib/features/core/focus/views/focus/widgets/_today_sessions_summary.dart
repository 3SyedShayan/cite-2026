part of '../focus.dart';

class _TodaySessionsSummary extends StatelessWidget {
  final int todayMinutes;
  final int dailyGoalMinutes;
  final List<FocusSessionRecord> todaySessions;

  const _TodaySessionsSummary({
    required this.todayMinutes,
    required this.dailyGoalMinutes,
    required this.todaySessions,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final timeFmt = DateFormat('h:mm a');

    return Container(
      padding: Space.a.t16,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'TODAY\'S FOCUS',
                style: AppText.l1b
                    .cl(AppTheme.c.inkFaint)
                    .copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Text(
                '$todayMinutes / $dailyGoalMinutes min',
                style: AppText.b2b.cl(AppTheme.c.accent),
              ),
            ],
          ),
          Space.y.t12,
          if (todaySessions.isEmpty)
            Text(
              'No completed sessions logged today yet.',
              style: AppText.b2.cl(AppTheme.c.subText),
            )
          else
            Column(
              children: [
                for (var i = 0; i < todaySessions.length && i < 4; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 16,
                      thickness: 1,
                      color: AppTheme.c.divider,
                    ),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: AppTheme.c.success,
                      ),
                      Space.x.t08,
                      Expanded(
                        child: Text(
                          '${todaySessions[i].completedMinutes} min session',
                          style: AppText.b2b.cl(AppTheme.c.text),
                        ),
                      ),
                      Text(
                        timeFmt.format(todaySessions[i].completedAt.toLocal()),
                        style: AppText.l1.cl(AppTheme.c.subText),
                      ),
                    ],
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

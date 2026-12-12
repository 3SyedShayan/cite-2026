part of '../progress.dart';

class _ActivityHeatmapCard extends StatelessWidget {
  final ProgressRange range;
  final DateTime today;
  final bool weekStartsMonday;
  final int dailyGoalMinutes;
  final Map<String, int> dailyMinutes;
  final DateTime? selectedDay;
  final ValueChanged<DateTime> onDayTap;
  final VoidCallback onClearSelectedDay;

  const _ActivityHeatmapCard({
    required this.range,
    required this.today,
    required this.weekStartsMonday,
    required this.dailyGoalMinutes,
    required this.dailyMinutes,
    required this.selectedDay,
    required this.onDayTap,
    required this.onClearSelectedDay,
  });

  int _levelForDate(DateTime date) {
    final key = StreakCalculator.formatDateKey(date);
    final minutes = dailyMinutes[key] ?? 0;
    if (minutes <= 0) return 0;
    final goal = dailyGoalMinutes <= 0 ? 60 : dailyGoalMinutes;
    final ratio = minutes / goal;
    if (ratio < 0.35) return 1;
    if (ratio < 0.70) return 2;
    if (ratio < 1.0) return 3;
    return 4;
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final selectedMinutes = selectedDay == null
        ? null
        : (dailyMinutes[StreakCalculator.formatDateKey(selectedDay!)] ?? 0);
    final dateFmt = DateFormat('EEE, MMM d');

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
                'STUDY ACTIVITY',
                style: AppText.l1b
                    .cl(AppTheme.c.inkFaint)
                    .copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Text(
                range.subtitle,
                style: AppText.l1.cl(AppTheme.c.subText),
              ),
            ],
          ),
          Space.y.t16,
          AppActivityHeatmap(
            baseColor: AppTheme.c.accent,
            today: today,
            weekStartsMonday: weekStartsMonday,
            layout: range.isCalendarMonthLayout
                ? HeatmapLayout.calendarMonth
                : HeatmapLayout.weekColumns,
            days: range.days,
            weeks: range.weeks,
            fitWidth: range != ProgressRange.sixMonths,
            showDayNumbers: range.isCalendarMonthLayout,
            selectedDay: selectedDay,
            levelForDate: _levelForDate,
            onDayTap: onDayTap,
            footerLeadingText: selectedDay != null
                ? '${dateFmt.format(selectedDay!)}: $selectedMinutes min'
                : 'Goal: $dailyGoalMinutes min/day',
          ),
          if (selectedDay != null) ...[
            Space.y.t08,
            GestureDetector(
              onTap: onClearSelectedDay,
              child: Text(
                'Clear day selection',
                style: AppText.l1b.cl(AppTheme.c.accent),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

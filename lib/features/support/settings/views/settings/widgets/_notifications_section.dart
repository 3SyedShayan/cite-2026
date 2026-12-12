part of '../settings.dart';

class _NotificationsSection extends StatelessWidget {
  final AppSettings settings;
  final ValueChanged<bool> onToggleFocusAlerts;
  final ValueChanged<bool> onToggleDailyGoalReminder;
  final VoidCallback onPickDailyGoalReminderTime;

  const _NotificationsSection({
    required this.settings,
    required this.onToggleFocusAlerts,
    required this.onToggleDailyGoalReminder,
    required this.onPickDailyGoalReminderTime,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'NOTIFICATIONS',
          style: AppText.l1b
              .cl(AppTheme.c.inkFaint)
              .copyWith(letterSpacing: 1.2),
        ),
        Space.y.t12,
        Container(
          decoration: BoxDecoration(
            color: AppTheme.c.specBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.c.border, width: 1),
          ),
          child: Column(
            children: [
              _SwitchTile(
                icon: Icons.notifications_active_rounded,
                title: 'Focus completion alerts',
                subtitle: 'Notify when your focus timer expires',
                value: settings.focusAlertsEnabled,
                onChanged: onToggleFocusAlerts,
              ),
              Divider(height: 1, thickness: 1, color: AppTheme.c.divider),
              _SwitchTile(
                icon: Icons.edit_calendar_rounded,
                title: 'Daily study goal reminder',
                subtitle: 'Remind me every day to write down my study goals',
                value: settings.dailyGoalReminderEnabled,
                onChanged: onToggleDailyGoalReminder,
              ),
              AnimatedSize(
                duration: AppProps.fast,
                curve: Curves.easeOutCubic,
                child: settings.dailyGoalReminderEnabled
                    ? _ReminderTimeTile(
                        hour: settings.dailyGoalReminderHour,
                        minute: settings.dailyGoalReminderMinute,
                        onTap: onPickDailyGoalReminderTime,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReminderTimeTile extends StatelessWidget {
  final int hour;
  final int minute;
  final VoidCallback onTap;

  const _ReminderTimeTile({
    required this.hour,
    required this.minute,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: hour, minute: minute),
    );

    return Column(
      children: [
        Divider(height: 1, thickness: 1, color: AppTheme.c.divider),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: Space.sym(16, 12),
            child: Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 22,
                  color: AppTheme.c.accent,
                ),
                Space.x.t16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Reminder time',
                        style: AppText.b1b.cl(AppTheme.c.text),
                      ),
                      Space.y.t04,
                      Text(
                        'Repeats every day',
                        style: AppText.b2.cl(AppTheme.c.subText),
                      ),
                    ],
                  ),
                ),
                Space.x.t08,
                Container(
                  padding: Space.sym(10, 6),
                  decoration: BoxDecoration(
                    color: AppTheme.c.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.c.accent.withValues(alpha: 0.35),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formattedTime,
                        style: AppText.b2b.cl(AppTheme.c.accent),
                      ),
                      Space.x.t04,
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppTheme.c.accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

part of '../settings.dart';

class _PreferencesSection extends StatelessWidget {
  final AppSettings settings;
  final String? uid;
  final ValueChanged<bool> onToggleReminders;

  const _PreferencesSection({
    required this.settings,
    required this.uid,
    required this.onToggleReminders,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PREFERENCES',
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
                icon: Icons.calendar_today_rounded,
                title: 'Week starts on Monday',
                subtitle: 'Align activity heatmap weeks to Monday',
                value: settings.weekStartMonday,
                onChanged: (val) =>
                    SettingsCubit.c(context).toggleWeekStartMonday(val, uid),
              ),
              Divider(height: 1, thickness: 1, color: AppTheme.c.divider),
              _SwitchTile(
                icon: Icons.notifications_active_rounded,
                title: 'Focus completion alerts',
                subtitle: 'Notify when your focus timer finishes',
                value: settings.remindersEnabled,
                onChanged: onToggleReminders,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Padding(
      padding: Space.sym(16, 12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppTheme.c.accent),
          Space.x.t16,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.b1b.cl(AppTheme.c.text)),
                Space.y.t04,
                Text(subtitle, style: AppText.b2.cl(AppTheme.c.subText)),
              ],
            ),
          ),
          Space.x.t08,
          Switch.adaptive(
            value: value,
            activeTrackColor: AppTheme.c.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

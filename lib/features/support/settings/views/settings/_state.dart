part of 'settings.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  Future<void> signOut(BuildContext context) async {
    await AuthCubit.c(context).signOut();
    if (context.mounted) {
      unawaited(AppRoutes.login.pushAndClear(context));
    }
  }

  Future<void> toggleFocusAlerts(BuildContext context, bool enabled) async {
    if (enabled) {
      final granted = await LocalNotificationHandler.ins.requestPermissions();
      if (!granted) {
        if (context.mounted) {
          SnackbarService.instance.showInfo(
            'Please enable notifications in system settings to receive focus alerts.',
            context: context,
          );
        }
        return;
      }
    }
    if (context.mounted) {
      await SettingsCubit.c(context).toggleFocusAlerts(enabled);
    }
  }

  Future<void> toggleDailyGoalReminder(
    BuildContext context,
    bool enabled,
  ) async {
    if (enabled) {
      final granted = await LocalNotificationHandler.ins.requestPermissions();
      if (!granted) {
        if (context.mounted) {
          SnackbarService.instance.showInfo(
            'Please enable notifications in system settings to receive daily reminders.',
            context: context,
          );
        }
        return;
      }
      if (!context.mounted) return;
      final settings = SettingsCubit.c(context).state.settings;
      await SettingsCubit.c(context).setDailyGoalReminder(
        enabled: true,
        hour: settings.dailyGoalReminderHour,
        minute: settings.dailyGoalReminderMinute,
      );
      if (context.mounted) {
        final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
          TimeOfDay(
            hour: settings.dailyGoalReminderHour,
            minute: settings.dailyGoalReminderMinute,
          ),
        );
        SnackbarService.instance.showSuccess(
          'Daily study goal reminder set for $formattedTime',
          context: context,
        );
      }
      return;
    }

    await SettingsCubit.c(context).setDailyGoalReminder(enabled: false);
  }

  Future<void> pickDailyGoalReminderTime(BuildContext context) async {
    final settings = SettingsCubit.c(context).state.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.dailyGoalReminderHour,
        minute: settings.dailyGoalReminderMinute,
      ),
      helpText: 'DAILY STUDY GOAL REMINDER',
    );
    if (picked == null || !context.mounted) return;

    await SettingsCubit.c(context).setDailyGoalReminder(
      enabled: true,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (context.mounted) {
      final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(
        picked,
      );
      SnackbarService.instance.showSuccess(
        'Daily study goal reminder set for $formattedTime',
        context: context,
      );
    }
  }
}

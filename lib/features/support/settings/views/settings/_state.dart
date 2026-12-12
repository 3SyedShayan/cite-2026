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

  Future<void> toggleReminders(BuildContext context, bool enabled) async {
    if (enabled) {
      final granted = await LocalNotificationHandler.ins.requestPermissions();
      if (!granted && context.mounted) {
        SnackbarService.instance.showInfo(
          'Please enable notifications in system settings to receive focus alerts.',
          context: context,
        );
      }
    }
    if (context.mounted) {
      unawaited(SettingsCubit.c(context).toggleReminders(enabled));
    }
  }
}

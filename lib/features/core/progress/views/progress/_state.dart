part of 'progress.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  DateTime? _selectedDay;
  DateTime? get selectedDay => _selectedDay;

  void onDayTap(DateTime day) {
    final normalized = DateTime(day.year, day.month, day.day);
    if (_selectedDay == normalized) {
      _selectedDay = null;
    } else {
      _selectedDay = normalized;
    }
    notifyListeners();
  }

  void clearSelectedDay() {
    if (_selectedDay == null) return;
    _selectedDay = null;
    notifyListeners();
  }

  void onRangeChanged(BuildContext context, ProgressRange range) {
    _selectedDay = null;
    notifyListeners();
    SettingsCubit.c(context).setProgressRange(range.storageKey);
  }
}

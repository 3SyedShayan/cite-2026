part of 'home.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  int _currentIndex;
  int get currentIndex => _currentIndex;

  final Set<int> _visitedTabs;
  StreamSubscription<NotificationResponse>? _notificationSub;
  bool _disposed = false;

  _ScreenState({int initialIndex = 0})
      : _currentIndex = initialIndex.clamp(0, 3),
        _visitedTabs = {0, initialIndex.clamp(0, 3)} {
    _notificationSub = LocalNotificationHandler.ins.responses.listen(
      _handleNotificationResponse,
    );
    final launchResponse = LocalNotificationHandler.ins
        .consumePendingLaunchResponse();
    if (launchResponse != null) {
      _handleNotificationResponse(launchResponse);
    }
  }

  bool isVisited(int index) => _visitedTabs.contains(index);

  void selectTab(int index) {
    if (_disposed) return;
    if (_currentIndex == index && _visitedTabs.contains(index)) return;
    _visitedTabs.add(index);
    _currentIndex = index;
    notifyListeners();
  }

  void _handleNotificationResponse(NotificationResponse response) {
    final payload = response.payload ?? '';
    if (payload == LocalNotificationHandler.focusOngoingPayload ||
        payload.startsWith(LocalNotificationHandler.focusDonePayloadPrefix)) {
      navigator.currentState?.popUntil((route) => route.isFirst);
      selectTab(1);
    } else if (payload == LocalNotificationHandler.dailyGoalPayload) {
      navigator.currentState?.popUntil((route) => route.isFirst);
      selectTab(0);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_notificationSub?.cancel());
    _notificationSub = null;
    super.dispose();
  }
}

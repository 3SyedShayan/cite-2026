part of 'home.dart';

class _ScreenState extends ChangeNotifier {
  static _ScreenState s(BuildContext context, [bool listen = false]) =>
      Provider.of<_ScreenState>(context, listen: listen);

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  final Set<int> _visitedTabs = {0};

  bool isVisited(int index) => _visitedTabs.contains(index);

  void selectTab(int index) {
    if (_currentIndex == index && _visitedTabs.contains(index)) return;
    _visitedTabs.add(index);
    _currentIndex = index;
    notifyListeners();
  }
}

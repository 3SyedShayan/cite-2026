part of '../home.dart';

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar();

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final screenState = _ScreenState.s(context, true);
    final currentIndex = screenState.currentIndex;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.c.background,
        border: Border(
          top: BorderSide(color: AppTheme.c.border, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: Space.v.t08,
          child: Row(
            children: [
              Expanded(
                child: _NavBarItem(
                  icon: Icons.home_rounded,
                  label: 'Dashboard',
                  isSelected: currentIndex == 0,
                  onTap: () => screenState.selectTab(0),
                ),
              ),
              Expanded(
                child: _NavBarItem(
                  icon: Icons.timer_rounded,
                  label: 'Focus',
                  isSelected: currentIndex == 1,
                  onTap: () => screenState.selectTab(1),
                ),
              ),
              Expanded(
                child: _NavBarItem(
                  icon: Icons.insights_rounded,
                  label: 'Progress',
                  isSelected: currentIndex == 2,
                  onTap: () => screenState.selectTab(2),
                ),
              ),
              Expanded(
                child: _NavBarItem(
                  icon: Icons.explore_rounded,
                  label: 'Places',
                  isSelected: currentIndex == 3,
                  onTap: () => screenState.selectTab(3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

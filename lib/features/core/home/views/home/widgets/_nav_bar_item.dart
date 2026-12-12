part of '../home.dart';

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final color = isSelected ? AppTheme.c.accent : AppTheme.c.subText;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.transparent,
        padding: Space.sym(0, 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            Space.y.t04,
            Text(
              label,
              style: (isSelected ? AppText.l1b : AppText.l1).cl(color),
            ),
          ],
        ),
      ),
    );
  }
}

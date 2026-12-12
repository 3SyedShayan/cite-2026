part of '../focus.dart';

class _PresetSelector extends StatelessWidget {
  final int selectedMinutes;
  final bool isDebugSelected;
  final bool locked;
  final ValueChanged<int> onSelectMinutes;
  final VoidCallback onSelectDebug;

  const _PresetSelector({
    required this.selectedMinutes,
    required this.isDebugSelected,
    required this.locked,
    required this.onSelectMinutes,
    required this.onSelectDebug,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final minutes in FocusCubit.presetMinutes)
          _PresetChip(
            label: '${minutes}m',
            selected: !isDebugSelected && selectedMinutes == minutes,
            locked: locked,
            onTap: () => onSelectMinutes(minutes),
          ),
        if (kEnableDebugFocusTimer)
          _PresetChip(
            label: '${kDebugFocusDurationSeconds}s (Debug)',
            selected: isDebugSelected,
            locked: locked,
            isDebug: true,
            onTap: onSelectDebug,
          ),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool locked;
  final bool isDebug;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.selected,
    required this.locked,
    this.isDebug = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final activeColor = isDebug ? AppTheme.c.warning : AppTheme.c.accent;

    return GestureDetector(
      onTap: locked ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: AppProps.fast,
        curve: Curves.easeOutCubic,
        padding: Space.sym(16, 10),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.14)
              : AppTheme.c.specBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? activeColor : AppTheme.c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppText.b2b.cl(
            selected
                ? activeColor
                : (locked ? AppTheme.c.hint : AppTheme.c.text),
          ),
        ),
      ),
    );
  }
}

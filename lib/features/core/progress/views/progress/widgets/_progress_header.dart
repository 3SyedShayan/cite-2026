part of '../progress.dart';

class _ProgressHeader extends StatelessWidget {
  final ProgressRange selectedRange;
  final DateTime startDay;
  final DateTime endDay;
  final ValueChanged<ProgressRange> onRangeChanged;

  const _ProgressHeader({
    required this.selectedRange,
    required this.startDay,
    required this.endDay,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final fmt = DateFormat('MMM d');
    final rangeSpan = '${fmt.format(startDay)} – ${fmt.format(endDay)}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Progress', style: AppText.h1b.cl(AppTheme.c.text)),
              Space.y.t04,
              Text(
                rangeSpan,
                style: AppText.b2.cl(AppTheme.c.subText),
              ),
            ],
          ),
        ),
        Space.x.t12,
        _RangeSegmentedControl(
          selected: selectedRange,
          onChanged: onRangeChanged,
        ),
      ],
    );
  }
}

class _RangeSegmentedControl extends StatelessWidget {
  final ProgressRange selected;
  final ValueChanged<ProgressRange> onChanged;

  const _RangeSegmentedControl({
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      padding: Space.sym(3, 3),
      decoration: BoxDecoration(
        color: AppTheme.c.subBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final range in ProgressRange.values)
            GestureDetector(
              onTap: () => onChanged(range),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: AppProps.fast,
                curve: Curves.easeOutCubic,
                padding: Space.sym(10, 6),
                decoration: BoxDecoration(
                  color: range == selected
                      ? AppTheme.c.specBackground
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  range.shortLabel,
                  style: AppText.b2b.cl(
                    range == selected ? AppTheme.c.accent : AppTheme.c.subText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

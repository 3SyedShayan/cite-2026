part of '../progress.dart';

class _MomentumSummaryRow extends StatelessWidget {
  final int consistencyPercent;
  final int currentStreak;
  final int bestStreak;

  const _MomentumSummaryRow({
    required this.consistencyPercent,
    required this.currentStreak,
    required this.bestStreak,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            value: '$consistencyPercent%',
            label: 'Consistency',
            valueColor: AppTheme.c.text,
          ),
        ),
        Space.x.t08,
        Expanded(
          child: _SummaryTile(
            value: '${currentStreak}d',
            label: 'Current streak',
            valueColor: currentStreak > 0 ? AppTheme.c.accent : AppTheme.c.text,
          ),
        ),
        Space.x.t08,
        Expanded(
          child: _SummaryTile(
            value: '${bestStreak}d',
            label: 'Best streak',
            valueColor: AppTheme.c.text,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String value;
  final String label;
  final Color valueColor;

  const _SummaryTile({
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      padding: Space.sym(10, 14),
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Column(
        children: [
          Text(value, style: AppText.stat.cl(valueColor)),
          Space.y.t04,
          Text(
            label,
            style: AppText.l1.cl(AppTheme.c.subText),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

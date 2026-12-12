part of '../settings.dart';

class _DailyGoalSection extends StatelessWidget {
  final int dailyGoalMinutes;
  final ValueChanged<int> onGoalChanged;

  const _DailyGoalSection({
    required this.dailyGoalMinutes,
    required this.onGoalChanged,
  });

  static const _goalOptions = [30, 60, 90, 120];

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STUDY GOAL',
          style: AppText.l1b
              .cl(AppTheme.c.inkFaint)
              .copyWith(letterSpacing: 1.2),
        ),
        Space.y.t12,
        Container(
          padding: Space.a.t16,
          decoration: BoxDecoration(
            color: AppTheme.c.specBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.c.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.flag_rounded, size: 20, color: AppTheme.c.accent),
                  Space.x.t12,
                  Expanded(
                    child: Text(
                      'Daily study target',
                      style: AppText.b1b.cl(AppTheme.c.text),
                    ),
                  ),
                  Text(
                    '$dailyGoalMinutes min',
                    style: AppText.b2b.cl(AppTheme.c.accent),
                  ),
                ],
              ),
              Space.y.t12,
              Row(
                children: [
                  for (var i = 0; i < _goalOptions.length; i++) ...[
                    if (i > 0) Space.x.t08,
                    Expanded(
                      child: GestureDetector(
                        onTap: () => onGoalChanged(_goalOptions[i]),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: AppProps.fast,
                          curve: Curves.easeOutCubic,
                          padding: Space.sym(8, 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dailyGoalMinutes == _goalOptions[i]
                                ? AppTheme.c.accent.withValues(alpha: 0.14)
                                : AppTheme.c.subBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: dailyGoalMinutes == _goalOptions[i]
                                  ? AppTheme.c.accent
                                  : AppTheme.c.border,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            '${_goalOptions[i]}m',
                            style: AppText.b2b.cl(
                              dailyGoalMinutes == _goalOptions[i]
                                  ? AppTheme.c.accent
                                  : AppTheme.c.text,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

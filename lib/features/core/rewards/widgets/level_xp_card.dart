import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/models/level_info.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

/// Displays current level, rank title, total XP, and animated progress bar.
class LevelXpCard extends StatelessWidget {
  final LevelInfo levelInfo;
  final int weeklyPoints;
  final String? actionLabel;
  final VoidCallback? onTap;
  final VoidCallback? onActionTap;

  const LevelXpCard({
    super.key,
    required this.levelInfo,
    required this.weeklyPoints,
    this.actionLabel,
    this.onTap,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);

    final content = Container(
      padding: Space.a.t20,
      decoration: AppProps.cardSpecDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: Space.sym(10, 5),
                decoration: BoxDecoration(
                  color: AppTheme.c.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppProps.radiusMd),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.stars_rounded,
                      size: 14,
                      color: AppTheme.c.primary,
                    ),
                    Space.x.t04,
                    Text(
                      'LV ${levelInfo.level}',
                      style: AppText.l1b.cl(AppTheme.c.primary),
                    ),
                  ],
                ),
              ),
              Space.x.t12,
              Expanded(
                child: Text(
                  levelInfo.rankTitle,
                  style: AppText.h3b.cl(AppTheme.c.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (actionLabel != null && onActionTap != null)
                AppTouch(
                  onTap: onActionTap!,
                  child: Padding(
                    padding: Space.sym(6, 4),
                    child: Text(
                      actionLabel!,
                      style: AppText.l1b.cl(AppTheme.c.primary),
                    ),
                  ),
                ),
            ],
          ),
          Space.y.t16,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${levelInfo.totalPoints}',
                style: AppText.h1b.cl(AppTheme.c.text),
              ),
              Space.x.t04,
              Text(
                'XP total',
                style: AppText.b2.cl(AppTheme.c.subText),
              ),
              const Spacer(),
              Text(
                '+$weeklyPoints XP this week',
                style: AppText.l1b.cl(AppTheme.c.accent),
              ),
            ],
          ),
          Space.y.t12,
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              duration: AppProps.medium,
              curve: Curves.easeOutCubic,
              tween: Tween<double>(begin: 0, end: levelInfo.progress),
              builder: (context, value, _) {
                return LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  backgroundColor: AppTheme.c.emptyCell,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.c.primary),
                );
              },
            ),
          ),
          Space.y.t08,
          Row(
            children: [
              Text(
                '${levelInfo.xpIntoLevel} / ${levelInfo.xpRequiredForLevel} XP',
                style: AppText.l1.cl(AppTheme.c.subText),
              ),
              const Spacer(),
              Text(
                '${levelInfo.xpRemaining} XP to Lv ${levelInfo.level + 1}',
                style: AppText.l1.cl(AppTheme.c.inkFaint),
              ),
            ],
          ),
        ],
      ),
    );

    final tapCallback = onTap;
    if (tapCallback == null) return content;
    return AppTouch(onTap: tapCallback, child: content);
  }
}

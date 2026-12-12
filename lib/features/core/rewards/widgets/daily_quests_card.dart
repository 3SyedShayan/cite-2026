import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/models/daily_quest.dart';

/// Card listing today's 3 auto-evaluated daily quests and their XP rewards.
class DailyQuestsCard extends StatelessWidget {
  final List<DailyQuest> quests;

  const DailyQuestsCard({
    super.key,
    required this.quests,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final completedCount = quests.where((q) => q.isCompleted).length;

    return Container(
      padding: Space.a.t20,
      decoration: AppProps.cardSpecDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'DAILY QUESTS',
                style: AppText.l1b
                    .cl(AppTheme.c.inkFaint)
                    .copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Text(
                '$completedCount / ${quests.length} done',
                style: AppText.l1b.cl(
                  completedCount == quests.length && quests.isNotEmpty
                      ? AppTheme.c.success
                      : AppTheme.c.subText,
                ),
              ),
            ],
          ),
          Space.y.t12,
          for (var i = 0; i < quests.length; i++) ...[
            if (i > 0) Space.y.t12,
            _QuestRow(quest: quests[i]),
          ],
        ],
      ),
    );
  }
}

class _QuestRow extends StatelessWidget {
  final DailyQuest quest;

  const _QuestRow({required this.quest});

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final isDone = quest.isCompleted;
    final accent = isDone ? AppTheme.c.success : AppTheme.c.accent;

    return Container(
      padding: Space.a.t12,
      decoration: BoxDecoration(
        color: isDone
            ? AppTheme.c.success.withValues(alpha: 0.08)
            : AppTheme.c.subBackground,
        borderRadius: BorderRadius.circular(AppProps.radiusLg),
        border: Border.all(
          color: isDone
              ? AppTheme.c.success.withValues(alpha: 0.3)
              : AppTheme.c.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isDone
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: accent,
              ),
              Space.x.t08,
              Expanded(
                child: Text(
                  quest.title,
                  style: AppText.b1b.cl(AppTheme.c.text),
                ),
              ),
              Container(
                padding: Space.sym(8, 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppProps.radiusMd),
                ),
                child: Text(
                  '+${quest.bonusXp} XP',
                  style: AppText.l1b.cl(accent),
                ),
              ),
            ],
          ),
          Space.y.t04,
          Text(
            quest.subtitle,
            style: AppText.l1.cl(AppTheme.c.subText),
          ),
          Space.y.t08,
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: quest.progress,
                    minHeight: 6,
                    backgroundColor: AppTheme.c.emptyCell,
                    valueColor: AlwaysStoppedAnimation<Color>(accent),
                  ),
                ),
              ),
              Space.x.t12,
              Text(
                '${quest.clampedCurrent}/${quest.targetValue}',
                style: AppText.l1b.cl(AppTheme.c.subText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

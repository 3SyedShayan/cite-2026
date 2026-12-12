import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';
import 'package:detox/features/core/rewards/models/badge_progress.dart';
import 'package:detox/features/core/rewards/widgets/badge_detail_sheet.dart';
import 'package:detox/shared/widgets/forms/chips/app_choice_chip.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

/// Filterable achievement badges showcase grid.
class BadgeGrid extends StatefulWidget {
  final List<BadgeProgress> badges;

  const BadgeGrid({
    super.key,
    required this.badges,
  });

  @override
  State<BadgeGrid> createState() => _BadgeGridState();
}

class _BadgeGridState extends State<BadgeGrid> {
  BadgeCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final unlockedTotal = widget.badges.where((b) => b.isUnlocked).length;
    final filtered = _selectedCategory == null
        ? widget.badges
        : widget.badges
              .where((b) => b.definition.category == _selectedCategory)
              .toList();

    return Container(
      padding: Space.a.t20,
      decoration: AppProps.cardSpecDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'BADGES',
                style: AppText.l1b
                    .cl(AppTheme.c.inkFaint)
                    .copyWith(letterSpacing: 1.2),
              ),
              const Spacer(),
              Text(
                '$unlockedTotal / ${widget.badges.length} earned',
                style: AppText.l1b.cl(AppTheme.c.primary),
              ),
            ],
          ),
          Space.y.t12,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                AppChoiceChip(
                  label: const Text('All'),
                  selected: _selectedCategory == null,
                  onSelected: (_) => setState(() => _selectedCategory = null),
                ),
                for (final category in BadgeCategory.values) ...[
                  Space.x.t08,
                  AppChoiceChip(
                    label: Text(category.label),
                    selected: _selectedCategory == category,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = category),
                  ),
                ],
              ],
            ),
          ),
          Space.y.t16,
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.18,
            ),
            itemBuilder: (context, index) {
              final item = filtered[index];
              return _BadgeTile(
                badgeProgress: item,
                onTap: () => showBadgeDetailSheet(
                  context,
                  badgeProgress: item,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BadgeTile extends StatelessWidget {
  final BadgeProgress badgeProgress;
  final VoidCallback onTap;

  const _BadgeTile({
    required this.badgeProgress,
    required this.onTap,
  });

  Color _tierColor() => switch (badgeProgress.definition.tier) {
    BadgeTier.bronze => AppTheme.c.warning,
    BadgeTier.silver => AppTheme.c.subText,
    BadgeTier.gold => AppTheme.c.accent,
    BadgeTier.platinum => AppTheme.c.primary,
  };

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final def = badgeProgress.definition;
    final unlocked = badgeProgress.isUnlocked;
    final tierColor = _tierColor();

    return AppTouch(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppProps.fast,
        padding: Space.a.t12,
        decoration: BoxDecoration(
          color: unlocked
              ? tierColor.withValues(alpha: 0.1)
              : AppTheme.c.subBackground,
          borderRadius: BorderRadius.circular(AppProps.radiusLg),
          border: Border.all(
            color: unlocked
                ? tierColor.withValues(alpha: 0.45)
                : AppTheme.c.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: Space.a.t08,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? tierColor.withValues(alpha: 0.16)
                        : AppTheme.c.emptyCell,
                    borderRadius: BorderRadius.circular(AppProps.radiusMd),
                  ),
                  child: Icon(
                    def.icon,
                    size: 18,
                    color: unlocked ? tierColor : AppTheme.c.inkFaint,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: Space.sym(6, 2),
                  decoration: BoxDecoration(
                    color: AppTheme.c.background,
                    borderRadius: BorderRadius.circular(AppProps.radiusSm),
                  ),
                  child: Text(
                    def.tier.label,
                    style: AppText.l1b.cl(
                      unlocked ? tierColor : AppTheme.c.inkFaint,
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              def.name,
              style: AppText.b2b.cl(
                unlocked ? AppTheme.c.text : AppTheme.c.subText,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Space.y.t04,
            if (unlocked)
              Text(
                'Unlocked · +${def.tier.bonusXp} XP',
                style: AppText.l1.cl(AppTheme.c.success),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: badgeProgress.progress,
                  minHeight: 4,
                  backgroundColor: AppTheme.c.emptyCell,
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.c.primary),
                ),
              ),
              Space.y.t04,
              Text(
                '${badgeProgress.clampedCurrent} / ${badgeProgress.targetValue}',
                style: AppText.l1.cl(AppTheme.c.inkFaint),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';
import 'package:detox/features/core/rewards/models/reward_grant_result.dart';
import 'package:detox/shared/widgets/animations/bottom_animation.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/design/modals/app_modal_base.dart';

/// Presents a celebratory modal for level-ups and newly unlocked badges.
Future<void> showBadgeUnlockSheet(
  BuildContext context, {
  required RewardGrantResult grantResult,
}) {
  HapticFeedback.heavyImpact();
  return showAppModalSheet<void>(
    context,
    builder: (sheetCtx) => _BadgeUnlockSheet(
      grantResult: grantResult,
      onContinue: () => Navigator.of(sheetCtx).pop(),
    ),
  );
}

class _BadgeUnlockSheet extends StatelessWidget {
  final RewardGrantResult grantResult;
  final VoidCallback onContinue;

  const _BadgeUnlockSheet({
    required this.grantResult,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final leveledUp = grantResult.leveledUp;
    final badges = grantResult.newlyUnlockedBadges;

    final title = leveledUp
        ? 'Level ${grantResult.newLevelInfo.level} Unlocked!'
        : badges.length == 1
        ? 'Badge Unlocked!'
        : '${badges.length} Badges Unlocked!';
    final subtitle = leveledUp
        ? 'You reached ${grantResult.newLevelInfo.rankTitle} · +${grantResult.pointsAwarded} XP'
        : '+${grantResult.pointsAwarded} XP earned';

    return AppModalBase(
      icon: Icon(
        leveledUp ? Icons.auto_awesome_rounded : Icons.emoji_events_rounded,
        color: AppTheme.c.primary,
      ),
      title: title,
      subtitle: subtitle,
      actions: [
        AppButton(
          label: 'Awesome',
          style: .primary,
          mainAxisSize: .max,
          onTap: onContinue,
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < badges.length; i++) ...[
            if (i > 0) Space.y.t12,
            _UnlockedBadgeItem(badge: badges[i]).withBottomAnimation(),
          ],
        ],
      ),
    );
  }
}

class _UnlockedBadgeItem extends StatelessWidget {
  final BadgeDefinition badge;

  const _UnlockedBadgeItem({required this.badge});

  Color _tierColor() => switch (badge.tier) {
    BadgeTier.bronze => AppTheme.c.warning,
    BadgeTier.silver => AppTheme.c.subText,
    BadgeTier.gold => AppTheme.c.accent,
    BadgeTier.platinum => AppTheme.c.primary,
  };

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final accent = _tierColor();

    return Container(
      padding: Space.a.t16,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppProps.radiusLg),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            padding: Space.a.t12,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(badge.icon, size: 24, color: accent),
          ),
          Space.x.t12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge.name,
                  style: AppText.b1b.cl(AppTheme.c.text),
                ),
                Space.y.t04,
                Text(
                  badge.description,
                  style: AppText.l1.cl(AppTheme.c.subText),
                ),
              ],
            ),
          ),
          Space.x.t08,
          Text(
            '+${badge.tier.bonusXp} XP',
            style: AppText.l1b.cl(accent),
          ),
        ],
      ),
    );
  }
}

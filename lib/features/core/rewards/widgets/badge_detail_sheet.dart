import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/rewards/models/badge_definition.dart';
import 'package:detox/features/core/rewards/models/badge_progress.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/design/modals/app_modal_base.dart';

/// Opens a bottom sheet inspecting [badgeProgress].
Future<void> showBadgeDetailSheet(
  BuildContext context, {
  required BadgeProgress badgeProgress,
}) {
  return showAppModalSheet<void>(
    context,
    builder: (sheetCtx) => _BadgeDetailSheet(
      badgeProgress: badgeProgress,
      onClose: () => Navigator.of(sheetCtx).pop(),
    ),
  );
}

class _BadgeDetailSheet extends StatelessWidget {
  final BadgeProgress badgeProgress;
  final VoidCallback onClose;

  const _BadgeDetailSheet({
    required this.badgeProgress,
    required this.onClose,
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
    final accent = unlocked ? _tierColor() : AppTheme.c.inkFaint;
    final dateText = badgeProgress.unlockedAt != null
        ? DateFormat.yMMMd().format(badgeProgress.unlockedAt!.toLocal())
        : null;

    return AppModalBase(
      icon: Icon(def.icon, color: accent),
      title: def.name,
      subtitle: '${def.tier.label} · +${def.tier.bonusXp} XP',
      actions: [
        AppButton(
          label: 'Close',
          style: .creamy,
          mainAxisSize: .max,
          onTap: onClose,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            def.description,
            style: AppText.b1.cl(AppTheme.c.text),
          ),
          Space.y.t16,
          Container(
            padding: Space.a.t12,
            decoration: AppProps.cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      unlocked ? 'Unlocked' : 'Progress',
                      style: AppText.b2b.cl(
                        unlocked ? AppTheme.c.success : AppTheme.c.text,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${badgeProgress.clampedCurrent} / ${badgeProgress.targetValue}',
                      style: AppText.b2b.cl(AppTheme.c.subText),
                    ),
                  ],
                ),
                Space.y.t08,
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: badgeProgress.progress,
                    minHeight: 7,
                    backgroundColor: AppTheme.c.emptyCell,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      unlocked ? AppTheme.c.success : AppTheme.c.primary,
                    ),
                  ),
                ),
                if (dateText != null) ...[
                  Space.y.t08,
                  Text(
                    'Earned on $dateText',
                    style: AppText.l1.cl(AppTheme.c.subText),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

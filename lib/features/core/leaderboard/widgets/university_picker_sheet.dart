import 'dart:async';

import 'package:flutter/material.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/domain/university_catalog.dart';
import 'package:detox/features/core/leaderboard/models/university_option.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/design/modals/app_modal_base.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

/// Opens a clean list sheet to pick or switch the user's university.
Future<void> showUniversityPickerSheet(BuildContext context) {
  return showAppModalSheet<void>(
    context,
    builder: (sheetCtx) => _UniversityPickerSheet(
      onDismiss: () => Navigator.of(sheetCtx).pop(),
    ),
  );
}

class _UniversityPickerSheet extends StatelessWidget {
  final VoidCallback onDismiss;

  const _UniversityPickerSheet({required this.onDismiss});

  void _select(BuildContext context, String? universityId) {
    final uid = AuthCubit.c(context).state.user?.uid;
    if (uid == null || uid.isEmpty) {
      onDismiss();
      return;
    }
    final profile = RewardsCubit.c(context).state.profile;
    final authUser = AuthCubit.c(context).state.user;
    unawaited(
      LeaderboardCubit.c(context).selectUniversity(
        uid: uid,
        newCommunityId: universityId,
        profile: profile,
        authUser: authUser,
      ),
    );
    onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final selectedId = LeaderboardCubit.c(context, true).state.communityId;

    return AppModalBase(
      icon: Icon(Icons.school_rounded, color: AppTheme.c.primary),
      title: 'Choose Your University',
      subtitle: 'See your weekly XP and level rank alongside classmates',
      scrollable: true,
      actions: [
        if (selectedId != null)
          AppButton(
            label: 'Leave University',
            style: .error,
            mainAxisSize: .max,
            onTap: () => _select(context, null),
          ),
        AppButton(
          label: 'Cancel',
          style: .creamy,
          mainAxisSize: .max,
          onTap: onDismiss,
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < UniversityCatalog.all.length; i++) ...[
            if (i > 0) Space.y.t08,
            _UniversityOptionTile(
              option: UniversityCatalog.all[i],
              isSelected: UniversityCatalog.all[i].id == selectedId,
              onTap: () => _select(context, UniversityCatalog.all[i].id),
            ),
          ],
        ],
      ),
    );
  }
}

class _UniversityOptionTile extends StatelessWidget {
  final UniversityOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _UniversityOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return AppTouch(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppProps.fast,
        padding: Space.a.t12,
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.c.primary.withValues(alpha: 0.1)
              : AppTheme.c.subBackground,
          borderRadius: BorderRadius.circular(AppProps.radiusLg),
          border: Border.all(
            color: isSelected
                ? AppTheme.c.primary
                : AppTheme.c.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: Space.sym(10, 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.c.primary.withValues(alpha: 0.16)
                    : AppTheme.c.emptyCell,
                borderRadius: BorderRadius.circular(AppProps.radiusMd),
              ),
              child: Text(
                option.shortName,
                style: AppText.l1b.cl(
                  isSelected ? AppTheme.c.primary : AppTheme.c.text,
                ),
              ),
            ),
            Space.x.t12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.name,
                    style: AppText.b2b.cl(AppTheme.c.text),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Space.y.t04,
                  Text(
                    option.city,
                    style: AppText.l1.cl(AppTheme.c.subText),
                  ),
                ],
              ),
            ),
            if (isSelected) ...[
              Space.x.t08,
              Icon(
                Icons.check_circle_rounded,
                size: 20,
                color: AppTheme.c.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

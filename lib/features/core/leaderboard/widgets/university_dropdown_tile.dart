import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/auth/viewmodel/cubit.dart';
import 'package:detox/features/core/leaderboard/domain/university_catalog.dart';
import 'package:detox/features/core/leaderboard/viewmodel/cubit.dart';
import 'package:detox/features/core/rewards/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';
import 'package:detox/shared/widgets/forms/dropdown/app_dropdown_field.dart';

/// Single-dropdown section inside [SettingsScreen] to join, switch, or leave a university.
class UniversityDropdownTile extends StatelessWidget {
  const UniversityDropdownTile({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return BlocConsumer<LeaderboardCubit, LeaderboardState>(
      listenWhen: (prev, curr) =>
          prev.switchUniversity != curr.switchUniversity,
      listener: (context, state) {
        if (state.switchUniversity.isFailed) {
          SnackbarService.instance.showError(
            state.switchUniversity.errorMessage,
            context: context,
          );
        } else if (state.switchUniversity.isSuccess) {
          final uni = UniversityCatalog.byId(state.communityId);
          final message = uni != null
              ? 'Joined ${uni.shortName} weekly leaderboard'
              : 'Left university community';
          SnackbarService.instance.showSuccess(message, context: context);
        }
      },
      builder: (context, state) {
        final isBusy = state.switchUniversity.isLoading;
        final currentId = UniversityCatalog.byId(state.communityId)?.id;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'UNIVERSITY COMMUNITY',
              style: AppText.l1b
                  .cl(AppTheme.c.inkFaint)
                  .copyWith(letterSpacing: 1.2),
            ),
            Space.y.t12,
            Container(
              padding: Space.a.t16,
              decoration: AppProps.cardSpecDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String?>(
                    initialValue: currentId,
                    isExpanded: true,
                    menuMaxHeight: appDropdownMenuMaxHeight,
                    decoration: appDropdownFieldDecoration(
                      label: 'University',
                      hint: 'Select your university',
                      icon: Icons.school_rounded,
                      suffixTrailing:
                          isBusy ? const AppDropdownFieldProgress() : null,
                    ),
                    selectedItemBuilder: (context) => [
                      appDropdownCollapsedLabel('None (Not in a community)'),
                      for (final uni in UniversityCatalog.all)
                        appDropdownCollapsedLabel(
                          '${uni.shortName} — ${uni.name}',
                        ),
                    ],
                    items: [
                      appDropdownMenuItem<String?>(
                        value: null,
                        text: 'None (Not in a community)',
                        showDividerBelow: true,
                      ),
                      for (var i = 0; i < UniversityCatalog.all.length; i++)
                        appDropdownMenuItem<String?>(
                          value: UniversityCatalog.all[i].id,
                          text:
                              '${UniversityCatalog.all[i].shortName} — ${UniversityCatalog.all[i].name}',
                          showDividerBelow:
                              i < UniversityCatalog.all.length - 1,
                        ),
                    ],
                    onChanged: isBusy
                        ? null
                        : (selectedId) {
                            final uid = AuthCubit.c(context).state.user?.uid;
                            if (uid == null || uid.isEmpty) return;
                            final profile =
                                RewardsCubit.c(context).state.profile;
                            final authUser = AuthCubit.c(context).state.user;
                            unawaited(
                              LeaderboardCubit.c(context).selectUniversity(
                                uid: uid,
                                newCommunityId: selectedId,
                                profile: profile,
                                authUser: authUser,
                              ),
                            );
                          },
                  ),
                  Space.y.t08,
                  Text(
                    'Switch anytime — your XP, level, and badges stay with you.',
                    style: AppText.l1.cl(AppTheme.c.subText),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

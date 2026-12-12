import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/focus/domain/debug_focus_config.dart';
import 'package:detox/features/core/focus/models/active_focus_session.dart';
import 'package:detox/features/core/focus/models/focus_session_record.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/features/support/settings/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/core/buttons/button.dart';
import 'package:detox/shared/widgets/core/header/app_page_header.dart';
import 'package:detox/shared/widgets/core/screen/screen.dart';
import 'package:detox/shared/widgets/feedback/app_snackbars.dart';

part 'widgets/_preset_selector.dart';
part 'widgets/_timer_ring_card.dart';
part 'widgets/_today_sessions_summary.dart';

class FocusScreen extends StatelessWidget {
  const FocusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    App.init(context);

    return Screen(
      scaffoldBackgroundColor: Colors.transparent,
      belowBuilders: const [_FocusCompletionListener()],
      child: SafeArea(
        child: BlocBuilder<FocusCubit, FocusState>(
          builder: (context, focusState) {
            final dailyGoalMinutes = context.select<SettingsCubit, int>(
              (c) => c.state.settings.dailyGoalMinutes,
            );

            return ListView(
              padding: Space.h.t20,
              children: [
                AppPageHeader.tab(
                  title: 'Focus',
                  subtitle: 'Stay in flow, one session at a time',
                  padding: Space.t.t16 + Space.b.t12,
                ),
                _PresetSelector(
                  selectedMinutes: focusState.selectedMinutes,
                  isDebugSelected: focusState.isDebugDurationSelected,
                  locked: focusState.hasActiveSession,
                  onSelectMinutes: (m) =>
                      FocusCubit.c(context).selectPresetMinutes(m),
                  onSelectDebug: () =>
                      FocusCubit.c(context).selectDebugPreset(),
                ),
                Space.y.t20,
                _TimerRingCard(
                  state: focusState,
                  onStart: () {
                    HapticFeedback.mediumImpact();
                    FocusCubit.c(context).startSession();
                  },
                  onPause: () {
                    HapticFeedback.selectionClick();
                    FocusCubit.c(context).pauseTimer();
                  },
                  onResume: () {
                    HapticFeedback.selectionClick();
                    FocusCubit.c(context).resumeTimer();
                  },
                  onComplete: () {
                    HapticFeedback.mediumImpact();
                    FocusCubit.c(context).completeSession();
                  },
                  onReset: () {
                    HapticFeedback.selectionClick();
                    FocusCubit.c(context).resetTimer();
                  },
                ),
                Space.y.t20,
                _TodaySessionsSummary(
                  todayMinutes: focusState.todayMinutes,
                  dailyGoalMinutes: dailyGoalMinutes,
                  todaySessions: focusState.todaySessions,
                ),
                Space.y.t24,
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FocusCompletionListener extends StatelessWidget {
  const _FocusCompletionListener();

  @override
  Widget build(BuildContext context) {
    return BlocListener<FocusCubit, FocusState>(
      listenWhen: (prev, curr) => prev.complete.action != curr.complete.action,
      listener: (context, state) {
        if (state.complete.isFailed) {
          SnackbarService.instance.showError(
            state.complete.errorMessage,
            context: context,
          );
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}

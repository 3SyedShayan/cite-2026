part of '../focus.dart';

class _TimerRingCard extends StatelessWidget {
  final FocusState state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onComplete;
  final VoidCallback onReset;

  const _TimerRingCard({
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onComplete,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final session = state.activeSession;
    final now = state.effectiveNow;

    final Duration displayDuration;
    final double progress;
    final String statusLabel;
    final Color ringColor;

    if (session == null) {
      final secs =
          (kEnableDebugFocusTimer && state.isDebugDurationSelected)
              ? kDebugFocusDurationSeconds
              : state.selectedMinutes * 60;
      displayDuration = Duration(seconds: secs);
      progress = 0.0;
      statusLabel = 'READY';
      ringColor = AppTheme.c.primary;
    } else if (session.hasCompleted) {
      displayDuration = Duration.zero;
      progress = 1.0;
      statusLabel = 'COMPLETED';
      ringColor = AppTheme.c.success;
    } else if (session.isPaused) {
      displayDuration = session.remainingDuration(now);
      progress = session.progress(now);
      statusLabel = 'PAUSED';
      ringColor = AppTheme.c.warning;
    } else {
      displayDuration = session.remainingDuration(now);
      progress = session.progress(now);
      statusLabel = 'FOCUSING';
      ringColor = AppTheme.c.accent;
    }

    final timeString = ActiveFocusSession.formatCountdown(displayDuration);

    return Container(
      padding: Space.a.t24,
      decoration: BoxDecoration(
        color: AppTheme.c.specBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.c.border, width: 1),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 210,
            height: 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 210,
                  height: 210,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: AppTheme.c.emptyCell,
                    valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: Space.sym(10, 4),
                      decoration: BoxDecoration(
                        color: ringColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusLabel,
                        style: AppText.l1b.cl(ringColor).copyWith(
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    Space.y.t12,
                    Text(
                      timeString,
                      style: AppText.heroStat
                          .cl(AppTheme.c.text)
                          .copyWith(
                            fontSize: 44,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Space.y.t24,
          if (session == null)
            AppButton(
              label: 'Start Focus Session',
              icon: Icons.play_arrow_rounded,
              style: .primary,
              size: .large,
              mainAxisSize: .max,
              onTap: onStart,
            )
          else if (session.hasCompleted) ...[
            AppButton(
              label: 'Complete & Log Session',
              icon: Icons.check_circle_rounded,
              style: .primary,
              size: .large,
              mainAxisSize: .max,
              onTap: onComplete,
            ),
            Space.y.t12,
            AppButton(
              label: 'Discard',
              style: .creamy,
              size: .small,
              mainAxisSize: .max,
              onTap: onReset,
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: session.isPaused ? 'Resume' : 'Pause',
                    icon: session.isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    style: .primary,
                    size: .medium,
                    mainAxisSize: .max,
                    onTap: session.isPaused ? onResume : onPause,
                  ),
                ),
                Space.x.t12,
                Expanded(
                  child: AppButton(
                    label: 'Complete',
                    icon: Icons.check_rounded,
                    style: .creamy,
                    size: .medium,
                    mainAxisSize: .max,
                    onTap: onComplete,
                  ),
                ),
              ],
            ),
            Space.y.t08,
            TextButton(
              onPressed: onReset,
              child: Text(
                'Reset Timer',
                style: AppText.b2b.cl(AppTheme.c.subText),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:detox/configs/configs.dart';
import 'package:detox/features/core/focus/models/active_focus_session.dart';
import 'package:detox/features/core/focus/viewmodel/cubit.dart';
import 'package:detox/shared/widgets/headless/app_touch.dart';

/// Docked compact bar displayed above the bottom navigation bar whenever the
/// user has an active focus session while browsing other tabs.
class ActiveFocusBanner extends StatelessWidget {
  final VoidCallback onTapBanner;
  final VoidCallback onComplete;

  const ActiveFocusBanner({
    super.key,
    required this.onTapBanner,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final cubit = FocusCubit.maybeOf(context);
    if (cubit == null) return const SizedBox.shrink();

    return BlocBuilder<FocusCubit, FocusState>(
      builder: (context, state) {
        final session = state.activeSession;
        return AnimatedSwitcher(
          duration: AppProps.medium,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.bottomCenter,
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: session == null
              ? const SizedBox.shrink(key: ValueKey('focus_banner_empty'))
              : _BannerCard(
                  key: ValueKey('focus_banner_${session.sessionId}'),
                  session: session,
                  now: state.effectiveNow,
                  onTap: onTapBanner,
                  onTogglePause: () {
                    HapticFeedback.selectionClick();
                    if (session.isPaused) {
                      FocusCubit.c(context).resumeTimer();
                    } else {
                      FocusCubit.c(context).pauseTimer();
                    }
                  },
                  onComplete: () {
                    HapticFeedback.mediumImpact();
                    onComplete();
                  },
                ),
        );
      },
    );
  }
}

class _BannerCard extends StatelessWidget {
  final ActiveFocusSession session;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onTogglePause;
  final VoidCallback onComplete;

  const _BannerCard({
    super.key,
    required this.session,
    required this.now,
    required this.onTap,
    required this.onTogglePause,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final accent =
        session.hasCompleted ? AppTheme.c.warning : AppTheme.c.accent;
    final progress = session.progress(now);
    final timeLabel = session.hasCompleted
        ? '00:00'
        : ActiveFocusSession.formatCountdown(session.remainingDuration(now));

    final statusText = session.hasCompleted
        ? 'TIME\'S UP'
        : (session.isPaused ? 'PAUSED' : 'FOCUSING');

    return Padding(
      padding: Space.only(0, SpaceToken.t12, SpaceToken.t08, SpaceToken.t12),
      child: AppTouch(
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppTheme.c.specBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: accent.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: Space.sym(SpaceToken.t12, SpaceToken.t08),
                child: Row(
                  children: [
                    _LiveStatusDot(
                      color: accent,
                      isPaused: session.isPaused,
                    ),
                    Space.x.t08,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            statusText,
                            style: AppText.l1b.cl(accent).copyWith(
                              fontSize: 9.5,
                              letterSpacing: 0.7,
                            ),
                          ),
                          Text(
                            '${session.plannedMinutes} min Focus Session',
                            style: AppText.b2b.cl(AppTheme.c.text),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Space.x.t08,
                    Container(
                      padding: Space.sym(SpaceToken.t08, SpaceToken.t04),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: AppProps.radiusMd.radius(),
                      ),
                      child: Text(
                        timeLabel,
                        style: AppText.l1b.cl(accent).copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (!session.hasCompleted) ...[
                      Space.x.t04,
                      _CompactBannerAction(
                        icon: session.isPaused
                            ? LucideIcons.play
                            : LucideIcons.pause,
                        tooltip: session.isPaused ? 'Resume' : 'Pause',
                        color: AppTheme.c.text,
                        background: AppTheme.c.subBackground,
                        onTap: onTogglePause,
                      ),
                    ],
                    Space.x.t04,
                    _CompactBannerAction(
                      icon: LucideIcons.check,
                      tooltip: 'Complete session',
                      color: AppTheme.c.onAccent,
                      background: AppTheme.c.success,
                      onTap: onComplete,
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: progress,
                minHeight: 3,
                backgroundColor: AppTheme.c.emptyCell,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveStatusDot extends StatelessWidget {
  final Color color;
  final bool isPaused;

  const _LiveStatusDot({required this.color, required this.isPaused});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: isPaused ? 0.1 : 0.18),
      ),
      child: Center(
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isPaused ? color.withValues(alpha: 0.5) : color,
          ),
        ),
      ),
    );
  }
}

class _CompactBannerAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  const _CompactBannerAction({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.background,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: AppTouch(
        onTap: onTap,
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppProps.radiusMd.radius(),
          ),
          child: Center(
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }
}

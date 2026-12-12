part of '../settings.dart';

class _HomeWidgetsSection extends StatefulWidget {
  const _HomeWidgetsSection();

  @override
  State<_HomeWidgetsSection> createState() => _HomeWidgetsSectionState();
}

class _HomeWidgetsSectionState extends State<_HomeWidgetsSection> {
  bool _pinSupported = false;
  late int _quoteOffset;

  HomeWidgetService get _service => HomeWidgetService.ins;

  @override
  void initState() {
    super.initState();
    _quoteOffset = _service.quoteOffset;
    unawaited(_checkPinSupport());
  }

  Future<void> _checkPinSupport() async {
    final supported = await _service.isPinWidgetSupported();
    if (!mounted) return;
    if (supported != _pinSupported) {
      setState(() => _pinSupported = supported);
    }
  }

  Future<void> _shuffleQuote() async {
    await _service.shuffleQuote();
    if (!mounted) return;
    setState(() => _quoteOffset = _service.quoteOffset);
    SnackbarService.instance.showSuccess(
      'Updated quote on your home screen widgets.',
      context: context,
    );
  }

  Future<void> _pinWidget(DetoxWidgetKind kind) async {
    await _service.requestPinWidget(kind);
    if (!mounted) return;
    SnackbarService.instance.showInfo(
      'Follow your launcher prompt to place the widget.',
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final now = DateTime.now();
    final quote = MotivationQuotes.quoteFor(now: now, offset: _quoteOffset);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HOME SCREEN WIDGETS',
          style: AppText.l1b
              .cl(AppTheme.c.inkFaint)
              .copyWith(letterSpacing: 1.2),
        ),
        Space.y.t12,
        Container(
          padding: Space.a.t16,
          decoration: AppProps.cardSpecDecoration(),
          child: BlocBuilder<FocusCubit, FocusState>(
            builder: (context, focusState) {
              return BlocBuilder<RewardsCubit, RewardsState>(
                builder: (context, rewardsState) {
                  return BlocBuilder<SettingsCubit, SettingsState>(
                    builder: (context, settingsState) {
                      final dailyGoal =
                          settingsState.settings.dailyGoalMinutes <= 0
                              ? 60
                              : settingsState.settings.dailyGoalMinutes;
                      final todayMinutes = focusState.todayMinutes;
                      final streak = focusState.streakStats(now);
                      final hasActive =
                          focusState.activeSession != null &&
                          !(focusState.activeSession?.hasCompleted ?? false);
                      final isPaused =
                          focusState.activeSession?.isPaused ?? false;
                      final nudge = MotivationQuotes.buildNudge(
                        isSignedIn: AuthCubit.c(context).state.user != null,
                        todayMinutes: todayMinutes,
                        dailyGoalMinutes: dailyGoal,
                        currentStreak: streak.current,
                        hasActiveSession: hasActive,
                        activeSessionPaused: isPaused,
                        now: now,
                      );
                      final nextQuest = rewardsState.dailyQuests
                          .where((q) => !q.isCompleted)
                          .firstOrNull;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _MotivationWidgetPreview(
                            todayMinutes: todayMinutes,
                            dailyGoalMinutes: dailyGoal,
                            currentStreak: streak.current,
                            level: rewardsState.levelInfo.level,
                            nudge: nudge,
                          ),
                          Space.y.t12,
                          _QuoteWidgetPreview(
                            quote: quote,
                            questTitle: nextQuest?.title ??
                                'All daily quests complete!',
                            questProgress: nextQuest != null
                                ? '${nextQuest.clampedCurrent} / ${nextQuest.targetValue}'
                                : '${rewardsState.dailyQuests.length} / ${rewardsState.dailyQuests.length}',
                          ),
                          Space.y.t12,
                          AppButton(
                            label: 'Shuffle Widget Quote',
                            icon: Icons.auto_awesome_rounded,
                            style: .creamy,
                            size: .small,
                            mainAxisSize: .max,
                            onTap: _shuffleQuote,
                          ),
                          if (_pinSupported) ...[
                            Space.y.t08,
                            Row(
                              children: [
                                Expanded(
                                  child: AppButton(
                                    label: 'Pin Focus',
                                    icon: Icons.add_to_home_screen_rounded,
                                    style: .primary,
                                    size: .small,
                                    mainAxisSize: .max,
                                    onTap: () => _pinWidget(
                                      DetoxWidgetKind.motivation,
                                    ),
                                  ),
                                ),
                                Space.x.t08,
                                Expanded(
                                  child: AppButton(
                                    label: 'Pin Quote',
                                    icon: Icons.format_quote_rounded,
                                    style: .primary,
                                    size: .small,
                                    mainAxisSize: .max,
                                    onTap: () =>
                                        _pinWidget(DetoxWidgetKind.quote),
                                  ),
                                ),
                              ],
                            ),
                          ] else ...[
                            Space.y.t12,
                            Text(
                              'Tip: Long-press your device Home Screen, tap Add Widget (+), and search for Detox.',
                              style: AppText.l1.cl(AppTheme.c.subText),
                            ),
                          ],
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MotivationWidgetPreview extends StatelessWidget {
  final int todayMinutes;
  final int dailyGoalMinutes;
  final int currentStreak;
  final int level;
  final String nudge;

  const _MotivationWidgetPreview({
    required this.todayMinutes,
    required this.dailyGoalMinutes,
    required this.currentStreak,
    required this.level,
    required this.nudge,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final progress = (todayMinutes / dailyGoalMinutes).clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final barColor = progress >= 1.0 ? AppTheme.c.success : AppTheme.c.accent;

    return Container(
      padding: Space.a.t12,
      decoration: AppProps.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'DAILY FOCUS WIDGET',
                style: AppText.l1b
                    .cl(AppTheme.c.inkFaint)
                    .copyWith(letterSpacing: 1.0),
              ),
              const Spacer(),
              Container(
                padding: Space.sym(8, 2),
                decoration: BoxDecoration(
                  color: AppTheme.c.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${currentStreak}d · Lv.$level',
                  style: AppText.l1b.cl(AppTheme.c.accent),
                ),
              ),
            ],
          ),
          Space.y.t08,
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$todayMinutes', style: AppText.h2b.cl(AppTheme.c.text)),
              Space.x.t04,
              Text(
                '/ ${dailyGoalMinutes}m',
                style: AppText.b2.cl(AppTheme.c.subText),
              ),
              const Spacer(),
              Text('$percent%', style: AppText.b2b.cl(barColor)),
            ],
          ),
          Space.y.t08,
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppTheme.c.emptyCell,
              valueColor: AlwaysStoppedAnimation<Color>(barColor),
            ),
          ),
          Space.y.t08,
          Text(
            nudge,
            style: AppText.l1.cl(AppTheme.c.subText),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuoteWidgetPreview extends StatelessWidget {
  final MotivationQuote quote;
  final String questTitle;
  final String questProgress;

  const _QuoteWidgetPreview({
    required this.quote,
    required this.questTitle,
    required this.questProgress,
  });

  @override
  Widget build(BuildContext context) {
    App.init(context);
    return Container(
      padding: Space.a.t12,
      decoration: AppProps.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DAILY QUOTE & QUEST WIDGET',
            style: AppText.l1b
                .cl(AppTheme.c.accent)
                .copyWith(letterSpacing: 1.0),
          ),
          Space.y.t08,
          Text(
            '“${quote.text}”',
            style: AppText.b2b.cl(AppTheme.c.text),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          Space.y.t04,
          Text(
            '— ${quote.author}',
            style: AppText.l1.cl(AppTheme.c.subText),
          ),
          Space.y.t08,
          Container(
            padding: Space.sym(10, 6),
            decoration: BoxDecoration(
              color: AppTheme.c.specBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.c.border, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    questTitle,
                    style: AppText.l1.cl(AppTheme.c.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Space.x.t08,
                Text(
                  questProgress,
                  style: AppText.l1b.cl(AppTheme.c.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:math';

import 'package:equatable/equatable.dart';
import 'package:detox/features/core/focus/domain/streak_calculator.dart';
import 'package:detox/features/support/home_widgets/domain/motivation_quotes.dart';

/// Shared key-value storage constants and immutable payload synced between
/// Flutter and native Android (`AppWidgetProvider`) / iOS (`WidgetKit`) widgets.
abstract class HomeWidgetKeys {
  static const String isSignedIn = 'detox_is_signed_in';
  static const String dateKey = 'detox_date_key';
  static const String todayMinutes = 'detox_today_minutes';
  static const String dailyGoalMinutes = 'detox_daily_goal_minutes';
  static const String todaySessions = 'detox_today_sessions';
  static const String currentStreak = 'detox_current_streak';
  static const String longestStreak = 'detox_longest_streak';
  static const String level = 'detox_level';
  static const String rankTitle = 'detox_rank_title';
  static const String totalPoints = 'detox_total_points';
  static const String weeklyPoints = 'detox_weekly_points';
  static const String nextQuestTitle = 'detox_next_quest_title';
  static const String nextQuestProgress = 'detox_next_quest_progress';
  static const String completedQuests = 'detox_completed_quests';
  static const String totalQuests = 'detox_total_quests';
  static const String hasActiveSession = 'detox_has_active_session';
  static const String activePaused = 'detox_active_paused';
  static const String activeTargetEndMs = 'detox_active_target_end_ms';
  static const String activeRemainingLabel = 'detox_active_remaining_label';
  static const String quoteText = 'detox_quote_text';
  static const String quoteAuthor = 'detox_quote_author';
  static const String nudgeText = 'detox_nudge_text';
  static const String quoteOffset = 'detox_quote_offset';
  static const String themeMode = 'detox_theme_mode';
  static const String updatedAtMs = 'detox_updated_at_ms';
}

/// Immutable motivational snapshot persisted to native home screen widget storage.
class MotivationWidgetSnapshot extends Equatable {
  final bool isSignedIn;
  final String dateKey;
  final int todayMinutes;
  final int dailyGoalMinutes;
  final int todaySessions;
  final int currentStreak;
  final int longestStreak;
  final int level;
  final String rankTitle;
  final int totalPoints;
  final int weeklyPoints;
  final String nextQuestTitle;
  final String nextQuestProgress;
  final int completedQuestsCount;
  final int totalQuestsCount;
  final bool hasActiveSession;
  final bool activeSessionPaused;
  final int activeTargetEndEpochMs;
  final String activeRemainingLabel;
  final String quoteText;
  final String quoteAuthor;
  final String nudgeText;
  final int quoteOffset;
  final String themeMode;
  final int updatedAtEpochMs;

  const MotivationWidgetSnapshot({
    required this.isSignedIn,
    required this.dateKey,
    required this.todayMinutes,
    required this.dailyGoalMinutes,
    required this.todaySessions,
    required this.currentStreak,
    required this.longestStreak,
    required this.level,
    required this.rankTitle,
    required this.totalPoints,
    required this.weeklyPoints,
    required this.nextQuestTitle,
    required this.nextQuestProgress,
    required this.completedQuestsCount,
    required this.totalQuestsCount,
    required this.hasActiveSession,
    required this.activeSessionPaused,
    required this.activeTargetEndEpochMs,
    required this.activeRemainingLabel,
    required this.quoteText,
    required this.quoteAuthor,
    required this.nudgeText,
    required this.quoteOffset,
    required this.themeMode,
    required this.updatedAtEpochMs,
  });

  /// Default signed-out snapshot shown before authentication or after logout.
  factory MotivationWidgetSnapshot.signedOut({
    required DateTime now,
    String themeMode = 'system',
  }) {
    final quote = MotivationQuotes.quoteFor(now: now);
    return MotivationWidgetSnapshot(
      isSignedIn: false,
      dateKey: StreakCalculator.formatDateKey(now),
      todayMinutes: 0,
      dailyGoalMinutes: 60,
      todaySessions: 0,
      currentStreak: 0,
      longestStreak: 0,
      level: 1,
      rankTitle: 'Focus Initiate',
      totalPoints: 0,
      weeklyPoints: 0,
      nextQuestTitle: 'Sign in to start your daily quests',
      nextQuestProgress: '0 / 1',
      completedQuestsCount: 0,
      totalQuestsCount: 0,
      hasActiveSession: false,
      activeSessionPaused: false,
      activeTargetEndEpochMs: 0,
      activeRemainingLabel: '',
      quoteText: quote.text,
      quoteAuthor: quote.author,
      nudgeText: MotivationQuotes.buildNudge(
        isSignedIn: false,
        todayMinutes: 0,
        dailyGoalMinutes: 60,
        currentStreak: 0,
        hasActiveSession: false,
        activeSessionPaused: false,
        now: now,
      ),
      quoteOffset: 0,
      themeMode: themeMode,
      updatedAtEpochMs: now.millisecondsSinceEpoch,
    );
  }

  /// Normalized goal completion percentage in `[0, 100]`.
  int get goalPercent {
    final safeGoal = max(1, dailyGoalMinutes);
    return ((todayMinutes / safeGoal) * 100).round().clamp(0, 100);
  }

  /// True when today's focused minutes meet or exceed [dailyGoalMinutes].
  bool get isGoalReached => todayMinutes >= max(1, dailyGoalMinutes);

  /// Serializes all fields into platform-safe primitives for `HomeWidget.saveWidgetData`.
  Map<String, Object> toStorageMap() => <String, Object>{
    HomeWidgetKeys.isSignedIn: isSignedIn,
    HomeWidgetKeys.dateKey: dateKey,
    HomeWidgetKeys.todayMinutes: todayMinutes,
    HomeWidgetKeys.dailyGoalMinutes: dailyGoalMinutes,
    HomeWidgetKeys.todaySessions: todaySessions,
    HomeWidgetKeys.currentStreak: currentStreak,
    HomeWidgetKeys.longestStreak: longestStreak,
    HomeWidgetKeys.level: level,
    HomeWidgetKeys.rankTitle: rankTitle,
    HomeWidgetKeys.totalPoints: totalPoints,
    HomeWidgetKeys.weeklyPoints: weeklyPoints,
    HomeWidgetKeys.nextQuestTitle: nextQuestTitle,
    HomeWidgetKeys.nextQuestProgress: nextQuestProgress,
    HomeWidgetKeys.completedQuests: completedQuestsCount,
    HomeWidgetKeys.totalQuests: totalQuestsCount,
    HomeWidgetKeys.hasActiveSession: hasActiveSession,
    HomeWidgetKeys.activePaused: activeSessionPaused,
    HomeWidgetKeys.activeTargetEndMs: activeTargetEndEpochMs.toString(),
    HomeWidgetKeys.activeRemainingLabel: activeRemainingLabel,
    HomeWidgetKeys.quoteText: quoteText,
    HomeWidgetKeys.quoteAuthor: quoteAuthor,
    HomeWidgetKeys.nudgeText: nudgeText,
    HomeWidgetKeys.quoteOffset: quoteOffset,
    HomeWidgetKeys.themeMode: themeMode,
    HomeWidgetKeys.updatedAtMs: updatedAtEpochMs.toString(),
  };

  /// Comparison props excluding [updatedAtEpochMs] so identical syncs are skipped.
  List<Object?> get contentSignatureProps => [
    isSignedIn,
    dateKey,
    todayMinutes,
    dailyGoalMinutes,
    todaySessions,
    currentStreak,
    longestStreak,
    level,
    rankTitle,
    totalPoints,
    weeklyPoints,
    nextQuestTitle,
    nextQuestProgress,
    completedQuestsCount,
    totalQuestsCount,
    hasActiveSession,
    activeSessionPaused,
    activeTargetEndEpochMs,
    activeRemainingLabel,
    quoteText,
    quoteAuthor,
    nudgeText,
    quoteOffset,
    themeMode,
  ];

  @override
  List<Object?> get props => [...contentSignatureProps, updatedAtEpochMs];
}

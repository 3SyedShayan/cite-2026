import 'package:equatable/equatable.dart';

/// Concise motivational quote displayed on Detox home screen widgets.
class MotivationQuote extends Equatable {
  final String text;
  final String author;

  const MotivationQuote({
    required this.text,
    required this.author,
  });

  @override
  List<Object?> get props => [text, author];
}

/// Offline catalog of deep-work & anti-distraction quotes plus dynamic nudges.
abstract class MotivationQuotes {
  static const List<MotivationQuote> catalog = [
    MotivationQuote(
      text: 'Guard your attention; what you focus on becomes your day.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Starve your distractions and feed your focus.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Small uninterrupted blocks compound into mastery.',
      author: 'Cal Newport',
    ),
    MotivationQuote(
      text: 'You do not rise to your goals; you fall to your habits.',
      author: 'James Clear',
    ),
    MotivationQuote(
      text: 'One 25-minute session beats an hour of half-focused scrolling.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Discipline is choosing what you want most over what you want now.',
      author: 'Abraham Lincoln',
    ),
    MotivationQuote(
      text: 'Protect the first hour of study before checking the feed.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Depth is a superpower in an age of constant notifications.',
      author: 'Cal Newport',
    ),
    MotivationQuote(
      text: 'Focus is saying no to a hundred good distractions.',
      author: 'Steve Jobs',
    ),
    MotivationQuote(
      text: 'Show up today, even if it is just one quiet focus block.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Your future self is built in the quiet minutes nobody sees.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Do not break the chain—keep your daily streak alive.',
      author: 'Jerry Seinfeld',
    ),
    MotivationQuote(
      text: 'Put the phone face down; your goals deserve your full mind.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Clarity comes from engagement, not endless scrolling.',
      author: 'Marie Forleo',
    ),
    MotivationQuote(
      text: 'Action cures anxiety. Start the timer and begin.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Concentration is the secret of strength in study.',
      author: 'Ralph Waldo Emerson',
    ),
    MotivationQuote(
      text: 'Twenty-five focused minutes can turn an entire afternoon around.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Where attention goes, energy and grades flow.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Master your mornings and your evenings become yours.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Consistency beats intensity when exams are weeks away.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Trade five minutes of scrolling for five pages of progress.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Silence the noise outside so your best thinking can speak.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Every completed session is a vote for the student you want to be.',
      author: 'James Clear',
    ),
    MotivationQuote(
      text: 'Finish one deep block before opening another tab.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Real rest feels better after real focus.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'The secret to getting ahead is getting started right now.',
      author: 'Mark Twain',
    ),
    MotivationQuote(
      text: 'Be stubborn about your study goals and flexible about the pace.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Hold your streak gently—one honest session keeps it burning.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Great work happens when notifications stay silent.',
      author: 'Detox',
    ),
    MotivationQuote(
      text: 'Lock in for one session; momentum will carry the next.',
      author: 'Detox',
    ),
  ];

  static final DateTime _epochDate = DateTime(2026, 1, 1);

  /// Returns a deterministic daily quote for [now] shifted by [offset].
  static MotivationQuote quoteFor({
    required DateTime now,
    int offset = 0,
  }) {
    final local = now.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final dayIndex = day.difference(_epochDate).inDays;
    final len = catalog.length;
    final idx = ((dayIndex + offset) % len + len) % len;
    return catalog[idx];
  }

  /// Computes a context-aware motivational nudge for the widget card.
  static String buildNudge({
    required bool isSignedIn,
    required int todayMinutes,
    required int dailyGoalMinutes,
    required int currentStreak,
    required bool hasActiveSession,
    required bool activeSessionPaused,
    required DateTime now,
  }) {
    if (!isSignedIn) {
      return 'Sign in to track streaks & daily focus';
    }
    if (hasActiveSession) {
      return activeSessionPaused
          ? 'Focus timer paused — jump back in'
          : 'Stay locked in — focus session active';
    }

    final safeGoal = dailyGoalMinutes <= 0 ? 60 : dailyGoalMinutes;
    if (todayMinutes >= safeGoal) {
      return 'Daily goal crushed! Keep the momentum';
    }

    final localHour = now.toLocal().hour;
    if (localHour >= 19 && todayMinutes == 0 && currentStreak > 0) {
      return 'Protect your ${currentStreak}d streak tonight';
    }

    if (todayMinutes == 0) {
      return 'Start a 25m block before scrolling';
    }

    final remaining = safeGoal - todayMinutes;
    if (remaining <= 15) {
      return 'Only ${remaining}m left to hit today\'s goal';
    }

    return '${remaining}m to go — one session closer';
  }
}

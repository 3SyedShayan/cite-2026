/// Static daily quest definitions and rotating 3rd quest selection.
class QuestTemplate {
  final String id;
  final String title;
  final String subtitle;
  final int bonusXp;
  final int targetValue;

  const QuestTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.bonusXp,
    required this.targetValue,
  });
}

abstract class QuestCatalog {
  static const QuestTemplate doubleFocus = QuestTemplate(
    id: 'double_focus',
    title: 'Double Focus',
    subtitle: 'Complete 2 focus sessions today',
    bonusXp: 30,
    targetValue: 2,
  );

  static const QuestTemplate goalGetter = QuestTemplate(
    id: 'goal_getter',
    title: 'Goal Getter',
    subtitle: 'Reach 100% of your daily study goal',
    bonusXp: 40,
    targetValue: 100,
  );

  static const QuestTemplate deepSession = QuestTemplate(
    id: 'deep_session',
    title: 'Deep Session',
    subtitle: 'Complete a 45+ minute focus session',
    bonusXp: 35,
    targetValue: 45,
  );

  static const QuestTemplate keepFlame = QuestTemplate(
    id: 'keep_flame',
    title: 'Keep the Flame',
    subtitle: 'Log at least 1 valid focus session today',
    bonusXp: 25,
    targetValue: 1,
  );

  /// Returns the 3 active daily quests for local calendar date [date].
  static List<QuestTemplate> forDate(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    final dayOfYear = local.difference(DateTime(local.year, 1, 1)).inDays;
    final rotating = dayOfYear.isEven ? deepSession : keepFlame;
    return [doubleFocus, goalGetter, rotating];
  }
}

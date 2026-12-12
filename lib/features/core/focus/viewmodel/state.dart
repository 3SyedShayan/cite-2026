part of 'cubit.dart';

class FocusState extends Equatable {
  final ActiveFocusSession? activeSession;
  final DateTime? tickNow;
  final int selectedMinutes;
  final bool isDebugDurationSelected;
  final List<FocusSessionRecord> sessions;
  final BlocState<List<FocusSessionRecord>> fetch;
  final BlocState<FocusSessionRecord> complete;

  const FocusState({
    this.activeSession,
    this.tickNow,
    this.selectedMinutes = 25,
    this.isDebugDurationSelected = false,
    this.sessions = const [],
    required this.fetch,
    required this.complete,
  });

  FocusState.def()
      : activeSession = null,
        tickNow = null,
        selectedMinutes = 25,
        isDebugDurationSelected = false,
        sessions = const [],
        fetch = BlocState<List<FocusSessionRecord>>(),
        complete = BlocState<FocusSessionRecord>();

  bool get hasActiveSession => activeSession != null;

  DateTime get effectiveNow => tickNow ?? DateTime.now();

  String get todayDateKey => StreakCalculator.formatDateKey(effectiveNow);

  List<FocusSessionRecord> get todaySessions {
    final key = todayDateKey;
    return sessions.where((s) => s.dateKey == key).toList();
  }

  int get todayMinutes =>
      todaySessions.fold<int>(0, (sum, s) => sum + s.completedMinutes);

  int get todayCompletedCount => todaySessions.length;

  StreakStats streakStats([DateTime? asOf]) =>
      StreakCalculator.fromSessions(sessions, asOf: asOf ?? effectiveNow);

  Map<String, int> get dailyMinutesMap {
    final map = <String, int>{};
    for (final s in sessions) {
      map[s.dateKey] = (map[s.dateKey] ?? 0) + s.completedMinutes;
    }
    return map;
  }

  FocusState copyWith({
    ActiveFocusSession? activeSession,
    bool clearActiveSession = false,
    DateTime? tickNow,
    bool clearTickNow = false,
    int? selectedMinutes,
    bool? isDebugDurationSelected,
    List<FocusSessionRecord>? sessions,
    BlocState<List<FocusSessionRecord>>? fetch,
    BlocState<FocusSessionRecord>? complete,
  }) {
    return FocusState(
      activeSession:
          clearActiveSession ? null : (activeSession ?? this.activeSession),
      tickNow: clearTickNow ? null : (tickNow ?? this.tickNow),
      selectedMinutes: selectedMinutes ?? this.selectedMinutes,
      isDebugDurationSelected:
          isDebugDurationSelected ?? this.isDebugDurationSelected,
      sessions: sessions ?? this.sessions,
      fetch: fetch ?? this.fetch,
      complete: complete ?? this.complete,
    );
  }

  @override
  List<Object?> get props => [
    activeSession,
    tickNow,
    selectedMinutes,
    isDebugDurationSelected,
    sessions,
    fetch,
    complete,
  ];
}

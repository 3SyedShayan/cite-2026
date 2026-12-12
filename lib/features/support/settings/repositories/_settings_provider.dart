part of 'settings_repo.dart';

class _SettingsProvider {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection(Collections.users).doc(uid);

  Stream<Map<String, dynamic>?> observeSettings(String uid) {
    return _userDoc(uid).snapshots().map((snapshot) {
      SyncStatusTracker.ins.reportSnapshot(
        isFromCache: snapshot.metadata.isFromCache,
        hasPendingWrites: snapshot.metadata.hasPendingWrites,
      );
      if (!snapshot.exists || snapshot.data() == null) return null;
      return _cleanDoc(snapshot.data()!);
    });
  }

  Future<void> updateSettings(String uid, Map<String, dynamic> raw) async {
    try {
      const allowedKeys = {
        'dailyGoalMinutes',
        'weekStartMonday',
        'updatedAt',
      };

      final payload = <String, dynamic>{};
      for (final entry in raw.entries) {
        if (allowedKeys.contains(entry.key)) {
          payload[entry.key] = entry.value;
        }
      }
      payload['updatedAt'] = FieldValue.serverTimestamp();

      await runOptimisticWrite(
        () => _userDoc(uid).set(payload, SetOptions(merge: true)),
        tag: 'SETTINGS',
      );
    } catch (e, s) {
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<void> updateLocalPreferences(Map<String, dynamic> prefs) async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (prefs.containsKey('themeMode')) {
        await sp.setString('themeMode', prefs['themeMode'] as String);
      }
      if (prefs.containsKey('dailyGoalMinutes')) {
        await sp.setInt(
          'dailyGoalMinutes',
          prefs['dailyGoalMinutes'] as int,
        );
      }
      if (prefs.containsKey('focusAlertsEnabled')) {
        await sp.setBool(
          'focusAlertsEnabled',
          prefs['focusAlertsEnabled'] as bool,
        );
      }
      if (prefs.containsKey('dailyGoalReminderEnabled')) {
        await sp.setBool(
          'dailyGoalReminderEnabled',
          prefs['dailyGoalReminderEnabled'] as bool,
        );
      }
      if (prefs.containsKey('dailyGoalReminderHour')) {
        await sp.setInt(
          'dailyGoalReminderHour',
          prefs['dailyGoalReminderHour'] as int,
        );
      }
      if (prefs.containsKey('dailyGoalReminderMinute')) {
        await sp.setInt(
          'dailyGoalReminderMinute',
          prefs['dailyGoalReminderMinute'] as int,
        );
      }
      if (prefs.containsKey('weekStartMonday')) {
        await sp.setBool(
          'weekStartMonday',
          prefs['weekStartMonday'] as bool,
        );
      }
      if (prefs.containsKey('progressRange')) {
        await sp.setString('progressRange', prefs['progressRange'] as String);
      }
    } catch (e, s) {
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<Map<String, dynamic>> loadLocalPreferences() async {
    try {
      final sp = await SharedPreferences.getInstance();
      return {
        'themeMode': sp.getString('themeMode') ?? 'system',
        'dailyGoalMinutes': sp.getInt('dailyGoalMinutes') ?? 60,
        'focusAlertsEnabled': sp.getBool('focusAlertsEnabled') ?? true,
        'dailyGoalReminderEnabled':
            sp.getBool('dailyGoalReminderEnabled') ?? false,
        'dailyGoalReminderHour': sp.getInt('dailyGoalReminderHour') ?? 9,
        'dailyGoalReminderMinute': sp.getInt('dailyGoalReminderMinute') ?? 0,
        'weekStartMonday': sp.getBool('weekStartMonday') ?? false,
        'progressRange': sp.getString('progressRange') ?? '1m',
      };
    } catch (e, s) {
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<void> clearLocalPreferences() async {
    try {
      final sp = await SharedPreferences.getInstance();
      // Preserve themeMode so the user's chosen Light/Dark mode persists
      // across sign-out and on the Login screen.
      const userScopedKeys = [
        'dailyGoalMinutes',
        'focusAlertsEnabled',
        'dailyGoalReminderEnabled',
        'dailyGoalReminderHour',
        'dailyGoalReminderMinute',
        'weekStartMonday',
        'progressRange',
      ];
      for (final key in userScopedKeys) {
        await sp.remove(key);
      }
    } catch (e, s) {
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Map<String, dynamic> _cleanDoc(Map<String, dynamic> data) {
    final copy = Map<String, dynamic>.from(data);
    copy.forEach((key, value) {
      if (value is Timestamp) {
        copy[key] = value.toDate().toIso8601String();
      }
    });
    return copy;
  }
}

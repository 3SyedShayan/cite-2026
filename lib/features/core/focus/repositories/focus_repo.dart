import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:detox/services/fault/faults.dart';
import 'package:detox/services/firebase/collections.dart';
import 'package:detox/services/firebase/firestore_write_helper.dart';
import 'package:detox/services/firebase/sync_status_tracker.dart';
import 'package:detox/services/logging/app_log.dart';

/// Tier B compact repository for active focus session persistence and
/// completed session logging under `users/{uid}/sessions/{sessionId}`.
class FocusRepo {
  static FocusRepo _instance = FocusRepo._();
  final bool _isTest;

  FocusRepo._() : _isTest = false;
  factory FocusRepo() => _instance;

  @visibleForTesting
  FocusRepo.test() : _isTest = true;

  static FocusRepo get ins => _instance;

  @visibleForTesting
  static set ins(FocusRepo repo) => _instance = repo;

  static const String _sessionKey = 'detox_active_focus_session_v1';
  static const List<String> _timestampFields = ['startedAt', 'completedAt'];

  CollectionReference<Map<String, dynamic>> _sessionsCollection(String uid) =>
      FirebaseFirestore.instance
          .collection(Collections.users)
          .doc(uid)
          .collection(Collections.sessions);

  /// Streams completed focus sessions for [uid], newest first.
  Stream<List<Map<String, dynamic>>> observeSessions(String uid) {
    if (_isTest) return const Stream.empty();
    return _sessionsCollection(uid)
        .orderBy('completedAt', descending: true)
        .snapshots()
        .map((snap) {
          SyncStatusTracker.ins.reportSnapshot(
            isFromCache: snap.metadata.isFromCache,
            hasPendingWrites: snap.metadata.hasPendingWrites,
          );
          return snap.docs.map((doc) {
            final out = Map<String, dynamic>.from(doc.data());
            out['id'] ??= doc.id;
            for (final key in _timestampFields) {
              final v = out[key];
              if (v is Timestamp) {
                out[key] = v.toDate().toIso8601String();
              }
            }
            return out;
          }).toList();
        });
  }

  /// Logs a completed focus session document to `users/{uid}/sessions/{id}`.
  Future<void> logCompletedSession(
    String uid,
    Map<String, dynamic> data,
  ) async {
    if (_isTest) return;
    try {
      final payload = Map<String, dynamic>.from(data);
      final sessionId = payload['id'] as String?;
      if (sessionId == null || sessionId.isEmpty) {
        throw UnknownFault('Missing session ID for completed session', StackTrace.current);
      }

      for (final key in _timestampFields) {
        final v = payload[key];
        if (v is String) {
          payload[key] = Timestamp.fromDate(DateTime.parse(v));
        }
      }
      payload['createdAt'] = FieldValue.serverTimestamp();

      await runOptimisticWrite(
        () => _sessionsCollection(uid).doc(sessionId).set(payload),
        tag: 'FOCUS_SESSION',
      );
    } catch (e, s) {
      if (e is Fault) rethrow;
      throw Fault.fromObjectAndStackTrace(e, s);
    }
  }

  Future<Map<String, dynamic>?> loadActiveSession() async {
    if (_isTest) return null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (e, s) {
      'Failed to load active focus session: $e\n$s'.appLog(
        tag: 'FOCUS',
        level: AppLogLevel.error,
      );
      return null;
    }
  }

  Future<void> saveActiveSession(Map<String, dynamic> data) async {
    if (_isTest) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionKey, jsonEncode(data));
    } catch (e, s) {
      'Failed to save active focus session: $e\n$s'.appLog(
        tag: 'FOCUS',
        level: AppLogLevel.error,
      );
    }
  }

  Future<void> clearActiveSession() async {
    if (_isTest) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (e, s) {
      'Failed to clear active focus session: $e\n$s'.appLog(
        tag: 'FOCUS',
        level: AppLogLevel.error,
      );
    }
  }
}

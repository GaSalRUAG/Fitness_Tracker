import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_session_log.dart';

class WorkoutSessionStorage {
  static const String _sessionsKey = 'workout_session_logs';

  Future<List<WorkoutSessionLog>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_sessionsKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = json.decode(jsonString) as List<dynamic>;
      return decoded
          .map((e) => WorkoutSessionLog.fromMap(
          Map<String, dynamic>.from(e as Map<dynamic, dynamic>)))
          .toList();
    } catch (_) {
      await prefs.remove(_sessionsKey);
      return [];
    }
  }

  Future<void> saveSession(WorkoutSessionLog log) async {
    final sessions = await loadSessions();
    final updated = [...sessions, log];
    final prefs = await SharedPreferences.getInstance();
    final jsonString =
    json.encode(updated.map((session) => session.toMap()).toList());
    await prefs.setString(_sessionsKey, jsonString);
  }
}
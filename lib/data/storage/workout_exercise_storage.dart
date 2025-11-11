import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/exercise_set.dart';
import '../models/workout_exercise.dart';

class WorkoutExerciseStorage extends ChangeNotifier {
  WorkoutExerciseStorage._internal();

  static final WorkoutExerciseStorage _instance =
      WorkoutExerciseStorage._internal();

  factory WorkoutExerciseStorage() => _instance;

  String _keyForPlan(int planId) => 'workout_exercises_$planId';

  Future<List<WorkoutExercise>> loadExercises(int planId) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyForPlan(planId));
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = json.decode(jsonString) as List<dynamic>;
      return decoded
          .map((e) => WorkoutExercise.fromMap(
          Map<String, dynamic>.from(e as Map<dynamic, dynamic>)))
          .toList();
    } catch (_) {
      await prefs.remove(_keyForPlan(planId));
      return [];
    }
  }

  Future<void> saveExercises(
      int planId, List<WorkoutExercise> exercises) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString =
    json.encode(exercises.map((exercise) => exercise.toMap()).toList());
    await prefs.setString(_keyForPlan(planId), jsonString);
    notifyListeners();
  }

  Future<void> deleteExercises(int planId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyForPlan(planId));
    notifyListeners();
  }

  Future<WorkoutExerciseSummary> loadSummary(int planId) async {
    final exercises = await loadExercises(planId);
    if (exercises.isEmpty) {
      return const WorkoutExerciseSummary(
        exerciseCount: 0,
        totalSets: 0,
        totalRestSeconds: 0,
      );
    }

    int totalSets = 0;
    int totalRestSeconds = 0;
    for (final exercise in exercises) {
      totalSets += exercise.sets.length;
      totalRestSeconds += exercise.sets.fold<int>(
          0, (sum, set) => sum + set.restSeconds);
    }

    return WorkoutExerciseSummary(
      exerciseCount: exercises.length,
      totalSets: totalSets,
      totalRestSeconds: totalRestSeconds,
    );
  }
}

class WorkoutExerciseSummary {
  const WorkoutExerciseSummary({
    required this.exerciseCount,
    required this.totalSets,
    required this.totalRestSeconds,
  });

  final int exerciseCount;
  final int totalSets;
  final int totalRestSeconds;

  double get totalRestMinutes => totalRestSeconds / 60.0;
}
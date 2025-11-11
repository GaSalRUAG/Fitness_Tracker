import 'package:flutter/material.dart';

import '../data/models/exercise_set.dart';
import '../data/models/workout_exercise.dart';
import '../data/storage/workout_exercise_storage.dart';

class WorkoutExerciseController extends ChangeNotifier {
  WorkoutExerciseController({required this.planId});

  final int planId;
  final WorkoutExerciseStorage _storage = WorkoutExerciseStorage();

  List<WorkoutExercise> _exercises = [];

  List<WorkoutExercise> get exercises => List.unmodifiable(_exercises);

  Future<void> loadExercises() async {
    _exercises = await _storage.loadExercises(planId);
    notifyListeners();
  }

  Future<void> addExercise({
    required String name,
    required List<ExerciseSet> setDetails,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty || setDetails.isEmpty) {
      return;
    }

    final exercise = WorkoutExercise(
      id: DateTime.now().millisecondsSinceEpoch,
      name: trimmed,
      sets: setDetails,
    );

    _exercises = [..._exercises, exercise];
    await _storage.saveExercises(planId, _exercises);
    notifyListeners();
  }

  Future<void> updateExercise(WorkoutExercise exercise) async {
    final index = _exercises.indexWhere((e) => e.id == exercise.id);
    if (index == -1) return;

    _exercises = [..._exercises]..[index] = exercise;
    await _storage.saveExercises(planId, _exercises);
    notifyListeners();
  }

  Future<void> deleteExercise(int id) async {
    _exercises = _exercises.where((e) => e.id != id).toList();
    await _storage.saveExercises(planId, _exercises);
    notifyListeners();
  }

  Future<void> reorderExercises(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) newIndex -= 1;
    final updated = [..._exercises];
    final item = updated.removeAt(oldIndex);
    updated.insert(newIndex, item);
    _exercises = updated;
    await _storage.saveExercises(planId, _exercises);
    notifyListeners();
  }
}
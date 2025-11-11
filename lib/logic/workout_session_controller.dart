import 'package:flutter/material.dart';

import '../data/models/exercise_set.dart';
import '../data/models/workout_exercise.dart';
import '../data/models/workout_plan.dart';
import '../data/models/workout_session_log.dart';
import '../data/storage/workout_exercise_storage.dart';
import '../data/storage/workout_session_storage.dart';

class WorkoutSessionController extends ChangeNotifier {
  WorkoutSessionController({
    WorkoutExerciseStorage? exerciseStorage,
    WorkoutSessionStorage? sessionStorage,
  })  : _exerciseStorage = exerciseStorage ?? WorkoutExerciseStorage(),
        _sessionStorage = sessionStorage ?? WorkoutSessionStorage();

  final WorkoutExerciseStorage _exerciseStorage;
  final WorkoutSessionStorage _sessionStorage;

  WorkoutPlan? _plan;
  List<WorkoutExercise> _exercises = [];
  int _currentExerciseIndex = 0;
  int _currentSetIndex = 0;
  List<CompletedSetEntry> _completed = [];
  DateTime? _startedAt;
  bool _isSaving = false;

  WorkoutPlan? get plan => _plan;
  List<WorkoutExercise> get exercises => List.unmodifiable(_exercises);
  int get currentExerciseIndex => _currentExerciseIndex;
  int get currentSetIndex => _currentSetIndex;
  List<CompletedSetEntry> get completedSets => List.unmodifiable(_completed);
  bool get isSaving => _isSaving;

  WorkoutExercise? get currentExercise =>
      _currentExerciseIndex < _exercises.length
          ? _exercises[_currentExerciseIndex]
          : null;

  ExerciseSet? get currentSet {
    final exercise = currentExercise;
    if (exercise == null) return null;
    return _currentSetIndex < exercise.sets.length
        ? exercise.sets[_currentSetIndex]
        : null;
  }

  bool get isFinished => _currentExerciseIndex >= _exercises.length;

  Future<void> startForPlan(WorkoutPlan plan) async {
    _plan = plan;
    _startedAt = DateTime.now();
    _currentExerciseIndex = 0;
    _currentSetIndex = 0;
    _completed = [];
    _exercises = await _exerciseStorage
        .loadExercises(plan.id ?? plan.title.hashCode);
    notifyListeners();
  }

  void recordSet({required int actualReps, double? actualWeight}) {
    final exercise = currentExercise;
    final plannedSet = currentSet;
    if (exercise == null || plannedSet == null) return;

    _completed.add(
      CompletedSetEntry(
        plannedExerciseId: exercise.id,
        plannedSetId: plannedSet.id,
        exerciseName: exercise.name,
        plannedReps: plannedSet.reps,
        actualReps: actualReps,
        actualWeight: actualWeight,
        restSeconds: plannedSet.restSeconds,
        timestamp: DateTime.now(),
      ),
    );

    _advance();
    notifyListeners();
  }

  void skipSet() {
    _advance();
    notifyListeners();
  }

  void _advance() {
    final exercise = currentExercise;
    if (exercise == null) {
      _currentExerciseIndex = _exercises.length;
      return;
    }

    if (_currentSetIndex + 1 < exercise.sets.length) {
      _currentSetIndex += 1;
    } else {
      _currentExerciseIndex += 1;
      _currentSetIndex = 0;
    }
  }

  Future<void> saveSession() async {
    final plan = _plan;
    if (plan == null || _completed.isEmpty) return;

    _isSaving = true;
    notifyListeners();

    final log = WorkoutSessionLog(
      planKey: plan.id ?? plan.title.hashCode,
      planTitle: plan.title,
      dayOfWeek: plan.dayOfWeek,
      startedAt: _startedAt ?? DateTime.now(),
      finishedAt: DateTime.now(),
      completedSets: _completed,
    );

    await _sessionStorage.saveSession(log);
    _isSaving = false;
    notifyListeners();
  }

  void reset() {
    _plan = null;
    _exercises = [];
    _completed = [];
    _currentExerciseIndex = 0;
    _currentSetIndex = 0;
    _startedAt = null;
    _isSaving = false;
    notifyListeners();
  }
}
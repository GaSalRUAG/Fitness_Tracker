import 'package:flutter/material.dart';

import '../data/models/workout_plan.dart';
import '../data/storage/workout_plan_storage.dart';

class WorkoutPlanController extends ChangeNotifier {
  final WorkoutPlanStorage _storage = WorkoutPlanStorage();
  List<WorkoutPlan> _plans = [];

  List<WorkoutPlan> get plans => List.unmodifiable(_plans);

  Future<void> loadPlans() async {
    _plans = await _storage.loadPlans();
    notifyListeners();
  }

  Future<bool> addWorkoutPlan(String title, String dayOfWeek) async {
    final sanitizedTitle = title.trim();
    if (sanitizedTitle.isEmpty) {
      return false;
    }

    final normalized = sanitizedTitle.toLowerCase();
    if (_plans.any((plan) => plan.title.toLowerCase() == normalized)) {
      return false;
    }

    final newPlan = WorkoutPlan(
      id: DateTime.now().millisecondsSinceEpoch,
      title: sanitizedTitle,
      dayOfWeek: dayOfWeek,
    );

    _plans = [..._plans, newPlan];
    await _storage.savePlans(_plans);
    notifyListeners();
    return true;
  }

  Future<void> deleteWorkoutPlan(int? id) async {
    if (id == null) return;
    _plans = _plans.where((plan) => plan.id != id).toList();
    await _storage.savePlans(_plans);
    notifyListeners();
  }
}
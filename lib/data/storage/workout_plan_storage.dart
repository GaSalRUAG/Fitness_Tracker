import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout_plan.dart';

class WorkoutPlanStorage {
  static const String _plansKey = 'workout_plans';

  Future<List<WorkoutPlan>> loadPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_plansKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = json.decode(jsonString) as List<dynamic>;
      return decoded
          .map((e) => WorkoutPlan.fromMap(
          Map<String, dynamic>.from(e as Map<dynamic, dynamic>)))
          .toList();
    } catch (_) {
      await prefs.remove(_plansKey);
      return [];
    }
  }

  Future<void> savePlans(List<WorkoutPlan> plans) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString =
    json.encode(plans.map((plan) => plan.toMap()).toList());
    await prefs.setString(_plansKey, jsonString);
  }
}
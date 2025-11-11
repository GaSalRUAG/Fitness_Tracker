import 'exercise_set.dart';

class WorkoutExercise {
  final int id;
  final String name;
  final List<ExerciseSet> sets;

  WorkoutExercise({
    required this.id,
    required this.name,
    required List<ExerciseSet> sets,
  }) : sets = List.unmodifiable(sets);

  WorkoutExercise copyWith({
    int? id,
    String? name,
    List<ExerciseSet>? sets,
  }) {
    return WorkoutExercise(
      id: id ?? this.id,
      name: name ?? this.name,
      sets: sets ?? this.sets,
    );
  }

  int get totalSets => sets.length;

  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'setDetails': sets.map((set) => set.toMap()).toList(),
  };

  factory WorkoutExercise.fromMap(Map<String, dynamic> map) {
    final id = map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}') ?? 0;
    final name = map['name'] as String? ?? '';

    List<ExerciseSet> parseSets() {
      final raw = map['setDetails'];
      if (raw is List) {
        return raw
            .map((e) => ExerciseSet.fromMap(
            Map<String, dynamic>.from(e as Map<dynamic, dynamic>)))
            .toList();
      }

      final legacySets = map['sets'];
      final legacyReps = map['reps'];
      final legacyRest = map['restSeconds'];
      if (legacySets is int && legacyReps is int && legacyRest is int) {
        return List.generate(
          legacySets,
              (index) => ExerciseSet(
            id: id * 100 + index,
            reps: legacyReps,
            restSeconds: legacyRest,
          ),
        );
      }

      return [];
    }

    return WorkoutExercise(
      id: id,
      name: name,
      sets: parseSets(),
    );
  }
}
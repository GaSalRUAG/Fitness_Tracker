class ExerciseSet {
  final int id;
  final int reps;
  final int restSeconds;
  final double? weightKg;

  ExerciseSet({
    required this.id,
    required this.reps,
    required this.restSeconds,
    this.weightKg,
  });

  ExerciseSet copyWith({
    int? id,
    int? reps,
    int? restSeconds,
    double? weightKg,
  }) {
    return ExerciseSet(
      id: id ?? this.id,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      weightKg: weightKg ?? this.weightKg,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'reps': reps,
    'restSeconds': restSeconds,
    'weightKg': weightKg,
  };

  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}') ?? 0,
      reps: map['reps'] is int
          ? map['reps'] as int
          : int.tryParse('${map['reps']}') ?? 0,
      restSeconds: map['restSeconds'] is int
          ? map['restSeconds'] as int
          : int.tryParse('${map['restSeconds']}') ?? 0,
      weightKg: map['weightKg'] == null
          ? null
          : (map['weightKg'] is num
          ? (map['weightKg'] as num).toDouble()
          : double.tryParse('${map['weightKg']}')),
    );
  }
}
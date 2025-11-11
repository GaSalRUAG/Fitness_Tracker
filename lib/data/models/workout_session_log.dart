class CompletedSetEntry {
  final int plannedExerciseId;
  final int plannedSetId;
  final String exerciseName;
  final int plannedReps;
  final int actualReps;
  final double? actualWeight;
  final int restSeconds;
  final DateTime timestamp;

  CompletedSetEntry({
    required this.plannedExerciseId,
    required this.plannedSetId,
    required this.exerciseName,
    required this.plannedReps,
    required this.actualReps,
    required this.restSeconds,
    required this.timestamp,
    this.actualWeight,
  });

  Map<String, dynamic> toMap() => {
    'plannedExerciseId': plannedExerciseId,
    'plannedSetId': plannedSetId,
    'exerciseName': exerciseName,
    'plannedReps': plannedReps,
    'actualReps': actualReps,
    'actualWeight': actualWeight,
    'restSeconds': restSeconds,
    'timestamp': timestamp.toIso8601String(),
  };

  factory CompletedSetEntry.fromMap(Map<String, dynamic> map) {
    return CompletedSetEntry(
      plannedExerciseId: map['plannedExerciseId'] as int,
      plannedSetId: map['plannedSetId'] as int,
      exerciseName: map['exerciseName'] as String? ?? '',
      plannedReps: map['plannedReps'] as int? ?? 0,
      actualReps: map['actualReps'] as int? ?? 0,
      actualWeight: map['actualWeight'] == null
          ? null
          : (map['actualWeight'] as num).toDouble(),
      restSeconds: map['restSeconds'] as int? ?? 0,
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class WorkoutSessionLog {
  final int planKey;
  final String planTitle;
  final String dayOfWeek;
  final DateTime startedAt;
  final DateTime finishedAt;
  final List<CompletedSetEntry> completedSets;

  WorkoutSessionLog({
    required this.planKey,
    required this.planTitle,
    required this.dayOfWeek,
    required this.startedAt,
    required this.finishedAt,
    required List<CompletedSetEntry> completedSets,
  }) : completedSets = List.unmodifiable(completedSets);

  Map<String, dynamic> toMap() => {
    'planKey': planKey,
    'planTitle': planTitle,
    'dayOfWeek': dayOfWeek,
    'startedAt': startedAt.toIso8601String(),
    'finishedAt': finishedAt.toIso8601String(),
    'completedSets': completedSets.map((set) => set.toMap()).toList(),
  };

  factory WorkoutSessionLog.fromMap(Map<String, dynamic> map) {
    final raw = map['completedSets'];
    final sets = raw is List
        ? raw
        .whereType<Map>()
        .map((e) => CompletedSetEntry.fromMap(
        Map<String, dynamic>.from(e as Map<dynamic, dynamic>)))
        .toList()
        : <CompletedSetEntry>[];

    return WorkoutSessionLog(
      planKey: map['planKey'] as int,
      planTitle: map['planTitle'] as String? ?? '',
      dayOfWeek: map['dayOfWeek'] as String? ?? '',
      startedAt: DateTime.tryParse(map['startedAt'] as String? ?? '') ??
          DateTime.now(),
      finishedAt: DateTime.tryParse(map['finishedAt'] as String? ?? '') ??
          DateTime.now(),
      completedSets: sets,
    );
  }
}
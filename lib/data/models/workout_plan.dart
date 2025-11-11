class WorkoutPlan {
  final int? id;
  final String title;
  final String dayOfWeek;

  WorkoutPlan({this.id, required this.title, required this.dayOfWeek});

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'dayOfWeek': dayOfWeek,
  };

  factory WorkoutPlan.fromMap(Map<String, dynamic> map) {
    return WorkoutPlan(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}'),
      title: map['title'] as String? ?? '',
      dayOfWeek: map['dayOfWeek'] as String? ?? 'Monday',
    );
  }

  WorkoutPlan copyWith({int? id, String? title, String? dayOfWeek}) {
    return WorkoutPlan(
      id: id ?? this.id,
      title: title ?? this.title,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
    );
  }
}
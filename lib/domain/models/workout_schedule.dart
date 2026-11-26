enum WorkoutCategory {
  strength('Strength'),
  cardio('Cardio'),
  mobility('Mobility');

  const WorkoutCategory(this.label);
  final String label;
}

/// Main data: a planned workout on a given day.
class WorkoutSchedule {
  final String id;
  final String title;
  final WorkoutCategory category;
  final String dayLabel;
  final String timeLabel;
  final int durationMinutes;
  final int kcal;
  final int exerciseCount;
  final String level;
  final bool isToday;
  final bool isCompleted;

  const WorkoutSchedule({
    required this.id,
    required this.title,
    required this.category,
    required this.dayLabel,
    required this.timeLabel,
    required this.durationMinutes,
    required this.kcal,
    required this.exerciseCount,
    required this.level,
    this.isToday = false,
    this.isCompleted = false,
  });

  factory WorkoutSchedule.fromJson(Map<String, dynamic> json) {
    return WorkoutSchedule(
      id: json['id'] as String,
      title: json['title'] as String,
      category: WorkoutCategory.values.byName(json['category'] as String),
      dayLabel: json['day_label'] as String,
      timeLabel: json['time_label'] as String,
      durationMinutes: json['duration_minutes'] as int,
      kcal: json['kcal'] as int,
      exerciseCount: json['exercise_count'] as int,
      level: json['level'] as String,
      isToday: json['is_today'] as bool? ?? false,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }

  WorkoutSchedule copyWith({bool? isCompleted}) {
    return WorkoutSchedule(
      id: id,
      title: title,
      category: category,
      dayLabel: dayLabel,
      timeLabel: timeLabel,
      durationMinutes: durationMinutes,
      kcal: kcal,
      exerciseCount: exerciseCount,
      level: level,
      isToday: isToday,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

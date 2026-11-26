enum TaskType { workout, hydration, nutrition, recovery }

/// Action data: something the user ticks off.
class WorkoutTask {
  final String id;
  final String title;
  final String subtitle;
  final TaskType type;
  final bool isDone;
  final String? completedAtLabel;

  /// Schedule this task mirrors (e.g. the "Full Body Strength" session).
  final String? scheduleId;

  const WorkoutTask({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    this.isDone = false,
    this.completedAtLabel,
    this.scheduleId,
  });

  factory WorkoutTask.fromJson(Map<String, dynamic> json) {
    return WorkoutTask(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String? ?? '',
      type: TaskType.values.byName(json['type'] as String),
      isDone: json['is_done'] as bool? ?? false,
      completedAtLabel: json['completed_at_label'] as String?,
      scheduleId: json['schedule_id'] as String?,
    );
  }

  WorkoutTask copyWith({
    String? title,
    String? subtitle,
    bool? isDone,
    String? completedAtLabel,
    bool clearCompletedAt = false,
  }) {
    return WorkoutTask(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      type: type,
      isDone: isDone ?? this.isDone,
      completedAtLabel:
          clearCompletedAt ? null : (completedAtLabel ?? this.completedAtLabel),
      scheduleId: scheduleId,
    );
  }
}

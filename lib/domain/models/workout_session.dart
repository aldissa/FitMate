class SessionSet {
  final double kg;
  final int reps;
  bool done;

  SessionSet({required this.kg, required this.reps, this.done = false});

  String get weightLabel {
    if (kg == 0) return 'BW';
    final value = kg % 1 == 0 ? kg.toStringAsFixed(0) : kg.toStringAsFixed(1);
    return '$value kg';
  }
}

class SessionExercise {
  final String name;
  final List<SessionSet> sets;
  final int restSeconds;

  SessionExercise({
    required this.name,
    required this.sets,
    this.restSeconds = 90,
  });

  int get nextSetIndex => sets.indexWhere((s) => !s.done);
  bool get isComplete => nextSetIndex == -1;
}

class WorkoutSession {
  final String title;
  final String? scheduleId;
  final DateTime startedAt;
  final List<SessionExercise> exercises;
  int currentExercise;

  WorkoutSession({
    required this.title,
    required this.startedAt,
    required this.exercises,
    this.scheduleId,
    this.currentExercise = 0,
  });

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);
  int get doneSets =>
      exercises.fold(0, (sum, e) => sum + e.sets.where((s) => s.done).length);
  bool get isComplete => exercises.every((e) => e.isComplete);
}

class CompletedSession {
  final String title;
  final String finishedLabel;
  final int minutes;
  final int sets;

  const CompletedSession({
    required this.title,
    required this.finishedLabel,
    required this.minutes,
    required this.sets,
  });
}

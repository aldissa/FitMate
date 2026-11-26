import 'package:flutter/foundation.dart';
import '../../domain/models/formatters.dart';
import '../../domain/models/workout_task.dart';
import '../services/fit_mate_service.dart';
import 'workout_schedule_repository.dart';

/// Uses ChangeNotifier so a tick in the checklist shows up immediately on
/// Home and in the Checklist tab badge.
class WorkoutTaskRepository extends ChangeNotifier {
  WorkoutTaskRepository({
    required FitMateService service,
    required WorkoutScheduleRepository scheduleRepository,
  })  : _service = service,
        _schedules = scheduleRepository;

  final FitMateService _service;
  final WorkoutScheduleRepository _schedules;
  final List<WorkoutTask> _tasks = [];
  Future<void>? _loading;

  List<WorkoutTask> get tasks => List.unmodifiable(_tasks);
  List<WorkoutTask> get pendingTasks =>
      _tasks.where((t) => !t.isDone).toList();
  List<WorkoutTask> get completedTasks =>
      _tasks.where((t) => t.isDone).toList();

  Future<void> load() => _loading ??= _fetch();

  Future<void> _fetch() async {
    try {
      final raw = await _service.fetchTasks();
      _tasks
        ..clear()
        ..addAll(raw.map(WorkoutTask.fromJson));
      notifyListeners();
    } catch (_) {
      _loading = null; // allow retry
      rethrow;
    }
  }

  void toggleTask(String id, bool done) {
    final i = _tasks.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _tasks[i] = _tasks[i].copyWith(
      isDone: done,
      completedAtLabel: done ? nowClockLabel() : null,
      clearCompletedAt: !done,
    );
    final scheduleId = _tasks[i].scheduleId;
    if (scheduleId != null) _schedules.setCompleted(scheduleId, done);
    notifyListeners();
  }

  /// Ticks the task that mirrors a schedule (used when a session finishes).
  void completeForSchedule(String scheduleId) {
    final i = _tasks.indexWhere((t) => t.scheduleId == scheduleId);
    if (i == -1 || _tasks[i].isDone) return;
    _tasks[i] = _tasks[i].copyWith(isDone: true, completedAtLabel: nowClockLabel());
    notifyListeners();
  }

  void addTask(WorkoutTask task) {
    _tasks.insert(0, task);
    notifyListeners();
  }
}

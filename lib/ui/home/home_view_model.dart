import '../../data/repositories/workout_schedule_repository.dart';
import '../../data/repositories/workout_session_repository.dart';
import '../../data/repositories/workout_task_repository.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/models/workout_schedule.dart';
import '../../domain/models/workout_task.dart';
import '../core/loadable_view_model.dart';

class HomeViewModel extends LoadableViewModel {
  HomeViewModel({
    required WorkoutScheduleRepository scheduleRepository,
    required WorkoutTaskRepository taskRepository,
    required WorkoutSessionRepository sessionRepository,
    DailyStats stats = kDemoDailyStats,
  })  : _schedules = scheduleRepository,
        _tasks = taskRepository,
        _sessions = sessionRepository,
        _stats = stats {
    _schedules.addListener(notifyListeners);
    _tasks.addListener(notifyListeners);
    _sessions.addListener(notifyListeners);
  }

  final WorkoutScheduleRepository _schedules;
  final WorkoutTaskRepository _tasks;
  final WorkoutSessionRepository _sessions;
  final DailyStats _stats;

  final String userName = 'Aldi';

  @override
  Future<void> load() =>
      runLoad(() => Future.wait([_schedules.load(), _tasks.load()]));

  // Checklist
  List<WorkoutTask> get pendingTasks => _tasks.pendingTasks;
  void toggleTask(String id, bool done) => _tasks.toggleTask(id, done);

  // Schedule
  WorkoutSchedule? get todayWorkout => _schedules.todayWorkout;

  // Consistency
  bool get todayLogged =>
      _schedules.schedules.any((s) => s.isToday && s.isCompleted) ||
      _sessions.history.isNotEmpty;
  int get plannedDays => _stats.plannedDays;
  int get loggedDays => _stats.baseLoggedDays + (todayLogged ? 1 : 0);
  double get consistency => (loggedDays / plannedDays).clamp(0.0, 1.0);

  List<WeekBar> get weekBars => [
        const WeekBar(height: 0.6, done: true),
        const WeekBar(height: 0.85, done: true),
        const WeekBar(height: 0.35, done: false),
        const WeekBar(height: 1.0, done: true),
        const WeekBar(height: 0.75, done: true),
        const WeekBar(height: 0.25, done: false),
        WeekBar(height: 0.8, done: todayLogged),
      ];

  // Nutrition and recovery summary
  int get calorieIntake => _stats.calorieIntake;
  int get calorieTarget => _stats.calorieTarget;
  int get carbsGrams => _stats.carbsGrams;
  int get proteinGrams => _stats.proteinGrams;
  int get fatGrams => _stats.fatGrams;
  double get sleepHours => _stats.sleepHours;
  double get hydrationLiters => _stats.hydrationLiters;
  double get hydrationTargetLiters => _stats.hydrationTargetLiters;

  @override
  void dispose() {
    _schedules.removeListener(notifyListeners);
    _tasks.removeListener(notifyListeners);
    _sessions.removeListener(notifyListeners);
    super.dispose();
  }
}

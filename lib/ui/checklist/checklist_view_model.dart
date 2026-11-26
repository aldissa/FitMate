import '../../data/repositories/workout_task_repository.dart';
import '../../domain/models/workout_task.dart';
import '../core/loadable_view_model.dart';

class ChecklistViewModel extends LoadableViewModel {
  ChecklistViewModel({required WorkoutTaskRepository taskRepository})
      : _tasks = taskRepository {
    _tasks.addListener(notifyListeners);
  }

  final WorkoutTaskRepository _tasks;

  @override
  Future<void> load() => runLoad(_tasks.load);

  List<WorkoutTask> get tasks => _tasks.tasks;
  List<WorkoutTask> get pendingTasks => _tasks.pendingTasks;
  List<WorkoutTask> get completedTasks => _tasks.completedTasks;
  int get pendingCount => pendingTasks.length;

  void toggleTask(String id, bool done) => _tasks.toggleTask(id, done);

  @override
  void dispose() {
    _tasks.removeListener(notifyListeners);
    super.dispose();
  }
}

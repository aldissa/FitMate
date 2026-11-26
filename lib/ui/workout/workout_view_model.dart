import '../../data/exercise_catalog.dart';
import '../../data/repositories/workout_schedule_repository.dart';
import '../../data/repositories/workout_session_repository.dart';
import '../../domain/models/exercise.dart';
import '../../domain/models/workout_schedule.dart';
import '../../domain/models/workout_session.dart';
import '../core/loadable_view_model.dart';

class WorkoutViewModel extends LoadableViewModel {
  WorkoutViewModel({
    required WorkoutScheduleRepository scheduleRepository,
    required WorkoutSessionRepository sessionRepository,
  })  : _schedules = scheduleRepository,
        _sessions = sessionRepository {
    _schedules.addListener(notifyListeners);
    _sessions.addListener(notifyListeners);
  }

  final WorkoutScheduleRepository _schedules;
  final WorkoutSessionRepository _sessions;

  WorkoutCategory _category = WorkoutCategory.strength;
  String _muscleFilter = 'All';
  final Set<String> _savedExerciseIds = {};

  @override
  Future<void> load() => runLoad(_schedules.load);

  WorkoutCategory get selectedCategory => _category;
  String get muscleFilter => _muscleFilter;
  List<CompletedSession> get history => _sessions.history;
  bool isExerciseSaved(String id) => _savedExerciseIds.contains(id);

  List<WorkoutSchedule> schedulesFor(WorkoutCategory c) =>
      _schedules.schedulesFor(c);

  /// "All" plus the muscle groups present in the selected category.
  List<String> get muscleFilters {
    final groups = <String>[];
    for (final e in kExerciseLibrary) {
      if (e.category == _category && !groups.contains(e.muscleGroup)) {
        groups.add(e.muscleGroup);
      }
    }
    return ['All', ...groups];
  }

  List<Exercise> exercisesFor({String query = ''}) {
    final q = query.trim().toLowerCase();
    return kExerciseLibrary.where((e) {
      if (e.category != _category) return false;
      if (_muscleFilter != 'All' && e.muscleGroup != _muscleFilter) {
        return false;
      }
      if (q.isNotEmpty && !e.name.toLowerCase().contains(q)) return false;
      return true;
    }).toList();
  }

  void setCategory(WorkoutCategory c) {
    _category = c;
    _muscleFilter = 'All';
    notifyListeners();
  }

  void setMuscleFilter(String value) {
    _muscleFilter = value;
    notifyListeners();
  }

  void toggleSavedExercise(String id) {
    if (!_savedExerciseIds.remove(id)) _savedExerciseIds.add(id);
    notifyListeners();
  }

  void setScheduleCompleted(String id, bool done) =>
      _schedules.setCompleted(id, done);

  @override
  void dispose() {
    _schedules.removeListener(notifyListeners);
    _sessions.removeListener(notifyListeners);
    super.dispose();
  }
}

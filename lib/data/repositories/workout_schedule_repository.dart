import 'package:flutter/foundation.dart';
import '../../domain/models/workout_schedule.dart';
import '../services/fit_mate_service.dart';

class WorkoutScheduleRepository extends ChangeNotifier {
  WorkoutScheduleRepository({required FitMateService service})
      : _service = service;

  final FitMateService _service;
  final List<WorkoutSchedule> _schedules = [];
  Future<void>? _loading;

  List<WorkoutSchedule> get schedules => List.unmodifiable(_schedules);

  /// Fetches once; callers that ask while a fetch is running share it.
  Future<void> load() => _loading ??= _fetch();

  Future<void> _fetch() async {
    try {
      final raw = await _service.fetchSchedules();
      _schedules
        ..clear()
        ..addAll(raw.map(WorkoutSchedule.fromJson));
      notifyListeners();
    } catch (_) {
      _loading = null; // allow retry
      rethrow;
    }
  }

  List<WorkoutSchedule> schedulesFor(WorkoutCategory category) =>
      _schedules.where((s) => s.category == category).toList();

  /// First workout planned for today that is not finished yet.
  WorkoutSchedule? get todayWorkout {
    for (final s in _schedules) {
      if (s.isToday && !s.isCompleted) return s;
    }
    return null;
  }

  void setCompleted(String id, bool done) {
    final i = _schedules.indexWhere((s) => s.id == id);
    if (i == -1) return;
    _schedules[i] = _schedules[i].copyWith(isCompleted: done);
    notifyListeners();
  }

  void addAll(Iterable<WorkoutSchedule> items) {
    _schedules.addAll(items);
    notifyListeners();
  }
}

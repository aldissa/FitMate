import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../data/repositories/workout_schedule_repository.dart';
import '../../data/repositories/workout_session_repository.dart';
import '../../data/repositories/workout_task_repository.dart';
import '../../domain/models/exercise.dart';
import '../../domain/models/formatters.dart';
import '../../domain/models/workout_schedule.dart';
import '../../domain/models/workout_session.dart';

/// Live workout session and rest timer. Lives for the whole app so a
/// minimized workout can be resumed from Home or the Workout tab.
class ActiveWorkoutViewModel extends ChangeNotifier {
  ActiveWorkoutViewModel({
    required WorkoutScheduleRepository scheduleRepository,
    required WorkoutTaskRepository taskRepository,
    required WorkoutSessionRepository sessionRepository,
  })  : _schedules = scheduleRepository,
        _tasks = taskRepository,
        _sessions = sessionRepository;

  final WorkoutScheduleRepository _schedules;
  final WorkoutTaskRepository _tasks;
  final WorkoutSessionRepository _sessions;

  /// Ticks once per second while a workout session is open. Timer widgets
  /// listen to this instead of the whole ViewModel.
  final ValueNotifier<int> clock = ValueNotifier<int>(0);

  bool _disposed = false;
  WorkoutSession? _session;
  Timer? _ticker;
  int _restTotalSeconds = 90;
  DateTime? _restEndsAt;
  Duration? _restPausedRemaining;

  WorkoutSession? get session => _session;
  bool get hasSession => _session != null;
  Duration get elapsed => _session == null
      ? Duration.zero
      : DateTime.now().difference(_session!.startedAt);
  int get restTotalSeconds => _restTotalSeconds;
  bool get isRestActive => _restEndsAt != null || _restPausedRemaining != null;
  bool get isRestPaused => _restPausedRemaining != null;

  /// Remaining time comes from a timestamp, so it stays correct when the
  /// user leaves the page or the app goes to the background.
  Duration get restRemaining {
    final paused = _restPausedRemaining;
    if (paused != null) return paused;
    final end = _restEndsAt;
    if (end == null) return Duration.zero;
    final left = end.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  /// Opens a session. If one is already running this does nothing, so a
  /// minimized workout resumes instead of restarting.
  void startWorkout({WorkoutSchedule? schedule, Exercise? firstExercise}) {
    if (_session != null) return;
    final exercises = firstExercise != null
        ? [_fromExercise(firstExercise)]
        : _defaultTemplate();
    _session = WorkoutSession(
      title: schedule?.title ??
          (firstExercise != null ? 'Custom Workout' : 'Full Body Strength'),
      scheduleId: schedule?.id,
      startedAt: DateTime.now(),
      exercises: exercises,
    );
    _restEndsAt = null;
    _restPausedRemaining = null;
    _ticker ??= Timer.periodic(const Duration(seconds: 1), _onTick);
    notifyListeners();
  }

  /// Adds an exercise to the running session. Returns the session title, or
  /// null when no session is running.
  String? addToSession(Exercise e) {
    final s = _session;
    if (s == null) return null;
    s.exercises.add(_fromExercise(e));
    notifyListeners();
    return s.title;
  }

  List<SessionExercise> _defaultTemplate() => [
        SessionExercise(name: 'Barbell Bench Press', sets: [
          SessionSet(kg: 70, reps: 8),
          SessionSet(kg: 70, reps: 8),
          SessionSet(kg: 75, reps: 6),
        ]),
        SessionExercise(name: 'Barbell Deadlift', sets: [
          SessionSet(kg: 100, reps: 8),
          SessionSet(kg: 100, reps: 8),
          SessionSet(kg: 105, reps: 6),
        ]),
        SessionExercise(name: 'Dumbbell Romanian Deadlift', sets: [
          SessionSet(kg: 24, reps: 10),
          SessionSet(kg: 24, reps: 10),
          SessionSet(kg: 24, reps: 10),
        ]),
        SessionExercise(name: 'Weighted Pull-Up', sets: [
          SessionSet(kg: 10, reps: 6),
          SessionSet(kg: 10, reps: 6),
          SessionSet(kg: 10, reps: 6),
        ]),
      ];

  SessionExercise _fromExercise(Exercise e) => SessionExercise(
        name: e.name,
        sets: List.generate(
          e.defaultSets,
          (_) => SessionSet(kg: 0, reps: 10),
        ),
      );

  /// Logs the next open set and starts the rest timer.
  void completeActiveSet() {
    final s = _session;
    if (s == null) return;
    final ex = s.exercises[s.currentExercise];
    final i = ex.nextSetIndex;
    if (i == -1) return;
    ex.sets[i].done = true;
    HapticFeedback.selectionClick();

    if (ex.isComplete) {
      if (s.currentExercise < s.exercises.length - 1) {
        s.currentExercise++;
        _startRest(ex.restSeconds);
      } else {
        _restEndsAt = null;
        _restPausedRemaining = null;
      }
    } else {
      _startRest(ex.restSeconds);
    }
    notifyListeners();
  }

  void _startRest(int seconds) {
    _restTotalSeconds = seconds;
    _restEndsAt = DateTime.now().add(Duration(seconds: seconds));
    _restPausedRemaining = null;
  }

  void startRestManually() {
    final s = _session;
    if (s == null) return;
    _startRest(s.exercises[s.currentExercise].restSeconds);
    notifyListeners();
  }

  void pauseRest() {
    if (_restEndsAt == null) return;
    _restPausedRemaining = restRemaining;
    _restEndsAt = null;
    notifyListeners();
  }

  void resumeRest() {
    final left = _restPausedRemaining;
    if (left == null) return;
    _restEndsAt = DateTime.now().add(left);
    _restPausedRemaining = null;
    notifyListeners();
  }

  void addRestTime(int seconds) {
    final extra = Duration(seconds: seconds);
    final paused = _restPausedRemaining;
    if (paused != null) {
      _restPausedRemaining = paused + extra;
    } else if (_restEndsAt != null) {
      _restEndsAt = _restEndsAt!.add(extra);
    } else {
      return;
    }
    _restTotalSeconds += seconds;
    notifyListeners();
  }

  void skipRest() {
    _restEndsAt = null;
    _restPausedRemaining = null;
    notifyListeners();
  }

  void _onTick(Timer _) {
    if (_disposed) return;
    final end = _restEndsAt;
    if (end != null && !end.isAfter(DateTime.now())) {
      _restEndsAt = null;
      HapticFeedback.heavyImpact();
      SystemSound.play(SystemSoundType.alert);
      notifyListeners();
    }
    clock.value++;
  }

  /// Saves the session to history and ticks off the matching schedule/task.
  void finishWorkout() {
    final s = _session;
    if (s == null) return;
    _sessions.save(
      CompletedSession(
        title: s.title,
        finishedLabel: 'Today ${nowClockLabel()}',
        minutes: elapsed.inMinutes < 1 ? 1 : elapsed.inMinutes,
        sets: s.doneSets,
      ),
    );
    final scheduleId = s.scheduleId;
    if (scheduleId != null) {
      _schedules.setCompleted(scheduleId, true);
      _tasks.completeForSchedule(scheduleId);
    }
    _clearSession();
  }

  /// Leaves the session without saving it.
  void endWorkout() => _clearSession();

  void _clearSession() {
    _session = null;
    _restEndsAt = null;
    _restPausedRemaining = null;
    _ticker?.cancel();
    _ticker = null;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    clock.dispose();
    super.dispose();
  }
}

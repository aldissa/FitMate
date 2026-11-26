import 'package:flutter/foundation.dart';
import '../../domain/models/workout_session.dart';

/// Finished workouts (Workout History).
class WorkoutSessionRepository extends ChangeNotifier {
  final List<CompletedSession> _history = [];

  List<CompletedSession> get history => List.unmodifiable(_history);

  void save(CompletedSession session) {
    _history.insert(0, session);
    notifyListeners();
  }
}

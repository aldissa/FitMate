import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../data/repositories/fitness_tip_repository.dart';
import '../data/repositories/gemini_repository.dart';
import '../data/repositories/workout_schedule_repository.dart';
import '../data/repositories/workout_session_repository.dart';
import '../data/repositories/workout_task_repository.dart';
import '../data/services/fit_mate_service.dart';
import '../data/services/gemini_service.dart';
import '../ui/ai_coach/ai_coach_view_model.dart';
import '../ui/checklist/checklist_view_model.dart';
import '../ui/core/app_state.dart';
import '../ui/fitness_tips/fitness_tips_view_model.dart';
import '../ui/home/home_view_model.dart';
import '../ui/workout/active_workout_view_model.dart';
import '../ui/workout/workout_view_model.dart';

/// Every Service and Repository is registered here. Widgets fetch them with
/// `context.read()`.
List<SingleChildWidget> get providers => [
      // Services
      Provider<FitMateService>(create: (_) => FitMateService()),
      Provider<GeminiService>(create: (_) => GeminiService()),

      // Repositories
      ChangeNotifierProvider<WorkoutScheduleRepository>(
        create: (context) => WorkoutScheduleRepository(service: context.read()),
      ),
      ChangeNotifierProvider<WorkoutTaskRepository>(
        create: (context) => WorkoutTaskRepository(
          service: context.read(),
          scheduleRepository: context.read(),
        ),
      ),
      ChangeNotifierProvider<WorkoutSessionRepository>(
        create: (_) => WorkoutSessionRepository(),
      ),
      Provider<FitnessTipRepository>(
        create: (context) => FitnessTipRepository(service: context.read()),
      ),
      Provider<GeminiRepository>(
        create: (context) => GeminiRepository(service: context.read()),
      ),

      // App-wide UI state and the live workout session
      ChangeNotifierProvider<AppState>(create: (_) => AppState()),
      ChangeNotifierProvider<ActiveWorkoutViewModel>(
        create: (context) => ActiveWorkoutViewModel(
          scheduleRepository: context.read(),
          taskRepository: context.read(),
          sessionRepository: context.read(),
        ),
      ),

      // Page ViewModels
      ChangeNotifierProvider<HomeViewModel>(
        create: (context) => HomeViewModel(
          scheduleRepository: context.read(),
          taskRepository: context.read(),
          sessionRepository: context.read(),
        )..load(),
      ),
      ChangeNotifierProvider<WorkoutViewModel>(
        create: (context) => WorkoutViewModel(
          scheduleRepository: context.read(),
          sessionRepository: context.read(),
        )..load(),
      ),
      ChangeNotifierProvider<ChecklistViewModel>(
        create: (context) =>
            ChecklistViewModel(taskRepository: context.read())..load(),
      ),
      ChangeNotifierProvider<AICoachViewModel>(
        create: (context) => AICoachViewModel(
          geminiRepository: context.read(),
          taskRepository: context.read(),
          scheduleRepository: context.read(),
        )..load(),
      ),
      ChangeNotifierProvider<FitnessTipsViewModel>(
        create: (context) =>
            FitnessTipsViewModel(repository: context.read())..load(),
      ),
    ];

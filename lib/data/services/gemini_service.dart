import '../../domain/models/ai_models.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/models/workout_schedule.dart';
import '../exercise_catalog.dart';

/// Gateway to the AI coach.
///
/// This build answers with canned examples so the app runs without a key.
/// The real Gemini call must NOT ship an API key inside the app: replace the
/// bodies below with Firebase AI Logic or a backend proxy (PRD 7.3). The
/// method signatures stay the same, so nothing above this class changes.
class GeminiService {
  Future<ChatMessage> generateReply(
    String prompt, {
    required String messageId,
    required DailyStats stats,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final p = prompt.toLowerCase();

    if (p.contains('swap') ||
        p.contains('substitute') ||
        p.contains('replace') ||
        p.contains('alternative')) {
      return ChatMessage(
        id: messageId,
        fromUser: false,
        text:
            'Here are 2 alternatives that train similar muscles with a different load. '
            'If the tightness is sharp or does not ease, check in with a medical professional.',
        suggestions: _suggestSwaps(prompt),
      );
    }
    if (p.contains('plan') || p.contains('schedule') || p.contains('week')) {
      return ChatMessage(
        id: messageId,
        fromUser: false,
        text:
            'I drafted a 5-day plan from your goal, equipment and preferred days. '
            'Nothing changes in your schedule until you approve it.',
        offersPlan: true,
      );
    }
    if (p.contains('protein') ||
        p.contains('nutrition') ||
        p.contains('meal') ||
        p.contains('eat') ||
        p.contains('calorie') ||
        p.contains('macro')) {
      final left = stats.proteinTarget - stats.proteinGrams;
      return ChatMessage(
        id: messageId,
        fromUser: false,
        text:
            'You are at ${stats.proteinGrams} g of ${stats.proteinTarget} g protein today, so about $left g to go. '
            'Greek yogurt with fruit or a whey shake would close the gap. '
            'These numbers are estimates, not dietary advice.',
      );
    }
    return ChatMessage(
      id: messageId,
      fromUser: false,
      text:
          'I can build a weekly plan, suggest an exercise swap or check your protein for the day. '
          'Try one of the shortcuts above.',
    );
  }

  /// Draft plan. It stays a draft until the user approves it.
  Future<List<AiPlanDay>> generateWeeklyPlan() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const [
      AiPlanDay(
        day: 'Wed',
        title: 'Upper Hypertrophy',
        minutes: 50,
        category: WorkoutCategory.strength,
      ),
      AiPlanDay(
        day: 'Thu',
        title: 'Lower Compound',
        minutes: 55,
        category: WorkoutCategory.strength,
      ),
      AiPlanDay(
        day: 'Fri',
        title: 'Active Zone 2 Recovery',
        minutes: 30,
        category: WorkoutCategory.cardio,
      ),
      AiPlanDay(
        day: 'Sat',
        title: 'Pull Strength',
        minutes: 50,
        category: WorkoutCategory.strength,
      ),
      AiPlanDay(
        day: 'Sun',
        title: 'Mobility Flow',
        minutes: 25,
        category: WorkoutCategory.mobility,
      ),
    ];
  }

  List<SwapSuggestion> _suggestSwaps(String prompt) {
    final lower = prompt.toLowerCase();
    for (final target in kExerciseLibrary) {
      if (!lower.contains(target.name.toLowerCase())) continue;
      final options = kExerciseLibrary
          .where((e) =>
              e.id != target.id &&
              e.category == target.category &&
              e.muscleGroup == target.muscleGroup)
          .take(2)
          .toList();
      if (options.isNotEmpty) {
        return options
            .map((e) => SwapSuggestion(name: e.name, tag: e.equipment))
            .toList();
      }
      break;
    }
    return const [
      SwapSuggestion(name: 'Goblet Squat', tag: 'Lighter spinal load'),
      SwapSuggestion(name: 'Leg Press', tag: 'Quad focused'),
    ];
  }
}

import 'workout_schedule.dart';

enum AiPlanStatus {
  draft('Draft'),
  pendingApproval('Pending approval'),
  approved('Approved'),
  rejected('Rejected'),
  archived('Archived');

  const AiPlanStatus(this.label);
  final String label;
}

class SwapSuggestion {
  final String name;
  final String tag;

  const SwapSuggestion({required this.name, required this.tag});
}

class ChatMessage {
  final String id;
  final bool fromUser;
  final String text;
  final List<SwapSuggestion> suggestions;
  final bool offersPlan;

  const ChatMessage({
    required this.id,
    required this.fromUser,
    required this.text,
    this.suggestions = const [],
    this.offersPlan = false,
  });
}

class AiPlanDay {
  final String day;
  final String title;
  final int minutes;
  final WorkoutCategory category;
  final bool included;

  const AiPlanDay({
    required this.day,
    required this.title,
    required this.minutes,
    required this.category,
    this.included = true,
  });

  AiPlanDay copyWith({bool? included}) {
    return AiPlanDay(
      day: day,
      title: title,
      minutes: minutes,
      category: category,
      included: included ?? this.included,
    );
  }
}

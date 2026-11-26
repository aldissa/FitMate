import '../../data/repositories/gemini_repository.dart';
import '../../data/repositories/workout_schedule_repository.dart';
import '../../data/repositories/workout_task_repository.dart';
import '../../domain/models/ai_models.dart';
import '../../domain/models/dashboard_models.dart';
import '../../domain/models/workout_schedule.dart';
import '../../domain/models/workout_task.dart';
import '../core/loadable_view_model.dart';

class AICoachViewModel extends LoadableViewModel {
  AICoachViewModel({
    required GeminiRepository geminiRepository,
    required WorkoutTaskRepository taskRepository,
    required WorkoutScheduleRepository scheduleRepository,
    DailyStats stats = kDemoDailyStats,
  })  : _gemini = geminiRepository,
        _tasks = taskRepository,
        _schedules = scheduleRepository,
        _stats = stats;

  final GeminiRepository _gemini;
  final WorkoutTaskRepository _tasks;
  final WorkoutScheduleRepository _schedules;
  final DailyStats _stats;

  final List<ChatMessage> _messages = [
    const ChatMessage(
      id: 'm0',
      fromUser: false,
      text:
          'I can help with training, food and recovery. My guidance is educational, not medical advice. '
          'Gemini is not connected in this build, so replies here are examples.',
    ),
  ];
  bool _coachTyping = false;
  int _messageCounter = 0;
  final Set<String> _savedMessageIds = {};
  final Set<String> _scheduledMessageIds = {};

  AiPlanStatus _planStatus = AiPlanStatus.draft;
  List<AiPlanDay> _plan = const [];

  /// Loads the AI-drafted weekly plan.
  @override
  Future<void> load() => runLoad(() async {
        _plan = await _gemini.generateWeeklyPlan();
        _planStatus = AiPlanStatus.pendingApproval;
      });

  // ---- Chat ----------------------------------------------------------------

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isCoachTyping => _coachTyping;
  bool isMessageSaved(String id) => _savedMessageIds.contains(id);
  bool isMessageScheduled(String id) => _scheduledMessageIds.contains(id);

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _messages.add(ChatMessage(
      id: 'u${_messageCounter++}',
      fromUser: true,
      text: trimmed,
    ));
    _coachTyping = true;
    notifyListeners();

    final replyId = 'a${_messageCounter++}';
    try {
      _messages.add(await _gemini.sendMessage(
        trimmed,
        messageId: replyId,
        stats: _stats,
      ));
    } catch (_) {
      _messages.add(ChatMessage(
        id: replyId,
        fromUser: false,
        text: 'Sorry, I could not reach the coach. Please try again.',
      ));
    } finally {
      _coachTyping = false;
      notifyListeners();
    }
  }

  void toggleSavedMessage(String id) {
    if (!_savedMessageIds.remove(id)) _savedMessageIds.add(id);
    notifyListeners();
  }

  /// Adds the first suggestion of a message to the checklist.
  void addSuggestionToTasks(ChatMessage message) {
    if (message.suggestions.isEmpty ||
        _scheduledMessageIds.contains(message.id)) {
      return;
    }
    final s = message.suggestions.first;
    _tasks.addTask(WorkoutTask(
      id: 'ai-${message.id}',
      title: 'Swap in: ${s.name}',
      subtitle: 'From AI Coach · ${s.tag}',
      type: TaskType.workout,
    ));
    _scheduledMessageIds.add(message.id);
    notifyListeners();
  }

  // ---- AI plan -------------------------------------------------------------

  AiPlanStatus get planStatus => _planStatus;
  List<AiPlanDay> get plan => List.unmodifiable(_plan);

  void togglePlanDay(int index, bool included) {
    if (_planStatus == AiPlanStatus.approved) return;
    final next = List<AiPlanDay>.of(_plan);
    next[index] = next[index].copyWith(included: included);
    _plan = next;
    notifyListeners();
  }

  /// The AI never edits the live schedule on its own. Approval is the only
  /// path that adds the plan's days to it.
  void approvePlan() {
    if (_planStatus == AiPlanStatus.approved) return;
    _schedules.addAll(
      _plan.where((d) => d.included).map(
            (d) => WorkoutSchedule(
              id: 'ai-${d.day}',
              title: d.title,
              category: d.category,
              dayLabel: d.day,
              timeLabel: '18:00',
              durationMinutes: d.minutes,
              kcal: d.minutes * 7,
              exerciseCount: 4,
              level: 'Intermediate',
            ),
          ),
    );
    _planStatus = AiPlanStatus.approved;
    notifyListeners();
  }
}

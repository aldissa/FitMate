import '../../domain/models/ai_models.dart';
import '../../domain/models/dashboard_models.dart';
import '../services/gemini_service.dart';

class GeminiRepository {
  GeminiRepository({required GeminiService service}) : _service = service;

  final GeminiService _service;

  Future<ChatMessage> sendMessage(
    String prompt, {
    required String messageId,
    required DailyStats stats,
  }) =>
      _service.generateReply(prompt, messageId: messageId, stats: stats);

  Future<List<AiPlanDay>> generateWeeklyPlan() =>
      _service.generateWeeklyPlan();
}

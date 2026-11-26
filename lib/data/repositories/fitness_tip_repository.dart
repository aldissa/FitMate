import '../../domain/models/fitness_tip.dart';
import '../services/fit_mate_service.dart';

class FitnessTipRepository {
  FitnessTipRepository({required FitMateService service}) : _service = service;

  final FitMateService _service;

  Future<List<FitnessTip>> getTips() async {
    final raw = await _service.fetchTips();
    return raw.map(FitnessTip.fromJson).toList();
  }
}

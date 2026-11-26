import '../../data/repositories/fitness_tip_repository.dart';
import '../../domain/models/fitness_tip.dart';
import '../core/loadable_view_model.dart';

class FitnessTipsViewModel extends LoadableViewModel {
  FitnessTipsViewModel({required FitnessTipRepository repository})
      : _repository = repository;

  final FitnessTipRepository _repository;

  List<FitnessTip> _tips = const [];
  String _selectedCategory = 'All';

  List<FitnessTip> get tips => _tips;
  String get selectedCategory => _selectedCategory;

  /// "All" plus the categories present in the loaded tips.
  List<String> get categories {
    final result = <String>[];
    for (final t in _tips) {
      if (!result.contains(t.category)) result.add(t.category);
    }
    return ['All', ...result];
  }

  List<FitnessTip> get visibleTips => _selectedCategory == 'All'
      ? _tips
      : _tips.where((t) => t.category == _selectedCategory).toList();

  @override
  Future<void> load() => runLoad(() async {
        _tips = await _repository.getTips();
      });

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
}

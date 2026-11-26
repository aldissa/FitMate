import 'package:fit_mate/data/repositories/fitness_tip_repository.dart';
import 'package:fit_mate/data/services/fit_mate_service.dart';
import 'package:fit_mate/ui/fitness_tips/fitness_tips_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

/// Service that answers instantly (or fails) so the test needs no real delay.
class _FakeService extends FitMateService {
  _FakeService({this.fail = false});

  final bool fail;

  @override
  Future<List<Map<String, dynamic>>> fetchTips() async {
    if (fail) throw Exception('network down');
    return [
      {
        'id': 'a',
        'title': 'Tip A',
        'category': 'Workout',
        'description': 'desc A',
        'content': 'content A',
      },
      {
        'id': 'b',
        'title': 'Tip B',
        'category': 'Nutrition',
        'description': 'desc B',
        'content': 'content B',
      },
    ];
  }
}

FitnessTipsViewModel _build({bool fail = false}) => FitnessTipsViewModel(
      repository: FitnessTipRepository(service: _FakeService(fail: fail)),
    );

void main() {
  group('FitnessTipsViewModel', () {
    test('starts idle with no data', () {
      final vm = _build();
      expect(vm.isLoading, isFalse);
      expect(vm.tips, isEmpty);
      expect(vm.error, isNull);
    });

    test('isLoading is true while load() runs and false afterwards', () async {
      final vm = _build();
      final future = vm.load();
      expect(vm.isLoading, isTrue);
      await future;
      expect(vm.isLoading, isFalse);
    });

    test('load() receives the tips and builds the categories', () async {
      final vm = _build();
      await vm.load();
      expect(vm.error, isNull);
      expect(vm.tips, hasLength(2));
      expect(vm.tips.first.title, 'Tip A');
      expect(vm.categories, ['All', 'Workout', 'Nutrition']);
    });

    test('setCategory filters the visible tips', () async {
      final vm = _build();
      await vm.load();
      vm.setCategory('Nutrition');
      expect(vm.visibleTips, hasLength(1));
      expect(vm.visibleTips.single.id, 'b');
    });

    test('a failing service sets error instead of throwing', () async {
      final vm = _build(fail: true);
      await vm.load();
      expect(vm.isLoading, isFalse);
      expect(vm.error, isNotNull);
      expect(vm.tips, isEmpty);
    });
  });
}

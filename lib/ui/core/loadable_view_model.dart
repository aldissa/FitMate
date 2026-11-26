import 'package:flutter/foundation.dart';

/// Base for page ViewModels: `isLoading`, `error` and `load()`.
abstract class LoadableViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  bool _disposed = false;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> load();

  /// Runs [action] while flipping `isLoading` and capturing failures in
  /// `error`, so a failing service never crashes the screen.
  @protected
  Future<void> runLoad(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (_) {
      _error = 'Could not load data. Check your connection and try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

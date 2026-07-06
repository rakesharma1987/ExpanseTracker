import 'package:flutter/foundation.dart';

enum ViewState { idle, loading, error }

/// Common ChangeNotifier base for all ViewModels: exposes loading/error
/// state so Views can show spinners/snackbars without duplicating logic.
abstract class BaseViewModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  ViewState get state => _state;
  bool get isLoading => _state == ViewState.loading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void setLoading() {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void setIdle() {
    _state = ViewState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void setError(String message) {
    _state = ViewState.error;
    _errorMessage = message;
    notifyListeners();
  }

  /// Runs [action], automatically toggling loading/error state around it.
  Future<T?> runCatching<T>(Future<T> Function() action) async {
    try {
      setLoading();
      final result = await action();
      setIdle();
      return result;
    } catch (e) {
      setError(e.toString());
      return null;
    }
  }
}

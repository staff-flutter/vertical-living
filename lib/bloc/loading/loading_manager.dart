import 'dart:async';
import 'loading_bloc.dart';

class LoadingManager {
  static LoadingBloc? _loadingBloc;
  static int _activeRequests = 0;
  static Timer? _safetyTimer;

  static LoadingBloc? get loadingBloc => _loadingBloc;
  static int get activeRequests => _activeRequests;

  static void initialize(LoadingBloc loadingBloc) {
    _loadingBloc = loadingBloc;
  }

  static void showLoading({String? message}) {
    if (_activeRequests == 0) {
      _loadingBloc?.showLoading(message: message);
      _startSafetyTimer();
    }
    _activeRequests++;
  }

  static void hideLoading() {
    if (_activeRequests > 0) {
      _activeRequests--;
    }
    if (_activeRequests == 0) {
      _loadingBloc?.hideLoading();
      _safetyTimer?.cancel();
    }
  }

  static void forceHideLoading() {
    _activeRequests = 0;
    _loadingBloc?.hideLoading();
    _safetyTimer?.cancel();
  }

  static void resetLoading() {
    _activeRequests = 0;
    _loadingBloc?.resetLoading();
    _safetyTimer?.cancel();
  }

  static void _startSafetyTimer() {
    _safetyTimer?.cancel();
    _safetyTimer = Timer(const Duration(seconds: 65), () {
      forceHideLoading();
    });
  }
}

import 'loading_bloc.dart';

class LoadingManager {
  static LoadingBloc? _loadingBloc;

  static LoadingBloc? get loadingBloc => _loadingBloc;

  static void initialize(LoadingBloc loadingBloc) {
    _loadingBloc = loadingBloc;
  }

  static void showLoading({String? message}) {
    _loadingBloc?.showLoading(message: message);
  }

  static void hideLoading() {
    _loadingBloc?.hideLoading();
  }

  static void resetLoading() {
    _loadingBloc?.resetLoading();
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'loading_event.dart';
import 'loading_state.dart';

class LoadingBloc extends Bloc<LoadingEvent, LoadingState> {
  LoadingBloc() : super(LoadingInitial()) {
    on<ShowLoading>(_onShowLoading);
    on<HideLoading>(_onHideLoading);
    on<ResetLoading>(_onResetLoading);
  }

  void _onShowLoading(ShowLoading event, Emitter<LoadingState> emit) {
    if (state is LoadingVisible) {
      final currentState = state as LoadingVisible;
      emit(currentState.copyWith(
        message: event.message ?? currentState.message,
        requestCount: currentState.requestCount + 1,
      ));
    } else {
      emit(LoadingVisible(
        message: event.message,
        requestCount: 1,
      ));
    }
  }

  void _onHideLoading(HideLoading event, Emitter<LoadingState> emit) {
    if (state is LoadingVisible) {
      final currentState = state as LoadingVisible;
      if (currentState.requestCount > 1) {
        emit(currentState.copyWith(
          requestCount: currentState.requestCount - 1,
        ));
      } else {
        emit(LoadingHidden());
      }
    }
  }

  void _onResetLoading(ResetLoading event, Emitter<LoadingState> emit) {
    emit(LoadingHidden());
  }

  // Convenience methods for easy access
  void showLoading({String? message}) {
    add(ShowLoading(message: message));
  }

  void hideLoading() {
    add(HideLoading());
  }

  void resetLoading() {
    add(ResetLoading());
  }
}

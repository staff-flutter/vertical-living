import 'package:equatable/equatable.dart';

abstract class LoadingState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LoadingInitial extends LoadingState {}

class LoadingVisible extends LoadingState {
  final String? message;
  final int requestCount;

  LoadingVisible({this.message, this.requestCount = 1});

  LoadingVisible copyWith({
    String? message,
    int? requestCount,
  }) {
    return LoadingVisible(
      message: message ?? this.message,
      requestCount: requestCount ?? this.requestCount,
    );
  }

  @override
  List<Object?> get props => [message, requestCount];
}

class LoadingHidden extends LoadingState {}

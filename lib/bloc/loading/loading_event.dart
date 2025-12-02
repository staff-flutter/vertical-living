import 'package:equatable/equatable.dart';

abstract class LoadingEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ShowLoading extends LoadingEvent {
  final String? message;

  ShowLoading({this.message});

  @override
  List<Object?> get props => [message];
}

class HideLoading extends LoadingEvent {}

class ResetLoading extends LoadingEvent {}

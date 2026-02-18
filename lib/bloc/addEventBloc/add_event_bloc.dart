import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/models/work_event.dart';

class AddEventState {
  final List<WorkEvent> events;
  const AddEventState({required this.events});
  factory AddEventState.initial() => const AddEventState(events: []);
  AddEventState copyWith({List<WorkEvent>? events}) {
    return AddEventState(events: events ?? this.events);
  }
}

class AddEventBloc extends Cubit<AddEventState> {
  AddEventBloc() : super(AddEventState.initial());

  void addSchedule(WorkEvent event) {
    final updated = List<WorkEvent>.from(state.events)..add(event);
    emit(state.copyWith(events: updated));
  }

  void deleteSchedule(int index) {
    if (index >= 0 && index < state.events.length) {
      final updated = List<WorkEvent>.from(state.events)..removeAt(index);
      emit(state.copyWith(events: updated));
    }
  }
}

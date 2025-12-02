import 'package:vertical_living/models/task.dart';

abstract class StaffTasksState {}

class TasksLoading extends StaffTasksState {}

class TasksLoaded extends StaffTasksState {
  final List<Task> tasks;

  TasksLoaded(this.tasks);
}

class TaskDeleted extends StaffTasksState {}

class StaffTasksError extends StaffTasksState {
  final String message;

  StaffTasksError(this.message);
}


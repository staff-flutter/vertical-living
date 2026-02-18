import 'package:flutter/material.dart';

abstract class StaffTasksEvent {}

class LoadTasks extends StaffTasksEvent {
  final String organizationId;
  LoadTasks(this.organizationId);
}

class LoadPendingTasks extends StaffTasksEvent {
  final String organizationId;
  final bool showOtherStaffTasks;
  LoadPendingTasks(this.organizationId, {this.showOtherStaffTasks = false});
}

class FilterTasks extends StaffTasksEvent {
  final String organizationId;
  final String? searchQuery;
  final String? status;
  final String? priority;
  final String department;
  final String? project;
  final bool pending;
  final bool overdue;
  final DateTimeRange? dateRange;
  final bool dependencies;

  FilterTasks({
    required this.organizationId,
    this.searchQuery,
    this.status,
    this.priority,
    required this.department,
    this.project,
    this.pending = false,
    this.overdue = false,
    this.dateRange, 
    this.dependencies = false,
  });
}

class DeleteTask extends StaffTasksEvent {
  final String taskId;

  DeleteTask(this.taskId);
}


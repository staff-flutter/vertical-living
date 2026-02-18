import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/models/task.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
import 'staff_tasks_event.dart';
import 'staff_tasks_state.dart';

class StaffTasksBloc extends Bloc<StaffTasksEvent, StaffTasksState> {
  List<Task> _allTasks = [];

  StaffTasksBloc() : super(TasksLoading()) {
    on<LoadTasks>(_onLoadTasks);
    on<LoadPendingTasks>(_onLoadPendingTasks);
    on<FilterTasks>(_onFilterTasks);
    on<DeleteTask>(_onDeleteTask);
  }

  void _onLoadTasks(LoadTasks event, Emitter<StaffTasksState> emit) async {
    emit(TasksLoading());
    try {
      final response = await StaffTaskApiService.getAllTasks(
        organizationId: event.organizationId,
      );
      if (response.success && response.data != null) {
        List<Map<String, dynamic>> tasksData = [];

        if (response.data is List) {
          tasksData = (response.data as List).map((item) => Map<String, dynamic>.from(item as Map)).toList();
          }
        else if (response.data is Map) {
          final dataMap = response.data as Map<String, dynamic>;
          if (dataMap.containsKey('data') && dataMap['data'] is List) {
            tasksData = (dataMap['data'] as List).map((item) => Map<String, dynamic>.from(item as Map)).toList();
          }
        }
        
        _allTasks = tasksData.map((taskJson) => Task.fromJson(taskJson)).toList();
        emit(TasksLoaded(_allTasks));
      } else {
        emit(StaffTasksError(response.message ?? 'Failed to load tasks'));
      }
    } catch (e) {
      emit(StaffTasksError('Failed to load tasks: $e'));
    }
  }

  void _onLoadPendingTasks(LoadPendingTasks event, Emitter<StaffTasksState> emit) async {
    emit(TasksLoading());
    try {
      final response = await StaffTaskApiService.getAssociatedStaffTasks(
        organizationId: event.organizationId,
      );

      if (response.success && response.data != null) {
        List<Map<String, dynamic>> tasksData = [];
        
        if (response.data is List) {
          tasksData = (response.data as List).map((item) => Map<String, dynamic>.from(item as Map)).toList();
        }
        else if (response.data is Map) {
          final dataMap = response.data as Map<String, dynamic>;
          if (dataMap.containsKey('data') && dataMap['data'] is List) {
            tasksData = (dataMap['data'] as List).map((item) => Map<String, dynamic>.from(item as Map)).toList();
          }
        }
        
        _allTasks = tasksData.map((taskJson) => Task.fromJson(taskJson)).toList();
        emit(TasksLoaded(_allTasks));
      } else {
        emit(StaffTasksError(response.message ?? 'Failed to load pending tasks'));
      }
    } catch (e) {
      emit(StaffTasksError('Failed to load pending tasks: $e'));
    }
  }

  void _onFilterTasks(FilterTasks event, Emitter<StaffTasksState> emit) {
    List<Task> filteredTasks = _allTasks.where((task) {
      bool matchesSearch = event.searchQuery == null ||
          event.searchQuery!.isEmpty ||
          task.title.toLowerCase().contains(event.searchQuery!.toLowerCase()) ||
          task.description.toLowerCase().contains(event.searchQuery!.toLowerCase());

      bool matchesStatus = event.status == null || event.status!.isEmpty || task.status == event.status;
      bool matchesPriority = event.priority == null || event.priority!.isEmpty || task.priority.toLowerCase() == event.priority!.toLowerCase();
      bool matchesDepartment = event.department.isEmpty || task.department == event.department;
      bool matchesProject = event.project == null || event.project!.isEmpty || task.project == event.project;
      
      // Overdue filtering
      bool matchesOverdue = !event.overdue || (task.dueDate.isNotEmpty && DateTime.tryParse(task.dueDate)?.isBefore(DateTime.now()) == true);
      
      // Dependencies filtering - check if task has dependencies
      bool matchesDependencies = !event.dependencies || task.dependentTaskIds.isNotEmpty;

      return matchesSearch && matchesStatus && matchesPriority && matchesDepartment && matchesProject && matchesOverdue && matchesDependencies;
    }).toList();

    emit(TasksLoaded(filteredTasks));
  }

  void _onDeleteTask(DeleteTask event, Emitter<StaffTasksState> emit) {
    try {
      _allTasks.removeWhere((task) => task.id == event.taskId);
      emit(TaskDeleted());
      emit(TasksLoaded(_allTasks));
    } catch (e) {
      emit(StaffTasksError('Failed to delete task: $e'));
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/models/task.dart';

import 'package:vertical_living/services/staff/staff_tasks_service.dart';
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
    print('🚀 StaffTasksBloc._onLoadTasks called');
    print('📋 Organization ID: "${event.organizationId}"');
    
    emit(TasksLoading());
    try {
      print('📋 Calling StaffTasksService.getAllTasks...');
      final response = await StaffTasksService.getAllTasks(
        organizationId: event.organizationId,
      );
      
      print('📡 Service Response:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Data: ${response.data}');
      
      if (response.success && response.data != null) {
        final tasksData = response.data['data'] as List? ?? [];
        print('📋 Tasks data count: ${tasksData.length}');
        print('📋 Raw tasks data: $tasksData');
        
        _allTasks = tasksData.map((taskJson) => Task.fromJson(taskJson)).toList();
        print('✅ Successfully parsed ${_allTasks.length} tasks');
        emit(TasksLoaded(_allTasks));
      } else {
        print('❌ Service call failed: ${response.message}');
        emit(StaffTasksError(response.message));
      }
    } catch (e) {
      print('💥 Exception in _onLoadTasks: $e');
      emit(StaffTasksError('Failed to load tasks: $e'));
    }
  }

  void _onLoadPendingTasks(LoadPendingTasks event, Emitter<StaffTasksState> emit) async {
    print('🚀 StaffTasksBloc._onLoadPendingTasks called');
    print('📋 Organization ID: "${event.organizationId}"');
    
    emit(TasksLoading());
    try {
      print('📋 Calling StaffTasksService.getPendingTasks...');
      final response = await StaffTasksService.getPendingTasks(
        organizationId: event.organizationId,
      );
      
      print('📡 Pending Tasks Service Response:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Data: ${response.data}');
      
      if (response.success && response.data != null) {
        final tasksData = response.data['data'] as List? ?? [];
        print('📋 Pending tasks data count: ${tasksData.length}');
        print('📋 Raw pending tasks data: $tasksData');
        
        _allTasks = tasksData.map((taskJson) => Task.fromJson(taskJson)).toList();
        print('✅ Successfully parsed ${_allTasks.length} pending tasks');
        emit(TasksLoaded(_allTasks));
      } else {
        print('❌ Pending tasks service call failed: ${response.message}');
        emit(StaffTasksError(response.message));
      }
    } catch (e) {
      print('💥 Exception in _onLoadPendingTasks: $e');
      emit(StaffTasksError('Failed to load pending tasks: $e'));
    }
  }

  void _onFilterTasks(FilterTasks event, Emitter<StaffTasksState> emit) {
    List<Task> filteredTasks = _allTasks.where((task) {
      bool matchesSearch = event.searchQuery == null ||
          event.searchQuery!.isEmpty ||
          task.title.toLowerCase().contains(event.searchQuery!.toLowerCase()) ||
          task.description.toLowerCase().contains(event.searchQuery!.toLowerCase());

      bool matchesStatus = event.status == null || task.status == event.status;
      bool matchesDepartment = task.department == event.department;

      return matchesSearch && matchesStatus && matchesDepartment;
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


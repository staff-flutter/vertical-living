import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class StaffTasksService {
  /// Get all tasks for an organization
  static Future<ApiResponse> getAllTasks({
    required String organizationId,
  }) async {
    try {
      final endpoint = '/api/stafftasks/$organizationId/tasks';

      final response = await ApiService.dio.get(
        endpoint,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: response.statusCode == 404
            ? 'Tasks endpoint not found: ${response.data?['message'] ?? 'API endpoint does not exist'}'
            : response.data?['message'] ?? 'Tasks retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      if (e is DioException) {
        return ApiResponse(
          success: false,
          message: e.response?.data?['message'] ?? e.message ?? 'Failed to get tasks',
          statusCode: e.response?.statusCode ?? 0,
        );
      }

      return ApiResponse(
        success: false,
        message: 'Failed to get tasks: $e',
        statusCode: 0,
      );
    }
  }

  /// Get a single task by its ID
  static Future<ApiResponse> getSingleTask(String taskId) async {
    try {
      final response = await ApiService.dio.get('/api/stafftasks/singletask/$taskId');
      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Task fetched successfully',
        data: response.data['data'],
        statusCode: response.statusCode!,
      );
    } catch (e) {
      if (e is DioException) {
        return ApiResponse(
          success: false,
          message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch task',
          statusCode: e.response?.statusCode ?? 0,
        );
      }
      return ApiResponse(success: false, message: 'Failed to fetch task: $e', statusCode: 0);
    }
  }

  /// Update a main task
  static Future<ApiResponse> updateTask(String taskId, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.dio.put('/api/stafftasks/tasks/$taskId', data: data);
      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: response.data['message'] ?? 'Task updated successfully',
        data: response.data['data'],
        statusCode: response.statusCode!,
      );
    } catch (e) {
      if (e is DioException) {
        return ApiResponse(
          success: false,
          message: e.response?.data?['message'] ?? e.message ?? 'Failed to update task',
          statusCode: e.response?.statusCode ?? 0,
        );
      }
      return ApiResponse(success: false, message: 'Failed to update task: $e', statusCode: 0);
    }
  }

  /// Update subtask status
  static Future<ApiResponse> updateSubtaskStatus(String mainTaskId, Map<String, dynamic> data) async {
    try {
      final response = await ApiService.dio.put('/api/stafftasks/tasks/$mainTaskId', data: data);
      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: response.data['message'] ?? 'Subtask status updated successfully',
        data: response.data['data'],
        statusCode: response.statusCode!,
      );
    } catch (e) {
      if (e is DioException) {
        return ApiResponse(
          success: false,
          message: e.response?.data?['message'] ?? e.message ?? 'Failed to update subtask status',
          statusCode: e.response?.statusCode ?? 0,
        );
      }
      return ApiResponse(success: false, message: 'Failed to update subtask status: $e', statusCode: 0);
    }
  }

  /// Get pending tasks for staff
  static Future<ApiResponse> getPendingTasks({
    required String organizationId,
  }) async {
    try {
      final endpoint = '/api/stafftasks/otherpendingstafftask/$organizationId';

      final response = await ApiService.dio.get(
        endpoint,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: response.statusCode == 404
            ? 'Pending tasks endpoint not found: ${response.data?['message'] ?? 'API endpoint does not exist'}'
            : response.data?['message'] ?? 'Pending tasks retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      if (e is DioException) {
        return ApiResponse(
          success: false,
          message: e.response?.data?['message'] ?? e.message ?? 'Failed to get pending tasks',
          statusCode: e.response?.statusCode ?? 0,
        );
      }

      return ApiResponse(
        success: false,
        message: 'Failed to get pending tasks: $e',
        statusCode: 0,
      );
    }
  }

  /// Get projects for dropdown
  static Future<ApiResponse> getProjects({
    required String organizationId,
  }) async {
    try {
      final endpoint = '/api/project/getprojects/$organizationId';

      final response = await ApiService.dio.get(endpoint);

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Projects retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to get projects: $e',
        statusCode: 0,
      );
    }
  }

  /// Get staff users for assignee dropdown
  static Future<ApiResponse> getStaffUsers({
    required String organizationId,
  }) async {
    try {
      final endpoint = '/api/getusers/$organizationId/staff';

      final response = await ApiService.dio.get(endpoint);

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Staff users retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to get staff users: $e',
        statusCode: 0,
      );
    }
  }

  /// Get work libraries for dropdown
  static Future<ApiResponse> getWorkLibraries({
    required String organizationId,
  }) async {
    try {
      final endpoint = '/api/worklibrary/getworklibrary/$organizationId';

      final response = await ApiService.dio.get(endpoint);

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Work libraries retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Failed to get work libraries: $e',
        statusCode: 0,
      );
    }
  }
}

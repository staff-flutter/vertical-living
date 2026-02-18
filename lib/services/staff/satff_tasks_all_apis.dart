import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class StaffTaskApiService {
  static final Dio _dio = ApiService.dio;

  // Debug helper to log FormData contents
  static void _logFormData(FormData formData) {
    for (var field in formData.fields) {
      }
    for (var file in formData.files) {
      }
    }

  // Validate and clean task data before sending
  static String _cleanTaskData(String tasksJson) {
    // Remove empty string fields and fix inconsistencies
    return tasksJson
        .replaceAll('"assigneeId":"",', '"assigneeId":null,')
        .replaceAll('"projectId":"",', '"projectId":null,')
        .replaceAll('"due":"",', '"due":null,')
        .replaceAll('"High"', '"high"')
        .replaceAll('"Medium"', '"medium"')
        .replaceAll('"Low"', '"low"')
        .replaceAll('"Site"', '"site"')
        .replaceAll('"Procurement"', '"procurement"')
        .replaceAll('"Design"', '"design"')
        .replaceAll('"Accounting"', '"accounting"')
        .replaceAll('"images":[{}]', '"images":[]');
  }

  // Create multiple staff tasks (FormData for files + fields)
  static Future<ApiResponse<Map<String, dynamic>>> createStaffTasksBulk(FormData formData) async {
    try {
      // Clean the tasks data
      final cleanedFormData = FormData();
      for (var field in formData.fields) {
        if (field.key == 'tasks') {
          cleanedFormData.fields.add(MapEntry(field.key, _cleanTaskData(field.value)));
        } else {
          cleanedFormData.fields.add(field);
        }
      }
      cleanedFormData.files.addAll(formData.files);
      
      _logFormData(cleanedFormData); // Debug logging
      final response = await _dio.post(
        '/api/stafftasks/tasks/bulk',
        data: cleanedFormData,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = 'Failed to create bulk tasks';
      if (e.response?.statusCode == 500) {
        final serverMessage = e.response?.data?['message'] ?? e.response?.data?.toString() ?? 'Server validation failed';
        errorMessage = 'Server error: $serverMessage';
      }
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: errorMessage);
    }
  }

  // Create staff task from work library
  static Future<ApiResponse<Map<String, dynamic>>> createTaskFromWorkLibrary(FormData formData) async {
    try {
      final response = await _dio.post(
        '/api/stafftasks/tasks/taskfromwork',
        data: formData,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = 'Failed to create task from work library';
      if (e.response?.statusCode == 500) {
        errorMessage = 'Server error: ${e.response?.data?['message'] ?? 'Please check required fields and try again'}';
      }
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: errorMessage);
    }
  }

  // Update subtask name
  static Future<ApiResponse<Map<String, dynamic>>> updateSubTaskName({
    required String mainTaskId,
    required String subTaskId,
    required String title,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/stafftasks/tasks/$mainTaskId/subtasks/$subTaskId',
        data: {'taskName': title}, // Changed from 'title' to 'taskName'
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = 'Failed to update subtask name';
      if (e.response?.statusCode == 400) {
        errorMessage = 'Bad request: ${e.response?.data?['message'] ?? 'Invalid data format'}';
      }
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: errorMessage);
    }
  }

  // Update comments of a subtask
  static Future<ApiResponse<Map<String, dynamic>>> updateSubTaskComments({
    required String mainTaskId,
    required String subTaskId,
    required String comments,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/stafftasks/tasks/$mainTaskId/$subTaskId/updatecomments',
        data: {'comments': comments},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to update subtask comments');
    }
  }

  // Delete a subtask
  static Future<ApiResponse<Map<String, dynamic>>> deleteSubTask({
    required String mainTaskId,
    required String subTaskId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/stafftasks/tasks/$mainTaskId/subtasks/$subTaskId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete subtask');
    }
  }

  // Update main task partial
  static Future<ApiResponse<Map<String, dynamic>>> updateMainTask({
    required String mainTaskId,
    required Map<String, dynamic> fields,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/stafftasks/tasks/$mainTaskId',
        data: fields,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to update main task');
    }
  }

  // Delete main task
  static Future<ApiResponse<Map<String, dynamic>>> deleteMainTask(String mainTaskId) async {
    try {
      final response = await _dio.delete(
        '/api/stafftasks/tasks/$mainTaskId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete main task');
    }
  }

  // Add status update to subtask history
  static Future<ApiResponse<Map<String, dynamic>>> addSubTaskHistory({
    required String mainTaskId,
    required String subTaskId,
    required Map<String, dynamic> statusNote,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/stafftasks/tasks/$mainTaskId/subtasks/$subTaskId/history',
        data: statusNote,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to add subtask history');
    }
  }

  // Suggest subtasks by title
  static Future<ApiResponse<List<Map<String, dynamic>>>> suggestSubtasks(String title) async {
    try {
      final response = await _dio.get(
        '/api/stafftasks/suggest/subtasks',
        queryParameters: {'title': title},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get subtask suggestions');
    }
  }

  // Get all tasks (with optional filters)
  static Future<ApiResponse<Map<String, dynamic>>> getAllTasks({
    required String organizationId,
    Map<String, dynamic>? query,
  }) async {
    try {
      final params = {'organizationId': organizationId, ...?query};
      final response = await _dio.get('/api/stafftasks/$organizationId/tasks', queryParameters: params);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get all tasks');
    }
  }

  // Get single task by id
  static Future<ApiResponse<Map<String, dynamic>>> getSingleTask(String id) async {
    if (id.isEmpty) {
      return ApiResponse(success: false, statusCode: 400, message: 'Task ID cannot be empty');
    }
    
    try {
      final response = await _dio.get('/api/stafftasks/singletask/$id');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        try {
          final response = await _dio.get('/api/stafftasks/tasks/$id');
          return ApiResponse.fromJson(response.data, response.statusCode!);
        } on DioException catch (e2) {
          return ApiResponse(success: false, statusCode: e2.response?.statusCode ?? 0, message: e2.message ?? 'Failed to get single task');
        }
      }
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get single task');
    }
  }

  // Get tasks assigned to current staff
  static Future<ApiResponse<Map<String, dynamic>>> getAssociatedStaffTasks({
    required String organizationId,
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get(
        '/api/stafftasks/associatedstaffstask/$organizationId',
        queryParameters: query,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get associated staff tasks');
    }
  }

  // Get tasks of other staff (not completed)
  static Future<ApiResponse<List<Map<String, dynamic>>>> getOtherPendingStaffTasks({
    required String organizationId,
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get(
        '/api/stafftasks/otherpendingstafftask/$organizationId',
        queryParameters: query,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get other pending staff tasks');
    }
  }

  // Get all tasks with filters
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllTasksWithFilters({
    required String organizationId,
    String? status,
    String? priority,
    String? assigneeId,
    String? projectId,
    String? department,
    bool? overdue,
    String? createdAt,
    bool? dependencies,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (priority != null) queryParams['priority'] = priority;
      if (assigneeId != null) queryParams['assigneeId'] = assigneeId;
      if (projectId != null) queryParams['projectId'] = projectId;
      if (department != null) queryParams['department'] = department;
      if (overdue != null) queryParams['overdue'] = overdue;
      if (createdAt != null) queryParams['createdAt'] = createdAt;
      if (dependencies != null) queryParams['dependencies'] = dependencies;

      final response = await _dio.get(
        '/api/stafftasks/$organizationId/tasks',
        queryParameters: queryParams,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get tasks with filters');
    }
  }

  // Get associated staff tasks with filters
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAssociatedStaffTasksWithFilters({
    required String organizationId,
    String? status,
    String? priority,
    String? projectId,
    String? department,
    bool? overdue,
    String? createdAt,
    bool? dependencies,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null) queryParams['status'] = status;
      if (priority != null) queryParams['priority'] = priority;
      if (projectId != null) queryParams['projectId'] = projectId;
      if (department != null) queryParams['department'] = department;
      if (overdue != null) queryParams['overdue'] = overdue;
      if (createdAt != null) queryParams['createdAt'] = createdAt;
      if (dependencies != null) queryParams['dependencies'] = dependencies;

      final response = await _dio.get(
        '/api/stafftasks/associatedstaffstask/$organizationId',
        queryParameters: queryParams,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get associated staff tasks');
    }
  }

  // Get other pending staff tasks with filters (excluding status)
  static Future<ApiResponse<List<Map<String, dynamic>>>> getOtherPendingStaffTasksWithFilters({
    required String organizationId,
    String? priority,
    String? projectId,
    String? department,
    bool? overdue,
    String? createdAt,
    bool? dependencies,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (priority != null) queryParams['priority'] = priority;
      if (projectId != null) queryParams['projectId'] = projectId;
      if (department != null) queryParams['department'] = department;
      if (overdue != null) queryParams['overdue'] = overdue;
      if (createdAt != null) queryParams['createdAt'] = createdAt;
      if (dependencies != null) queryParams['dependencies'] = dependencies;

      final response = await _dio.get(
        '/api/stafftasks/otherpendingstafftask/$organizationId',
        queryParameters: queryParams,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get other pending staff tasks');
    }
  }
}

class WorkLibraryApiService {
  static final Dio _dio = ApiService.dio;

  // Note: Work library objects have 'workName' field, not 'name'

  // Create a new work library
  static Future<ApiResponse<Map<String, dynamic>>> createWorkLibrary(Map<String, dynamic> body) async {
    try {
      final response = await _dio.post('/api/worklib/creatework', data: body);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to create work library');
    }
  }

  // Update a work library
  static Future<ApiResponse<Map<String, dynamic>>> updateWorkLibrary({
    required String id,
    required Map<String, dynamic> fields,
  }) async {
    try {
      final response = await _dio.put('/api/worklib/update/$id', data: fields);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to update work library');
    }
  }

  // Get a single work library by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleWorkLibrary(String id) async {
    try {
      final response = await _dio.get('/api/worklib/getsinglework/$id');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get work library');
    }
  }

  // Get all work libraries for org
  static Future<ApiResponse<Map<String, dynamic>>> getAllWorkLibraries(String orgId) async {
    try {
      final response = await _dio.get('/api/worklib/getallwork/$orgId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get work libraries');
    }
  }

  // Delete a work library
  static Future<ApiResponse<Map<String, dynamic>>> deleteWorkLibrary({
    required String organizationId,
    required String id,
  }) async {
    try {
      final response = await _dio.delete('/api/worklib/delete/$organizationId/$id');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete work library');
    }
  }
}

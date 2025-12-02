import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class StaffTasksService {
  /// Get all tasks for an organization
  static Future<ApiResponse> getAllTasks({
    required String organizationId,
  }) async {
    print('🚀 StaffTasksService.getAllTasks called');
    print('📋 Organization ID: "$organizationId"');
    
    try {
      final endpoint = '/api/stafftasks/$organizationId/tasks';
      print('🌐 Making GET request to: $endpoint');
      
      final response = await ApiService.dio.get(
        endpoint,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      print('📡 Raw API Response:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Response Data: ${response.data}');
      print('  - Response Headers: ${response.headers}');

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: response.statusCode == 404 
            ? 'Tasks endpoint not found: ${response.data?['message'] ?? 'API endpoint does not exist'}'
            : response.data?['message'] ?? 'Tasks retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      print('💥 Exception in StaffTasksService.getAllTasks: $e');
      
      if (e is DioException) {
        print('📡 DioException Details:');
        print('  - Type: ${e.type}');
        print('  - Status Code: ${e.response?.statusCode}');
        print('  - Response Data: ${e.response?.data}');
        print('  - Error Message: ${e.message}');
        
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

  /// Get pending tasks for staff
  static Future<ApiResponse> getPendingTasks({
    required String organizationId,
  }) async {
    print('🚀 StaffTasksService.getPendingTasks called');
    print('📋 Organization ID: "$organizationId"');
    
    try {
      final endpoint = '/api/stafftasks/otherpendingstafftask/$organizationId';
      print('🌐 Making GET request to: $endpoint');
      
      final response = await ApiService.dio.get(
        endpoint,
        options: Options(
          validateStatus: (status) => status != null && status < 600,
        ),
      );

      print('📡 Raw API Response:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Response Data: ${response.data}');
      print('  - Response Headers: ${response.headers}');

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: response.statusCode == 404 
            ? 'Pending tasks endpoint not found: ${response.data?['message'] ?? 'API endpoint does not exist'}'
            : response.data?['message'] ?? 'Pending tasks retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      print('💥 Exception in StaffTasksService.getPendingTasks: $e');
      
      if (e is DioException) {
        print('📡 DioException Details:');
        print('  - Type: ${e.type}');
        print('  - Status Code: ${e.response?.statusCode}');
        print('  - Response Data: ${e.response?.data}');
        print('  - Error Message: ${e.message}');
        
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
    print('🚀 StaffTasksService.getProjects called');
    print('📋 Organization ID: "$organizationId"');
    
    try {
      final endpoint = '/api/project/getprojects/$organizationId';
      print('🌐 Making GET request to: $endpoint');
      
      final response = await ApiService.dio.get(endpoint);

      print('📡 Projects API Response:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Response Data: ${response.data}');

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Projects retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      print('💥 Exception in getProjects: $e');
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
    print('🚀 StaffTasksService.getStaffUsers called');
    print('📋 Organization ID: "$organizationId"');
    
    try {
      final endpoint = '/api/getusers/$organizationId/staff';
      print('🌐 Making GET request to: $endpoint');
      
      final response = await ApiService.dio.get(endpoint);

      print('📡 Staff Users API Response:');
      print('  - Status Code: ${response.statusCode}');
      print('  - Response Data: ${response.data}');

      return ApiResponse(
        success: response.statusCode! >= 200 && response.statusCode! < 300,
        message: 'Staff users retrieved successfully',
        data: response.data,
        statusCode: response.statusCode!,
      );
    } catch (e) {
      print('💥 Exception in getStaffUsers: $e');
      return ApiResponse(
        success: false,
        message: 'Failed to get staff users: $e',
        statusCode: 0,
      );
    }
  }
}
import 'package:dio/dio.dart';

import 'core/api_service_auth.dart';

class InstallationApiService {
  static final Dio dio = ApiService.dio;

  static String _parseError(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
      return "A network or server error occurred. Please try again.";
    }
    return "Something went wrong. Please try again.";
  }

  static Future<Map<String, dynamic>> fetchAllDetails(String projectId) async {
    try {
      
      final response = await dio.get('/api/installation/$projectId/getalldetail');
      
      return response.data['data'];
    } catch (error) {
      
      throw _parseError(error);
    }
  }

  static Future<Map<String, dynamic>> updateTaskStatus({
    required String projectId,
    required String taskId,
    required String status,
  }) async {
    try {
      
      final response = await dio.put(
        '/api/installation/$projectId/$taskId/status',
        data: {'status': status},
      );
      
      return response.data;
    } catch (error) {
      
      throw _parseError(error);
    }
  }

  static Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      
      final response = await dio.put(
        '/api/installation/deadline/$projectId/$formId',
        data: {'deadLine': deadLine.toIso8601String()},
      );
      
      return response.data;
    } catch (error) {
      
      throw _parseError(error);
    }
  }

  static Future<Map<String, dynamic>> markCompleted(String projectId) async {
    try {
      
      final response = await dio.put('/api/installation/completionstatus/$projectId');
      
      return response.data;
    } catch (error) {
      
      throw _parseError(error);
    }
  }
}

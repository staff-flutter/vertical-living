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
      print('[InstallationAPI] Calling fetchAllDetails for project: $projectId');
      final response = await dio.get('/api/installation/$projectId/getalldetail');
      print('[InstallationAPI] fetchAllDetails SUCCESS: ${response.data}');
      return response.data['data'];
    } catch (error) {
      print('[InstallationAPI] fetchAllDetails ERROR: $error');
      throw _parseError(error);
    }
  }

  static Future<Map<String, dynamic>> updateTaskStatus({
    required String projectId,
    required String taskId,
    required String status,
  }) async {
    try {
      print('[InstallationAPI] Calling updateTaskStatus - Project: $projectId, Task: $taskId, Status: $status');
      final response = await dio.put(
        '/api/installation/$projectId/$taskId/status',
        data: {'status': status},
      );
      print('[InstallationAPI] updateTaskStatus SUCCESS: ${response.data}');
      return response.data;
    } catch (error) {
      print('[InstallationAPI] updateTaskStatus ERROR: $error');
      throw _parseError(error);
    }
  }

  static Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      print('[InstallationAPI] Calling updateDeadline - Project: $projectId, Form: $formId, Deadline: ${deadLine.toIso8601String()}');
      final response = await dio.put(
        '/api/installation/deadline/$projectId/$formId',
        data: {'deadLine': deadLine.toIso8601String()},
      );
      print('[InstallationAPI] updateDeadline SUCCESS: ${response.data}');
      return response.data;
    } catch (error) {
      print('[InstallationAPI] updateDeadline ERROR: $error');
      throw _parseError(error);
    }
  }

  static Future<Map<String, dynamic>> markCompleted(String projectId) async {
    try {
      print('[InstallationAPI] Calling markCompleted for project: $projectId');
      final response = await dio.put('/api/installation/completionstatus/$projectId');
      print('[InstallationAPI] markCompleted SUCCESS: ${response.data}');
      return response.data;
    } catch (error) {
      print('[InstallationAPI] markCompleted ERROR: $error');
      throw _parseError(error);
    }
  }
}

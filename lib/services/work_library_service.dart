import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class WorkLibraryService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      if (e.response?.data is Map<String, dynamic>) {
        return e.response!.data;
      }
      return {'ok': false, 'message': e.response?.data?.toString() ?? 'An unknown error occurred'};
    }
    return {'ok': false, 'message': e.toString()};
  }

  // Get all work libraries
  static Future<Map<String, dynamic>> getAllWork(String orgId) async {
    try {
      final response = await _dio.get('/api/worklib/getallwork/$orgId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get single work library
  static Future<Map<String, dynamic>> getSingleWork(String id) async {
    try {
      final response = await _dio.get('/api/worklib/getsinglework/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Create work library
  static Future<Map<String, dynamic>> createWork({
    required String workName,
    required String organizationId,
    String? description,
    List<String>? tags,
    List<Map<String, dynamic>>? tasks,
  }) async {
    try {
      final response = await _dio.post('/api/worklib/creatework', data: {
        'workName': workName,
        'organizationId': organizationId,
        if (description != null) 'description': description,
        if (tags != null) 'tags': tags,
        if (tasks != null) 'tasks': tasks,
      });
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update work library
  static Future<Map<String, dynamic>> updateWork(
    String id, {
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await _dio.put('/api/worklib/update/$id', data: payload);
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Delete work library
  static Future<Map<String, dynamic>> deleteWork(String organizationId, String id) async {
    try {
      final response = await _dio.delete('/api/worklib/delete/$organizationId/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}

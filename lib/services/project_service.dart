
import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ProjectService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      return e.response?.data ?? {'ok': false, 'message': 'An unknown error occurred'};
    }
    return {'ok': false, 'message': e.toString()};
  }

  static Future<Map<String, dynamic>> getProjects({required String organizationId}) async {
    try {
      ApiService apiService = ApiService();
      final response = await apiService.getProjects(organizationId);
      // Convert ApiResponse to Map format
      if (response.success && response.data != null) {
        return {
          'ok': true,
          'data': response.data,
        };
      } else {
        return {
          'ok': false,
          'message': response.message ?? 'Failed to load projects',
        };
      }
    } catch (e) {
      return _handleError(e);
    }
  }
}

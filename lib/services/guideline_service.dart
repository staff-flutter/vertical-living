import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class GuidelineService {
  static final Dio _dio = ApiService.dio;

  static Future<ApiResponse> getGuidelines(String organizationId, String stageName) async {
    try {
      final response = await _dio.get('/api/guideline/$organizationId/$stageName');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch guidelines');
    }
  }

  static Future<ApiResponse> createOrUpdateGuideline(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/api/guideline', data: data);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to create or update guideline');
    }
  }

  static Future<ApiResponse> deleteGuideline(Map<String, dynamic> data) async {
    try {
      final response = await _dio.delete('/api/guideline/delete', data: data);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete guideline');
    }
  }

  static Future<ApiResponse> toggleGuidelinePreference(String organizationId, bool isGuideRequired) async {
    try {
      final response = await _dio.patch(
        '/api/guideline/preference/$organizationId',
        data: {'isGuideRequired': isGuideRequired},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to toggle preference');
    }
  }
}

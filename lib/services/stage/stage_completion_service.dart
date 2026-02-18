import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class StageCompletionService {
  static Dio get _dio => ApiService.dio;

  /// Reset requirement form (first stage - no dependencies)
  static Future<ApiResponse<Map<String, dynamic>>> resetRequirementFormOnly({
    required String projectId,
  }) async {
    try {
      
      final resetResponse = await _dio.put(
        '/api/stage1/requirementform/$projectId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (resetResponse.statusCode == 500) {
        
        // Try deleting requirement form data instead
        final deleteResponse = await _dio.delete(
          '/api/requirementform/deleterequirementform/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        
        return ApiResponse.fromJson(deleteResponse.data, deleteResponse.statusCode!);
      }
      
      return ApiResponse.fromJson(resetResponse.data, resetResponse.statusCode!);
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to reset requirement form',
      );
    }
  }

  /// Complete requirement form first, then reset site measurement
  static Future<ApiResponse<Map<String, dynamic>>> completeAndResetSiteMeasurement({
    required String projectId,
  }) async {
    try {
      // First complete requirement form stage
      
      final completeReqResponse = await _dio.put(
        '/api/sitemeasurement/completionstatus/$projectId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      // Then complete site measurement stage
      
      final completeSiteResponse = await _dio.put(
        '/api/sitemeasurement/completionstatus/$projectId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      // Finally reset site measurement
      
      final resetResponse = await _dio.put('/api/stage2/sitemeasurement/$projectId');
      
      return ApiResponse.fromJson(resetResponse.data, resetResponse.statusCode!);
      
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to complete and reset',
      );
    }
  }
}
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class StageCompletionService {
  static Dio get _dio => ApiService.dio;

  /// Reset requirement form (first stage - no dependencies)
  static Future<ApiResponse<Map<String, dynamic>>> resetRequirementFormOnly({
    required String projectId,
  }) async {
    try {
      print('🔄 Resetting Requirement Form (Stage 1): $projectId');
      final resetResponse = await _dio.put(
        '/api/stage1/requirementform/$projectId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );
      print('✅ Reset Response: ${resetResponse.statusCode} - ${resetResponse.data}');
      
      if (resetResponse.statusCode == 500) {
        print('⚠️ Server error - trying alternative approach');
        // Try deleting requirement form data instead
        final deleteResponse = await _dio.delete(
          '/api/requirementform/deleterequirementform/$projectId',
          options: Options(validateStatus: (status) => status != null && status < 500),
        );
        print('✅ Delete Response: ${deleteResponse.statusCode} - ${deleteResponse.data}');
        return ApiResponse.fromJson(deleteResponse.data, deleteResponse.statusCode!);
      }
      
      return ApiResponse.fromJson(resetResponse.data, resetResponse.statusCode!);
    } on DioException catch (e) {
      print('❌ Reset Requirement Form Error: ${e.response?.statusCode}');
      print('❌ Error Data: ${e.response?.data}');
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
      print('✅ Completing Requirement Form Stage first: $projectId');
      final completeReqResponse = await _dio.put(
        '/api/sitemeasurement/completionstatus/$projectId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );
      print('✅ Complete Req Stage Response: ${completeReqResponse.statusCode} - ${completeReqResponse.data}');
      
      // Then complete site measurement stage
      print('✅ Completing Site Measurement Stage: $projectId');
      final completeSiteResponse = await _dio.put(
        '/api/sitemeasurement/completionstatus/$projectId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );
      print('✅ Complete Site Stage Response: ${completeSiteResponse.statusCode} - ${completeSiteResponse.data}');
      
      // Finally reset site measurement
      print('🔄 Now resetting Site Measurement: $projectId');
      final resetResponse = await _dio.put('/api/stage2/sitemeasurement/$projectId');
      print('✅ Reset Response: ${resetResponse.statusCode} - ${resetResponse.data}');
      return ApiResponse.fromJson(resetResponse.data, resetResponse.statusCode!);
      
    } on DioException catch (e) {
      print('❌ Complete and Reset Error: ${e.response?.statusCode}');
      print('❌ Error Data: ${e.response?.data}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to complete and reset',
      );
    }
  }
}
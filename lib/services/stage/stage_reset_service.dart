import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';


class StageResetService {
  static Dio get _dio => ApiService.dio;

  /// PUT: Reset Requirement Form stage
  static Future<ApiResponse<Map<String, dynamic>>> resetRequirementForm({
    required String projectId,
  }) async {
    try {
      print('🔄 Resetting Requirement Form for project: $projectId');
      final response = await _dio.put('/api/stage1/requirementform/$projectId');
      print('✅ Reset Response: ${response.statusCode} - ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Reset Requirement Form Error: ${e.response?.statusCode}');
      print('❌ Error Data: ${e.response?.data}');
      print('❌ Error Message: ${e.message}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to reset requirement form',
      );
    }
  }

  /// PUT: Reset Site Measurement stage
  static Future<ApiResponse<Map<String, dynamic>>> resetSiteMeasurement({
    required String projectId,
  }) async {
    try {
      print('🔄 Resetting Site Measurement for project: $projectId');
      final response = await _dio.put('/api/stage2/sitemeasurement/$projectId');
      print('✅ Reset Response: ${response.statusCode} - ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Reset Site Measurement Error: ${e.response?.statusCode}');
      print('❌ Error Data: ${e.response?.data}');
      print('❌ Error Message: ${e.message}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to reset site measurement',
      );
    }
  }

  /// PUT: Reset Sample Design stage
  static Future<ApiResponse<Map<String, dynamic>>> resetSampleDesign({
    required String projectId,
  }) async {
    try {
      print('🔄 Resetting Sample Design for project: $projectId');
      final response = await _dio.put('/api/stage3/sampledesign/$projectId');
      print('✅ Reset Response: ${response.statusCode} - ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Reset Sample Design Error: ${e.response?.statusCode}');
      print('❌ Error Data: ${e.response?.data}');
      print('❌ Error Message: ${e.message}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to reset sample design',
      );
    }
  }

  /// PUT: Reset Technical Consultation stage
  static Future<ApiResponse<Map<String, dynamic>>> resetTechnicalConsultation({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put('/api/stage4/technicalconsultation/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to reset technical consultation',
      );
    }
  }

  /// PUT: Reset Payment Confirmation stage
  static Future<ApiResponse<Map<String, dynamic>>> resetPaymentConfirmation({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put('/api/stage7/paymentconfirmation/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to reset payment confirmation',
      );
    }
  }

  /// PUT: Reset Ordering Material stage
  static Future<ApiResponse<Map<String, dynamic>>> resetOrderingMaterial({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put('/api/stage8/orderingmaterial/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to reset ordering material',
      );
    }
  }

  /// PUT: Reset Material Arrival Check stage
  static Future<ApiResponse<Map<String, dynamic>>> resetMaterialArrivalCheck({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put('/api/stage9/materialarrivalcheck/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to reset material arrival check',
      );
    }
  }
}
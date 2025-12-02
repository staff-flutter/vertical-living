import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class PaymentConfirmationService {
  static Dio get _dio => ApiService.dio;

  static Future<ApiResponse<Map<String, dynamic>>> getPaymentConfirmation(String projectId) async {
    try {
      print('💰 Getting payment confirmation for project: $projectId');
      final response = await _dio.get('/api/paymentconfirmation/getpaymentconfirmation/$projectId');
      print('💰 Response: ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Payment confirmation error: ${e.response?.data}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to get payment confirmation',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> markCompleted(String projectId) async {
    try {
      print('✅ Marking payment confirmation complete for project: $projectId');
      final response = await _dio.put('/api/paymentconfirmation/completionstatus/$projectId');
      print('✅ Response: ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Mark complete error: ${e.response?.data}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to mark as completed',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {
      print('📅 Updating payment deadline:');
      print('📅 Project ID: $projectId');
      print('📅 Form ID: $formId');
      print('📅 Deadline: ${deadline.toIso8601String()}');
      
      final response = await _dio.put(
        '/api/paymentconfirmation/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );
      
      print('📅 Response: ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Update deadline error: ${e.response?.data}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to update deadline',
      );
    }
  }
}
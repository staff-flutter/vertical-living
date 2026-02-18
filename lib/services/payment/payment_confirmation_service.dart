import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class PaymentConfirmationService {
  static Dio get _dio => ApiService.dio;

  static Future<ApiResponse<Map<String, dynamic>>> getPaymentConfirmation(String projectId) async {
    try {
      
      final response = await _dio.get('/api/paymentconfirmation/getpaymentconfirmation/$projectId');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to get payment confirmation',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> markCompleted(String projectId) async {
    try {
      
      final response = await _dio.put('/api/paymentconfirmation/completionstatus/$projectId');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      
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

      final response = await _dio.put(
        '/api/paymentconfirmation/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to update deadline',
      );
    }
  }
}
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class ModularUnitsApiService {
  static Dio get _dio => ApiService.dio;

  static Future<ApiResponse<Map<String, dynamic>>> addUnit({
    required String projectId,
    required Map<String, dynamic> product,
    required int quantity,
    required num singleUnitCost,
  }) async {
    try {
      final response = await _dio.post(
        '/api/selectedmodularunitsnew/$projectId/add',
        data: {
          'product': product,
          'quantity': quantity,
          'singleUnitCost': singleUnitCost,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to add unit',
      );
    }
  }

  static Future<ApiResponse<List<dynamic>>> getUnits(String projectId) async {
    try {
      final response = await _dio.get('/api/selectedmodularunitsnew/get/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get units',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> deleteUnit({
    required String projectId,
    required String unitId,
  }) async {
    try {
      final response = await _dio.delete('/api/selectedmodularunitsnew/delete/$projectId/$unitId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete unit',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> generatePdf(String projectId) async {
    try {
      final response = await _dio.post('/api/selectedmodularunitsnew/$projectId/pdfgenerate');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to generate PDF',
      );
    }
  }
}

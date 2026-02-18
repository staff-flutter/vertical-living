import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class SalesOrderSectionApiService {
  static final Dio _dio = ApiService.dio;

  static Future<ApiResponse> getAllSalesOrders(Map<String, dynamic> query) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/salesorder/getallorder',
        queryParameters: query,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch sales orders');
    }
  }

  static Future<ApiResponse> createSalesOrder(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/salesorder/createorder',
        data: data,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to create sales order');
    }
  }

  static Future<ApiResponse> deleteSalesOrder(String id) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/salesorder/deleteorder/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete sales order');
    }
  }

  static Future<ApiResponse> getSingleSalesOrder(String id) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/salesorder/getsingleorder/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch sales order');
    }
  }
}

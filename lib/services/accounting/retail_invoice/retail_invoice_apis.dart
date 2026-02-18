import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class RetailInvoiceSectionApiService {
  static final Dio _dio = ApiService.dio;

  static Future<ApiResponse> getAllRetailInvoices(Map<String, dynamic> query) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/retailinvoice/getallinvoice',
        queryParameters: query,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch retail invoices');
    }
  }

  static Future<ApiResponse> createRetailInvoice(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/retailinvoice/createinvocie',
        data: data,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to create retail invoice');
    }
  }

  static Future<ApiResponse> deleteRetailInvoice(String id) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/retailinvoice/deleteinvoice/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete retail invoice');
    }
  }

  static Future<ApiResponse> getSingleRetailInvoice(String id) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/retailinvoice/getsingleinvoice/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch retail invoice');
    }
  }

  static Future<ApiResponse> updateRetailInvoice(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        '/api/department/accounting/retailinvoice/updateinvoice/$id',
        data: data,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to update retail invoice');
    }
  }
}

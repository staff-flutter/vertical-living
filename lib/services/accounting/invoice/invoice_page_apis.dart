import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class InvoiceSectionApiService {
  static final Dio _dio = ApiService.dio;

  static Future<ApiResponse> getAllInvoices(Map<String, dynamic> query) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/invoice/getallinvoice',
        queryParameters: query,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch invoices');
    }
  }

  static Future<ApiResponse> createInvoice(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/invoice/createinvoice',
        data: data,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to create invoice');
    }
  }

  static Future<ApiResponse> deleteInvoice(String id) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/invoice/deleteinvoice/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete invoice');
    }
  }

  static Future<ApiResponse> getSingleInvoice(String id) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/invoice/getsingleinvoice/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to fetch invoice');
    }
  }

  static Future<ApiResponse> updateInvoice(String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(
        '/api/department/accounting/invoice/updateinvoice/$id',
        data: data,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to update invoice');
    }
  }
}

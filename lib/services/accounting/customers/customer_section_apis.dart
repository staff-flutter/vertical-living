import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class CustomerSectionApiService {
  static final Dio _dio = ApiService.dio;

  static Future<ApiResponse> getAllCustomers(Map<String, dynamic> query) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/customer/getallcustomer',
        queryParameters: query,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  static Future<ApiResponse> createCustomer(FormData formData) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/customer/createcustomer',
        data: formData,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  static Future<ApiResponse> updateCustomer(
    String id,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.put(
        '/api/department/accounting/customer/updatecustomer/$id',
        data: data,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  static Future<ApiResponse> updateCustomerDocument(
    String id,
    FormData formData,
  ) async {
    try {
      final response = await _dio.put(
        '/api/department/accounting/customer/updatecustomer/$id/document',
        data: formData,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  static Future<ApiResponse> deleteCustomer(String id) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/customer/deletecustomer/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  static Future<ApiResponse> getSingleCustomer(String id) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/customer/singlecustomer/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  static Future<ApiResponse> getAllCustomerNames(String organizationId) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/customer/getallcustomername/$organizationId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }
}

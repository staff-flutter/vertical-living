import 'package:dio/dio.dart';
import 'api_service_auth.dart';

class ShopLibraryService {
  static Dio get _dio => ApiService.dio;

  /// POST: Create a new shop library entry
  static Future<ApiResponse<Map<String, dynamic>>> createShop({
    required String organizationId,
    required String shopName,
    required String address,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final response = await _dio.post(
        '/api/shoplibdetails/$organizationId/create',
        data: {
          'shopName': shopName,
          'address': address,
          'contactPerson': contactPerson,
          'phoneNumber': phoneNumber,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create shop',
      );
    }
  }

  /// PUT: Update an existing shop library entry
  static Future<ApiResponse<Map<String, dynamic>>> updateShop({
    required String shopId,
    required String shopName,
    required String address,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final response = await _dio.put(
        '/api/shoplibdetails/$shopId/update',
        data: {
          'shopName': shopName,
          'address': address,
          'contactPerson': contactPerson,
          'phoneNumber': phoneNumber,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to update shop',
      );
    }
  }

  /// GET: Get all shop library details for an organization
  static Future<ApiResponse<Map<String, dynamic>>> getShops({
    required String organizationId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/shoplibdetails/$organizationId/get',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to get shops',
      );
    }
  }

  /// DELETE: Delete a specific shop library entry
  static Future<ApiResponse<Map<String, dynamic>>> deleteShop({
    required String shopId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/shoplibdetails/$shopId/delete',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete shop',
      );
    }
  }
}
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class PurchaseOrderService {
  static final Dio _dio = ApiService.dio;

  // ===================== PURCHASE ORDER APIS =====================

  /// GET: Get all purchases with filters and pagination
  static Future<ApiResponse<Map<String, dynamic>>> getAllPurchases({
    required String organizationId,
    String? vendorId,
    int? page,
    int? limit,
    String? date,
    String? search,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        if (vendorId != null) 'vendorId': vendorId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
        if (date != null) 'date': date,
        if (search != null) 'search': search,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
      };

      final response = await _dio.get(
        '/api/department/accounting/purchase/getallpurchase',
        queryParameters: queryParams,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Purchases retrieved successfully',
          data: {
            'purchases': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve purchases',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve purchases',
      );
    }
  }

  /// POST: Create new purchase order
  static Future<ApiResponse<Map<String, dynamic>>> createPurchase({
    required String vendorId,
    required String organizationId,
    required String vendorName,
    required String deliveryAddress,
    required DateTime purchaseDate,
    DateTime? deliveryDate,
    required List<Map<String, dynamic>> items,
    double? totalAmount,
    double? discountPercentage,
    double? taxPercentage,
    String? notes,
  }) async {
    try {
      final body = {
        'vendorId': vendorId,
        'organizationId': organizationId,
        'vendorName': vendorName,
        'deliveryAddress': deliveryAddress,
        'purchaseDate': purchaseDate.toIso8601String(),
        'items': items,
        if (deliveryDate != null) 'deliveryDate': deliveryDate.toIso8601String(),
        if (totalAmount != null) 'totalAmount': totalAmount,
        if (discountPercentage != null) 'discountPercentage': discountPercentage,
        if (taxPercentage != null) 'taxPercentage': taxPercentage,
        if (notes != null) 'notes': notes,
      };

      final response = await _dio.post(
        '/api/department/accounting/purchase/createpurchase',
        data: body,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Purchase created successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create purchase',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create purchase',
      );
    }
  }

  /// GET: Get single purchase by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSinglePurchase({required String id}) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/purchase/getsinglepurchase/$id',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'purchase retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve purchase',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve purchase',
      );
    }
  }

  /// DELETE: Delete purchase by ID
  static Future<ApiResponse<Map<String, dynamic>>> deletePurchase({required String id}) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/purchase/deletepurchase/$id',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'purchase deleted successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete purchase',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete purchase',
      );
    }
  }
}
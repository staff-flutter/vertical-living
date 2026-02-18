import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';

class SalesOrderService {
  static final Dio _dio = ApiService.dio;

  // ===================== SALES ORDER APIS =====================

  /// GET: Get all sales orders with filters
  static Future<ApiResponse<Map<String, dynamic>>> getAllOrders({
    required String organizationId,
    String? customerId,
    int page = 1,
    int limit = 10,
    String? search,
    String? sortBy,
    String? sortOrder,
    String? createdFromDate,
    String? createdToDate,
    String? fromSalesOrderDate,
    String? toSalesOrderDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
        if (customerId != null) 'customerId': customerId,
        if (search != null && search.isNotEmpty) 'search': search,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
        if (createdFromDate != null) 'createdFromDate': createdFromDate,
        if (createdToDate != null) 'createdToDate': createdToDate,
        if (fromSalesOrderDate != null) 'fromSalesOrderDate': fromSalesOrderDate,
        if (toSalesOrderDate != null) 'toSalesOrderDate': toSalesOrderDate,
      };

      final response = await _dio.get(
        '/api/department/accounting/salesorder/getallorder',
        queryParameters: queryParams,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Sales orders retrieved successfully',
          data: {
            'orders': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve sales orders',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve sales orders',
      );
    }
  }

  /// POST: Create new sales order
  static Future<ApiResponse<Map<String, dynamic>>> createOrder({
    required String organizationId,
    required String customerName,
    String? customerId,
    String? salesPerson,
    String? subject,
    required String salesOrderDate,
    String? expectedShipmentDate,
    required List<Map<String, dynamic>> items,
    double? discountPercentage,
    double? taxPercentage,
    String? customerNotes,
    String? termsAndConditions,
  }) async {
    try {
      final body = {
        'organizationId': organizationId,
        'customerName': customerName,
        'salesOrderDate': salesOrderDate,
        'items': items,
        if (customerId != null) 'customerId': customerId,
        if (salesPerson != null) 'salesPerson': salesPerson,
        if (subject != null) 'subject': subject,
        if (expectedShipmentDate != null) 'expectedShipmentDate': expectedShipmentDate,
        if (discountPercentage != null) 'discountPercentage': discountPercentage,
        if (taxPercentage != null) 'taxPercentage': taxPercentage,
        if (customerNotes != null) 'customerNotes': customerNotes,
        if (termsAndConditions != null) 'termsAndConditions': termsAndConditions,
      };

      final response = await _dio.post(
        '/api/department/accounting/salesorder/createorder',
        data: body,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Sales order created successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create sales order',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create sales order',
      );
    }
  }

  /// GET: Get single sales order by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleOrder({required String id}) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/salesorder/getsingleorder/$id',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Sales order retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve sales order',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve sales order',
      );
    }
  }

  /// DELETE: Delete sales order
  static Future<ApiResponse<Map<String, dynamic>>> deleteOrder({required String id}) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/salesorder/deleteorder/$id',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Sales order deleted successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete sales order',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete sales order',
      );
    }
  }
}
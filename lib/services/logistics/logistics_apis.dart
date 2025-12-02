import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class LogisticsApiService {
  static final Dio _dio = ApiService.dio;

  // Create a shipment
  static Future<ApiResponse<Map<String, dynamic>>> createShipment({
    required String projectId,
    required String organizationId,
    required String projectName,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/logistics/shipment/create/$projectId/$organizationId/$projectName',
        data: body,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to create shipment');
    }
  }

  // Update a shipment
  static Future<ApiResponse<Map<String, dynamic>>> updateShipment({
    required String projectId,
    required String organizationId,
    required String shipmentId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.put(
        '/api/department/logistics/shipment/update/$projectId/$organizationId/$shipmentId',
        data: body,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to update shipment');
    }
  }

  // Delete a shipment
  static Future<ApiResponse<Map<String, dynamic>>> deleteShipment({
    required String organizationId,
    required String shipmentId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/department/logistics/shipment/delete/$organizationId/$shipmentId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete shipment');
    }
  }

  // Get all shipments (with optional filters)
  static Future<ApiResponse<List<Map<String, dynamic>>>> getShipments({
    String? organizationId,
    String? status,
    String? scheduledDate,
    String? projectId,
  }) async {
    try {
      Map<String, dynamic> query = {};
      if (organizationId != null) query['organizationId'] = organizationId;
      if (status != null) query['status'] = status;
      if (scheduledDate != null) query['scheduledDate'] = scheduledDate;
      if (projectId != null) query['projectId'] = projectId;

      final response = await _dio.get(
        '/api/department/logistics/shipment/getshipment',
        queryParameters: query,
      );

      final json = response.data as Map<String, dynamic>;
      final list = (json['data'] as List<dynamic>? ?? [])
          .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map))
          .toList();

      return ApiResponse<List<Map<String, dynamic>>>(
        success: json['ok'] == true,
        statusCode: response.statusCode ?? 200,
        message: json['message']?.toString() ?? '',
        data: list,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get shipments',
        data: null,
      );
    }
  }


  // Get shipment by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleShipment(String shipmentId) async {
    try {
      final response = await _dio.get(
        '/api/department/logistics/shipment/getsingle/$shipmentId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get single shipment');
    }
  }

  // Sync logistics to accounting
  static Future<ApiResponse<Map<String, dynamic>>> syncAccounting({
    required String organizationId,
    required String projectId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/logistics/syncaccounting/$organizationId/$projectId',
        data: body,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to sync to accounting');
    }
  }
}


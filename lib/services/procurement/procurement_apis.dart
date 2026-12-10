import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class ProcurementApiService {
  static final Dio _dio = ApiService.dio;

  // Update shop details
  static Future<ApiResponse<Map<String, dynamic>>> updateShop({
    required String procurementId,
    required Map<String, dynamic>
    body, // { shopName?, address?, contactPerson?, phoneNumber?, upiId? }
  }) async {
    try {
      final res = await _dio.put(
        '/api/department/procurement/updateshop/$procurementId',
        data: body,
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to update shop details',
        data: {},
      );
    }
  }

  // Update delivery location
  static Future<ApiResponse<Map<String, dynamic>>> updateDelivery({
    required String procurementId,
    required Map<String, dynamic>
    body, // { siteName?, address?, siteSupervisor?, phoneNumber? }
  }) async {
    try {
      final res = await _dio.put(
        '/api/department/procurement/updatedelivery/$procurementId',
        data: body,
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to update delivery location',
        data: {},
      );
    }
  }

  // Update total cost
  static Future<ApiResponse<Map<String, dynamic>>> updateTotalCost({
    required String procurementId,
    required num totalCost,
  }) async {
    try {
      final res = await _dio.put(
        '/api/department/procurement/updatetotalcost/$procurementId',
        data: {'totalCost': totalCost},
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to update total cost',
        data: {},
      );
    }
  }

  // Delete procurement
  static Future<ApiResponse<Map<String, dynamic>>> deleteProcurement({
    required String procurementId,
  }) async {
    try {
      final res = await _dio.delete(
        '/api/department/procurement/deleteprocurement/$procurementId',
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete procurement',
        data: {},
      );
    }
  }

  // Get all procurements
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllProcurements({
    String? projectId,
    String? organizationId,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (projectId != null) query['projectId'] = projectId;
      if (organizationId != null) query['organizationId'] = organizationId;

      final res = await _dio.get(
        '/api/department/procurement/getprocurementall',
        queryParameters: query,
      );

      final json = res.data as Map<String, dynamic>;

      print("FULL RESPONSE:");
      print(json);

      final dynamic data = json['data'];

      List<Map<String, dynamic>> list = [];

      if (data is List) {
        list = data
            .map<Map<String, dynamic>>(
              (e) => Map<String, dynamic>.from(e as Map),
            )
            .toList();
      } else if (data is Map<String, dynamic>) {
        final nested =
            data['procurements'] ?? data['items'] ?? data['records'] ?? [];

        if (nested is List) {
          list = nested
              .map<Map<String, dynamic>>(
                (e) => Map<String, dynamic>.from(e as Map),
              )
              .toList();
        }
      }

      print("FINAL LIST:");
      print(list);

      return ApiResponse<List<Map<String, dynamic>>>(
        success: json['ok'] == true,
        statusCode: res.statusCode ?? 200,
        message: json['message']?.toString() ?? '',
        data: list,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get procurements',
        data: [],
      );
    }
  }

  // Get single procurement
  static Future<ApiResponse<Map<String, dynamic>>> getSingleProcurement(
    String id,
  ) async {
    try {
      final res = await _dio.get(
        '/api/department/procurement/getprocurementsingle/$id',
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get procurement',
        data: {},
      );
    }
  }

  // Generate PDF
  static Future<ApiResponse<Map<String, dynamic>>> generatePdf(
    String procurementId,
  ) async {
    try {
      final res = await _dio.patch(
        '/api/department/procurement/generatepdf/$procurementId',
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to generate PDF',
        data: {},
      );
    }
  }

  // Delete PDF
  // in procurement_apis.dart
  static Future<ApiResponse<Map<String, dynamic>>> deletePdf({
    required String procurementId,
    required String pdfId,
  }) async {
    try {
      final res = await _dio.delete(
        '/api/department/procurement/deletepdf/$procurementId/$pdfId',
      );

      // Normalize into a Map<String, dynamic>
      final raw = res.data;
      Map<String, dynamic> json;
      if (raw is Map<String, dynamic>) {
        json = raw;
      } else {
        json = {
          'ok': true,
          'message': raw?.toString() ?? 'PDF deleted successfully',
          'data': null,
        };
      }

      return ApiResponse<Map<String, dynamic>>(
        success: json['ok'] == true,
        statusCode: res.statusCode ?? 200,
        message: json['message']?.toString() ?? '',
        data: json['data'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(json['data'])
            : <String, dynamic>{},
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete PDF',
        data: {},
      );
    }
  }

  // Sync to Logistics
  static Future<ApiResponse<Map<String, dynamic>>> syncToLogistics(
    String procurementId,
  ) async {
    try {
      final res = await _dio.post(
        '/api/department/procurement/synclogistics/$procurementId',
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to sync to logistics',
        data: {},
      );
    }
  }

  // Sync to Accounting
  static Future<ApiResponse<Map<String, dynamic>>> syncToAccounting({
    required String organizationId,
    required String projectId,
    required num totalCost,
    String? upiId,
  }) async {
    try {
      final res = await _dio.post(
        '/api/department/procurement/syncaccounting/$organizationId/$projectId',
        data: {'totalCost': totalCost, 'upiId': upiId},
      );
      return ApiResponse.fromJson(res.data, res.statusCode ?? 0);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to sync to accounting',
        data: {},
      );
    }
  }
}

import 'package:dio/dio.dart';
import 'dart:io';
import '../core/api_service_auth.dart';

class BillPdfService {
  static final Dio _dio = ApiService.dio;

  // ===================== TEMPLATE APIS =====================

  /// GET: Get all bill PDF templates
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllTemplates({
    required String organizationId,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/billpdf/template/all',
        queryParameters: {
          'organizationId': organizationId,
          'page': page,
          'limit': limit,
        },
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final List data = response.data['data'] ?? [];
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Templates retrieved successfully',
          data: List<Map<String, dynamic>>.from(data),
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: 'Failed to load templates',
      );
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// GET: Get single template
  static Future<ApiResponse<Map<String, dynamic>>> getSingleTemplate(
    String id,
    String orgId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/billpdf/template/$id/$orgId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Template retrieved',
          data: response.data['data'] ?? {},
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: 'Failed to load template',
      );
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  // ===================== BILL RECORD APIS =====================

  /// GET: Get all Bills
  static Future<ApiResponse<Map<String, dynamic>>> getAllBills({
    required String organizationId,
    int page = 1,
    int limit = 12,
    String? sortBy,
    String? sortOrder,
    String? search,
    String? createdFromDate,
    String? createdToDate,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'limit': limit,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
        if (search != null) 'search': search,
        if (createdFromDate != null) 'createdFromDate': createdFromDate,
        if (createdToDate != null) 'createdToDate': createdToDate,
      };

      final response = await _dio.get(
        '/api/department/accounting/billpdf/billall/$organizationId',
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Bills retrieved',
          data: {
            'bills': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: 'Failed to load bills',
      );
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// GET: Get Single Bill
  static Future<ApiResponse<Map<String, dynamic>>> getSingleBill(
    String id,
  ) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/billpdf/bill/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Bill retrieved',
          data: response.data['data'] ?? {},
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: 'Failed to load bill',
      );
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// POST: Create Bill Record
  static Future<ApiResponse<dynamic>> createBill({
    required String templateId,
    required String organizationId,
    String? projectId,
    required String customerName,
    // Add other fields as per your "layout" requirements or form data
  }) async {
    try {
      final body = {
        'templateId': templateId,
        'organizationId': organizationId,
        'customerName': customerName,
        if (projectId != null) 'projectId': projectId,
        // Add layout data mapping here if the API expects dynamic values
        // to populate the template placeholders
      };

      final response = await _dio.post(
        '/api/department/accounting/billpdf/bill/create',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Bill created successfully',
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create bill',
      );
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// DELETE: Delete Bill
  static Future<ApiResponse<dynamic>> deleteBill(
    String id,
    String organizationId,
  ) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/billpdf/bill/delete/$id/$organizationId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Bill deleted successfully',
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: 'Failed to delete bill',
      );
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }
}

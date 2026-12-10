import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as _dio;

import '../core/api_service_auth.dart';

class AccountsService {
  static final Dio _dio = ApiService.dio;

  // ===================== ACCOUNTING RECORDS APIS =====================

  /// GET: Fetch all accounting records with pagination and filters
  /// GET: Fetch all accounting records with pagination and filters
  static Future<ApiResponse<Map<String, dynamic>>> getAllRecords({
    required String organizationId,
    int? page,
    int? limit,
    String? search,
    String? status,
    String? type,
    int? minAmount, // Added
    int? maxAmount, // Added
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        'page': page ?? 1,
        'limit': limit ?? 20,
        if (search != null && search.isNotEmpty) 'search': search,
        if (status != null) 'status': status,
        if (type != null) 'type': type,
        'minAmount': minAmount ?? 0, // Added
        'maxAmount': maxAmount ?? 1000000, // Added
      };

      final response = await _dio.get(
        '/api/department/accounting/getaccountingall',
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Records fetched successfully',
          data: {
            'records': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }
      // ... existing error handling ...
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch records',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch records',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getSingleRecord({
    required String id,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/single/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Record fetched successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch record details',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch record details',
      );
    }
  }

  // ===================== VENDOR APIS =====================

  /// GET: Fetch all vendors with pagination and filters
  static Future<ApiResponse<Map<String, dynamic>>> getAllVendors({
    required String organizationId,
    int? page,
    int? limit,
    String? search,
    String? sortBy,
    String? sortOrder,
    String? fromCreatedAt,
    String? toCreatedAt,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
        if (search != null) 'search': search,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
      };

      final response = await _dio.get(
        '/api/department/accounting/vendor/getallvendor',
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'vendors fetched successfully',
          data: {
            'vendors': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch vendors',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch vendors',
      );
    }
  }

  /// POST: Create new vendor with document uploads
  static Future<ApiResponse<Map<String, dynamic>>> createVendor({
    required String name,
    required String companyName,
    required String contactNo,
    required String email,
    required String address,
    List<File>? files,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final formData = FormData();

      // Add all fields from additionalData (which contains the correct format)
      if (additionalData != null) {
        additionalData.forEach((key, value) {
          formData.fields.add(MapEntry(key, value.toString()));
        });
      }

      // Only add these if they're not empty (for backward compatibility)
      if (name.isNotEmpty) formData.fields.add(MapEntry('name', name));
      if (companyName.isNotEmpty)
        formData.fields.add(MapEntry('companyName', companyName));
      if (contactNo.isNotEmpty)
        formData.fields.add(MapEntry('contactNo', contactNo));
      if (email.isNotEmpty) formData.fields.add(MapEntry('email', email));
      if (address.isNotEmpty) formData.fields.add(MapEntry('address', address));

      if (files != null) {
        for (var file in files) {
          formData.files.add(
            MapEntry(
              'files[]',
              await MultipartFile.fromFile(
                file.path,
                filename: file.path.split('/').last,
              ),
            ),
          );
        }
      }

      final response = await _dio.post(
        '/api/department/accounting/vendor/createvendor',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'vendor created successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create vendor',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to create vendor',
      );
    }
  }

  /// PUT: Update vendor documents
  static Future<ApiResponse<Map<String, dynamic>>> updateVendorDocuments({
    required String id,
    required List<File> files,
    String? organizationId,
  }) async {
    try {
      final formData = FormData();

      for (final file in files) {
        final filename = file.path.split(RegExp(r'[\\/]')).last;
        final multipart = await MultipartFile.fromFile(
          file.path,
          filename: filename,
        );
        // Use 'files' as shown in successful request payload
        formData.files.add(MapEntry('files', multipart));
      }

      for (int i = 0; i < formData.files.length; i++) {
        final file = formData.files[i];
      }

      for (int i = 0; i < formData.fields.length; i++) {
        final field = formData.fields[i];
      }

      final response = await _dio.put(
        '/api/department/accounting/vendor/updatevendor/$id/document',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data?['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data?['message'] ?? 'Documents updated successfully',
          data: response.data?['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data?['message'] ?? 'Failed to update documents',
        data: null,
      );
    } on DioException catch (e) {
      String errorMessage = 'Document upload failed';
      if (e.response?.data is Map) {
        final data = e.response!.data as Map;
        errorMessage = data['message'] ?? data['error'] ?? errorMessage;
      } else if (e.response?.data is String) {
        final responseText = e.response!.data as String;
        if (responseText.contains('Internal Server Error')) {
          errorMessage = 'Server internal error - check server logs';
        } else {
          errorMessage = 'Server error: $responseText';
        }
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 500,
        message: errorMessage,
        data: null,
      );
    }
  }

  //PUT: Update vendor details
  static Future<ApiResponse<Map<String, dynamic>>> updateVendor({
    required String id,
    String? name,
    String? companyName,
    String? contactNo,
    String? email,
    String? address,
    Map<String, dynamic>? additionalData,
    required String shopName,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final body = <String, dynamic>{};

      // Use top-level values first, then fallback to additionalData
      body['name'] = name ?? additionalData?['name'] ?? '';
      body['companyName'] = companyName ?? additionalData?['companyName'] ?? '';
      body['contactNo'] = contactNo ?? additionalData?['contactNo'] ?? '';
      body['email'] = email ?? additionalData?['email'] ?? '';
      if (address != null) body['address'] = address;

      // Add remaining additionalData fields
      if (additionalData != null) {
        additionalData.forEach((key, value) {
          if (!['name', 'companyName', 'contactNo', 'email'].contains(key)) {
            body[key] = value;
          }
        });
      }

      body.forEach((key, value) {});

      final response = await _dio.put(
        '/api/department/accounting/vendor/updatevendor/$id',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.data is Map) {
        final data = response.data as Map;

        data.forEach((key, value) {});
        if (data.containsKey('errors')) {}
        if (data.containsKey('error')) {}
      }

      if (response.statusCode == 200 && response.data?['ok'] == true) {
        final successResponse = ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data?['message'] ?? 'Vendor updated successfully',
          data: response.data?['data'] ?? {},
        );

        return successResponse;
      }

      final errorResponse = ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data?['message'] ?? 'Failed to update vendor',
        data: null,
      );

      return errorResponse;
    } on DioException catch (e) {
      final exceptionResponse = ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to update vendor',
        data: null,
      );

      return exceptionResponse;
    } catch (e) {
      final generalResponse = ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: 500,
        message: 'Unexpected error: $e',
        data: null,
      );

      return generalResponse;
    }
  }

  /// DELETE: Delete vendor
  static Future<ApiResponse<dynamic>> deleteVendor({required String id}) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/vendor/deletevendor/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'vendor deleted successfully',
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete vendor',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete vendor',
      );
    }
  }

  /// GET: Get single vendor by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleVendor({
    required String id,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/vendor/singlevendor/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'vendor fetched successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch vendor',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch vendor',
      );
    }
  }

  /// GET: Get all vendor names for dropdown
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllVendorNames({
    required String organizationId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/vendor/getallvendorname/$organizationId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data['data'] as List? ?? [];
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'vendors fetched successfully',
          data: List<Map<String, dynamic>>.from(data),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch vendor names',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch vendor names',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> uploadVendorImages({
    required String id,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();

      for (final file in files) {
        final fileName = file.path.split(RegExp(r'[\\/]')).last;

        formData.files.add(
          MapEntry(
            'files[]', // 🔥 important
            await MultipartFile.fromFile(file.path, filename: fileName),
          ),
        );
      }

      final response = await _dio.put(
        '/api/department/accounting/vendor/updatevendor/$id/shopimages',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      print("🔥 RAW RESPONSE: ${response.data}");

      if (response.statusCode == 200 &&
          response.data is Map &&
          response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Uploaded',
          data: response.data,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data.toString(),
      );
    } catch (e) {
      print("🔥 ERROR: $e");

      return ApiResponse(
        success: false,
        statusCode: 500,
        message: e.toString(),
      );
    }
  }

  /// PUT: Update shop data for order material stage
  static Future<ApiResponse<Map<String, dynamic>>> updateShopData({
    required String projectId,
    required String shopName,
    required String address,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final body = <String, dynamic>{
        'shopName': shopName,
        'address': address,
        'contactPerson': contactPerson,
        'phoneNumber': phoneNumber,
      };

      final response = await _dio.put(
        '/api/orderingmaterial/$projectId/shop',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data?['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data?['message'] ?? 'Shop updated successfully',
          data: response.data?['data'] ?? {},
        );
      }

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data?['message'] ?? 'Failed to update shop',
        data: null,
      );
    } on DioException catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to update shop',
        data: null,
      );
    } catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: 500,
        message: 'Unexpected error: $e',
        data: null,
      );
    }
  }
}

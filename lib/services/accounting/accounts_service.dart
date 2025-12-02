import 'dart:io';
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class AccountsService {
  static final Dio _dio = ApiService.dio;

  // ===================== ACCOUNTING RECORDS APIS =====================

  /// GET: Fetch all accounting records with pagination and filters
  static Future<ApiResponse<Map<String, dynamic>>> getAllRecords({
    required String organizationId,
    int? page,
    int? limit,
    String? search,
    String? status,
    String? type,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
        if (search != null) 'search': search,
        if (status != null) 'status': status,
        if (type != null) 'type': type,
      };

      final response = await _dio.get(
        '/api/department/accounting/getaccountingall',
        queryParameters: queryParams,
        options: Options(validateStatus: (status) => status != null && status < 500),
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

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch records',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch records',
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
        options: Options(validateStatus: (status) => status != null && status < 500),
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
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch vendors',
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
      if (companyName.isNotEmpty) formData.fields.add(MapEntry('companyName', companyName));
      if (contactNo.isNotEmpty) formData.fields.add(MapEntry('contactNo', contactNo));
      if (email.isNotEmpty) formData.fields.add(MapEntry('email', email));
      if (address.isNotEmpty) formData.fields.add(MapEntry('address', address));

      if (files != null) {
        for (var file in files) {
          formData.files.add(MapEntry(
            'files[]',
            await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
          ));
        }
      }

      final response = await _dio.post(
        '/api/department/accounting/vendor/createvendor',
        data: formData,
        options: Options(validateStatus: (status) => status != null && status < 500),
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
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create vendor',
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
      print('📁 updateVendorDocuments: $id, ${files.length} files');
      
      final formData = FormData();
      
      for (final file in files) {
        final filename = file.path.split(RegExp(r'[\\/]')).last;
        final multipart = await MultipartFile.fromFile(file.path, filename: filename);
        // Use 'files' as shown in successful request payload
        formData.files.add(MapEntry('files', multipart));
      }
      
      print('📁 FormData: ${formData.files.length} files, ${formData.fields.length} fields');
      print('📁 FormData files:');
      for (int i = 0; i < formData.files.length; i++) {
        final file = formData.files[i];
        print('  [$i] Key: "${file.key}", Filename: "${file.value.filename}", Length: ${file.value.length}');
      }
      print('📁 FormData fields:');
      for (int i = 0; i < formData.fields.length; i++) {
        final field = formData.fields[i];
        print('  [$i] Key: "${field.key}", Value: "${field.value}"');
      }
      
      final response = await _dio.put(
        '/api/department/accounting/vendor/updatevendor/$id/document',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      print('📁 Response: ${response.statusCode} - ${response.data}');
      
      if (response.statusCode == 200 && response.data?['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data?['message'] ?? 'Documents updated successfully',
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
      print('📁 === DETAILED ERROR DEBUG ===');
      print('📁 DioException type: ${e.type}');
      print('📁 Status code: ${e.response?.statusCode}');
      print('📁 Response headers: ${e.response?.headers}');
      print('📁 Response data type: ${e.response?.data.runtimeType}');
      print('📁 Response data: ${e.response?.data}');
      print('📁 Request path: ${e.requestOptions.path}');
      print('📁 Request method: ${e.requestOptions.method}');
      print('📁 Request headers: ${e.requestOptions.headers}');
      print('📁 ===============================');
      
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

  /// PUT: Update vendor details
  static Future<ApiResponse<Map<String, dynamic>>> updateVendor({
    required String id,
    String? name,
    String? companyName,
    String? contactNo,
    String? email,
    String? address,
    Map<String, dynamic>? additionalData,
  }) async {
    print('\n🔍 DEBUG: updateVendor method called');
    print('🔍 DEBUG: Method signature expects ApiResponse<Map<String, dynamic>>');
    try {
      print('\n=== HTTP REQUEST DEBUG ===');
      print('🔗 API Endpoint: PUT /api/department/accounting/vendor/updatevendor/$id');
      print('📦 Service Method Parameters:');
      print('  - id: "$id"');
      print('  - name: "$name"');
      print('  - companyName: "$companyName"');
      print('  - contactNo: "$contactNo"');
      print('  - email: "$email"');
      print('  - address: "$address"');
      print('  - additionalData: $additionalData');
      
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
      
      print('📦 ACTUAL HTTP REQUEST BODY:');
      body.forEach((key, value) {
        print('  "$key": "$value"');
      });
      print('========================\n');

      final response = await _dio.put(
        '/api/department/accounting/vendor/updatevendor/$id',
        data: body,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      print('\n=== DETAILED API RESPONSE ===');
      print('Status Code: ${response.statusCode}');
      print('Response Headers: ${response.headers}');
      print('Full Response Data: ${response.data}');
      if (response.data is Map) {
        final data = response.data as Map;
        print('Response Keys: ${data.keys.toList()}');
        data.forEach((key, value) {
          print('  "$key": $value');
        });
        if (data.containsKey('errors')) {
          print('VALIDATION ERRORS: ${data['errors']}');
        }
        if (data.containsKey('error')) {
          print('ERROR DETAILS: ${data['error']}');
        }
      }
      print('============================\n');

      print('🔍 DEBUG: Checking response status...');
      if (response.statusCode == 200 && response.data?['ok'] == true) {
        print('🔍 DEBUG: Success case - creating success ApiResponse');
        final successResponse = ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data?['message'] ?? 'Vendor updated successfully',
          data: response.data?['data'] ?? {},
        );
        print('🔍 DEBUG: Success response created: ${successResponse.runtimeType}');
        return successResponse;
      }

      print('🔍 DEBUG: Error case - creating error ApiResponse');
      final errorResponse = ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data?['message'] ?? 'Failed to update vendor',
        data: null,
      );
      print('🔍 DEBUG: Error response created: ${errorResponse.runtimeType}');
      return errorResponse;
    } on DioException catch (e) {
      print('🔍 DEBUG: DioException caught - creating exception ApiResponse');
      final exceptionResponse = ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to update vendor',
        data: null,
      );
      print('🔍 DEBUG: Exception response created: ${exceptionResponse.runtimeType}');
      return exceptionResponse;
    } catch (e) {
      print('🔍 DEBUG: General exception caught: $e');
      print('🔍 DEBUG: Exception type: ${e.runtimeType}');
      final generalResponse = ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: 500,
        message: 'Unexpected error: $e',
        data: null,
      );
      print('🔍 DEBUG: General response created: ${generalResponse.runtimeType}');
      return generalResponse;
    }
  }

  /// DELETE: Delete vendor
  static Future<ApiResponse<dynamic>> deleteVendor({required String id}) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/vendor/deletevendor/$id',
        options: Options(validateStatus: (status) => status != null && status < 500),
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
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete vendor',
      );
    }
  }

  /// GET: Get single vendor by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleVendor({required String id}) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/vendor/singlevendor/$id',
        options: Options(validateStatus: (status) => status != null && status < 500),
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
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch vendor',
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
        options: Options(validateStatus: (status) => status != null && status < 500),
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
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch vendor names',
      );
    }
  }
}
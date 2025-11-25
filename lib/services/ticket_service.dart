import 'package:dio/dio.dart';
import 'dart:io';
import 'api_service_auth.dart';

class TicketService {
  static Future<ApiResponse<Map<String, dynamic>>> createTicket({
    required String organizationId,
    required String projectId,
    required String selectStaff,
    required String selectStaffRole,
    required String issue,
    required String responseType,
    required bool isMessageRequired,
    List<String>? dropdownOptions,
    List<File>? files,
  }) async {
    try {
      final formDataMap = {
        'organizationId': organizationId,
        'projectId': projectId,
        if (selectStaff.isNotEmpty) 'selectStaff': selectStaff,
        'selectStaffRole': selectStaffRole,
        'issue': issue, // Keep as string - server should handle the object creation
        'responseType': responseType,
        'isMessageRequired': isMessageRequired,
        if (dropdownOptions != null) 'dropdownOptions': dropdownOptions,
      };
      
      print('🔍 FormData contents:');
      formDataMap.forEach((key, value) {
        print('  $key: "$value" (${value.runtimeType})');
      });
      
      FormData formData = FormData.fromMap(formDataMap);

      if (files != null) {
        for (int i = 0; i < files.length; i++) {
          formData.files.add(MapEntry(
            'files',
            await MultipartFile.fromFile(files[i].path),
          ));
        }
      }

      final response = await ApiService.dio.post(
        '/api/issuediscussion/createissue',
        data: formData,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      print('🔍 API Response Status: ${response.statusCode}');
      print('🔍 API Response Data: ${response.data}');
      
      // Log the actual request that was sent
      print('🔍 Request URL: /api/issuediscussion/createissue');
      print('🔍 Request Method: POST');
      print('🔍 Files attached: ${files?.length ?? 0}');

      if ((response.statusCode == 200 || response.statusCode == 201) && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: response.statusCode!,
          message: response.data['message'] ?? 'Issue created successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create issue',
      );
    } on DioException catch (e) {
      print('🚨 DioException Status: ${e.response?.statusCode}');
      print('🚨 DioException Data: ${e.response?.data}');
      print('🚨 DioException Message: ${e.message}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create issue',
      );
    }
  }

  Future<Map<String, dynamic>?> provideSolution({
    required String organizationId,
    required String convoId,
    required String responseContent, // Required for text or dropdown
    String? optionalMessage,
    List<File>? files, // Required if responseType == "file" (pass from parent context)
    String? responseType, // Optional: pass if determining file requirement
  }) async {
    try {
      final formData = FormData.fromMap({
        'responseContent': responseContent,
        if (optionalMessage != null) 'optionalMessage': optionalMessage,
        if (files != null && files.isNotEmpty && (responseType == 'file'))
          'files': files.map((file) => MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          )).toList(),
      });

      final response = await ApiService.dio.post(
        '/api/issuediscussion/providesolution/$organizationId/$convoId',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return response.data['data']; // { response, conversation }
      }
      return null;
    } on DioException catch (e) {
      print('Error providing solution: ${e.response?.data ?? e.message}');
      return null;
    }
  }


  static Future<ApiResponse<Map<String, dynamic>>> getAllDiscussions({
    required String organizationId,
    int page = 1,
    int limit = 20,
    bool? myTickets,
    bool? notResponded,
    String? projectId,
  }) async {
    try {
      final queryParams = {
        if (page > 0) 'page': page,
        if (limit > 0) 'limit': limit,
        if (myTickets == true) 'myTickets': 'true',
        if (myTickets == false) 'myTickets': 'false',
        if (notResponded == true) 'notResponded': 'true',
        if (projectId != null) 'projectId': projectId,
        'sortBy': 'createdAt',
        'sortOrder': 'desc',
      };
      
      print('🔍 API Call: /api/issuediscussion/getall/$organizationId');
      print('🔍 Query Parameters: $queryParams');
      
      final response = await ApiService.dio.get(
        '/api/issuediscussion/getall/$organizationId',
        queryParameters: queryParams,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      print('🔍 API Response Status: ${response.statusCode}');
      print('🔍 API Response Data Keys: ${response.data?.keys}');
      
      if (response.statusCode == 200 && response.data['ok'] == true) {
        final discussions = response.data['data']?['discussions'] as List? ?? [];
        print('🔍 Found ${discussions.length} discussions after filtering');
        
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: 'Discussions fetched successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch discussions',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch discussions',
      );
    }
  }

  Future<Map<String, dynamic>?> forwardIssue({
    required String organizationId,
    required String convoId,
    required String forwardToStaff, // ObjectId as string
    required String forwardToStaffRole, // "owner" | "CTO" | "staff" | "worker"
  }) async {
    try {
      final response = await ApiService.dio.put(
        '/api/issuediscussion/forward/$organizationId/$convoId',
        data: {
          'forwardToStaff': forwardToStaff,
          'forwardToStaffRole': forwardToStaffRole,
        },
        options: Options(contentType: 'application/json'),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return response.data['data']; // { conversation, message: "Issue forwarded successfully" }
      }
      return null;
    } on DioException catch (e) {
      print('Error forwarding issue: ${e.response?.data ?? e.message}');
      return null;
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getUnreadCount({
    required String organizationId,
  }) async {
    try {
      final response = await ApiService.dio.get(
        '/api/issuediscussion/unread-count/$organizationId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Unread count fetched successfully',
          data: {'count': response.data['count'] ?? 0},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch unread count',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch unread count',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> markAllAsRead({
    required String organizationId,
  }) async {
    try {
      final response = await ApiService.dio.patch(
        '/api/issuediscussion/mark-all-read/$organizationId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'All tickets marked as read',
          data: {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to mark all as read',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to mark all as read',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> deleteMessage({
    required String organizationId,
    required String convoId,
  }) async {
    try {
      print('🗑️ Deleting ticket: $convoId from organization: $organizationId');
      final response = await ApiService.dio.delete(
        '/api/issuediscussion/deletemessage/$organizationId/$convoId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      print('🗑️ Delete response: ${response.statusCode} - ${response.data}');

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Ticket deleted successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete ticket',
      );
    } on DioException catch (e) {
      print('🗑️ Delete error: ${e.response?.statusCode} - ${e.response?.data}');
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete ticket',
      );
    }
  }


}
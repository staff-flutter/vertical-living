import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ToolOtpService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      print('🔍 DioException Details:');
      print('Status Code: ${e.response?.statusCode}');
      print('Response Data: ${e.response?.data}');
      print('Response Headers: ${e.response?.headers}');
      print('Request Data: ${e.requestOptions.data}');
      print('Request URL: ${e.requestOptions.uri}');
      
      final responseData = e.response?.data;
      if (responseData is Map<String, dynamic>) {
        return responseData;
      } else {
        return {'ok': false, 'message': responseData?.toString() ?? 'An unknown error occurred'};
      }
    }
    return {'ok': false, 'message': e.toString()};
  }

  // 98: Initiate tool issue and generate OTP
  static Future<Map<String, dynamic>> generateIssueOtp({
    required String toolId,
    required String toolWorkerId,
    required String projectId,
    String? toolRoomId,
    required String organizationId,
    required String expectedReturnDate,
  }) async {
    print('🔩 ToolOtpService.generateIssueOtp - START');
    print('📝 Parameters: toolId=$toolId, toolWorkerId=$toolWorkerId, projectId=$projectId');
    try {
      final data = {
        'toolId': toolId,
        'toolWorkerId': toolWorkerId,
        'projectId': projectId,
        'organizationId': organizationId,
        'expectedReturnDate': expectedReturnDate,
      };
      
      if (toolRoomId != null && toolRoomId.isNotEmpty) {
        data['toolRoomId'] = toolRoomId;
      }
      
      final response = await _dio.post('/api/tool/issue/generateotp', data: data);
      print('✅ ToolOtpService.generateIssueOtp - SUCCESS: ${response.data}');
      return response.data;
    } catch (e) {
      print('❌ ToolOtpService.generateIssueOtp - ERROR: $e');
      return _handleError(e);
    }
  }

  // 99: Resend OTP for tool issue
  static Future<Map<String, dynamic>> resendIssueOtp({
    required String transactionId,
    required String organizationId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/tool/issue/resendotp',
        data: {
          'transactionId': transactionId,
          'organizationId': organizationId,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 100: Worker verifies OTP and accepts tool
  static Future<Map<String, dynamic>> enterIssueOtp({
    required String otp,
    required String organizationId,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/tool/issue/enterotp',
        data: {
          'otp': otp,
          'organizationId': organizationId,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 101: Initiate tool return and generate OTP
  static Future<Map<String, dynamic>> generateReturnOtp({
    required String toolId,
    required String toolWorkerId,
    required String returnCondition,
    String? damageNotes,
    String? toolRoomId,
    required String organizationId,
    List<String>? photoPaths,
  }) async {
    try {
      final formDataMap = {
        'toolId': toolId,
        'toolWorkerId': toolWorkerId,
        'returnCondition': returnCondition,
        'organizationId': organizationId,
        if (damageNotes != null) 'damageNotes': damageNotes,
      };
      
      if (toolRoomId != null && toolRoomId.isNotEmpty) {
        formDataMap['toolRoomId'] = toolRoomId;
      }
      
      FormData formData = FormData.fromMap(formDataMap);

      if (photoPaths != null && photoPaths.isNotEmpty) {
        for (int i = 0; i < photoPaths.length; i++) {
          formData.files.add(MapEntry(
            'photos',
            await MultipartFile.fromFile(photoPaths[i]),
          ));
        }
      }

      final response = await _dio.post('/api/tool/return/generateotp', data: formData);
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 102: Resend OTP for tool return
  static Future<Map<String, dynamic>> resendReturnOtp({
    required String toolId,
    required String organizationId,
    required String toolWorkerId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/tool/return/resendotp',
        data: {
          'toolId': toolId,
          'organizationId': organizationId,
          'toolWorkerId': toolWorkerId,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 103: Worker verifies OTP and confirms return
  static Future<Map<String, dynamic>> enterReturnOtp({
    required String otp,
    required String organizationId,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/tool/return/enterotp',
        data: {
          'otp': otp,
          'organizationId': organizationId,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 104: Get all tools (no pagination)
  static Future<Map<String, dynamic>> getAllTools(String organizationId) async {
    print('🔩 ToolOtpService.getAllTools - START');
    print('📝 Parameters: organizationId=$organizationId');
    try {
      final response = await _dio.get('/api/tool/getalltool/$organizationId');
      print('✅ ToolOtpService.getAllTools - SUCCESS: Found ${response.data['data']?.length ?? 0} tools');
      return response.data;
    } catch (e) {
      print('❌ ToolOtpService.getAllTools - ERROR: $e');
      return _handleError(e);
    }
  }

  // 105: Get all tool rooms (no pagination)
  static Future<Map<String, dynamic>> getAllToolRooms(String organizationId) async {
    print('🔩 ToolOtpService.getAllToolRooms - START');
    print('📝 Parameters: organizationId=$organizationId');
    try {
      final response = await _dio.get('/api/tool/getalltoolroom/$organizationId');
      print('✅ ToolOtpService.getAllToolRooms - SUCCESS: Found ${response.data['data']?.length ?? 0} tool rooms');
      return response.data;
    } catch (e) {
      print('❌ ToolOtpService.getAllToolRooms - ERROR: $e');
      return _handleError(e);
    }
  }

  // 106: Get tool issue/return timeline history
  static Future<Map<String, dynamic>> getToolHistory({
    required String toolId,
    required String organizationId,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
      };
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get(
        '/api/tool/history/$toolId',
        queryParameters: queryParams,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}
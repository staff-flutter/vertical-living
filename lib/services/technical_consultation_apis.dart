import 'dart:io';
import 'package:dio/dio.dart';
import 'core/api_service_auth.dart';

class TechnicalConsultationApi {
  static Dio get _dio => ApiService.dio;

  static Future<ApiResponse<Map<String, dynamic>>> createMessage({
    required String projectId,
    required String message,
    required String senderId,
    required String senderRole,
    List<File>? attachments,
  }) async {
    try {

      final response;
      if (attachments == null || attachments.isEmpty) {
        // Use JSON for text-only messages
        final jsonData = {
          'message': message,
          'sender': senderId,
          'senderRole': senderRole,
        };
        
        response = await _dio.post(
          '/api/technicalconsultation/createmessage/$projectId',
          data: jsonData,
        );
      } else {
        // Use FormData for messages with attachments
        FormData formData = FormData.fromMap({
          'message': message,
          'sender': senderId,
          'senderRole': senderRole,
        });
        
        for (var file in attachments) {
          formData.files.add(MapEntry(
            'attachments',
            await MultipartFile.fromFile(file.path),
          ));
        }

        response = await _dio.post(
          '/api/technicalconsultation/createmessage/$projectId',
          data: formData,
        );
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create message',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getMessages(String projectId) async {
    try {
      final response = await _dio.get(
        '/api/technicalconsultation/getmessages/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      // Handle the response based on the API structure
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        // Check if the API returns {ok: true, data: {...}, message: "..."}
        if (data['ok'] == true) {
          return ApiResponse(
            success: true,
            statusCode: 200,
            message: data['message'] ?? 'Fetch successful',
            data: data['data'] as Map<String, dynamic>?,
          );
        }
      }
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      // Handle 404 specifically - technical consultation stage may not exist yet
      if (e.response?.statusCode == 404) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Technical consultation not started yet',
          data: {
            'messages': [],
            'timer': null,
            '_id': null,
          },
        );
      }
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to fetch messages',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> deleteMessage({
    required String projectId,
    required String messageId,
  }) async {
    try {
      final response = await _dio.delete('/api/technicalconsultation/deletemessage/$projectId/$messageId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete message',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> editMessage({
    required String projectId,
    required String messageId,
    required String senderId,
    required String message,
    required String senderRole,
  }) async {
    try {
      final response = await _dio.put(
        '/api/technicalconsultation/editmessage/$projectId/$messageId',
        data: {
          'senderId': senderId,
          'senderRole': senderRole,
          'message': message,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to edit message',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> markCompleted(String projectId) async {
    try {
      final response = await _dio.put(
        '/api/technicalconsultation/completionstatus/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      // Handle 404 - technical consultation stage may not exist
      if (e.response?.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Technical consultation stage not found. Please contact support.',
        );
      }
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to mark as completed',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> setDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {

      final response = await _dio.put(
        '/api/technicalconsultation/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to set deadline',
      );
    }
  }
  static Future<Map<String, dynamic>> getTechnicalConsultationMessages(String projectId) async {
    try {
      final response = await _dio.get(
        '/api/technicalconsultation/getmessages/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      if (response.statusCode == 200 && response.data['ok'] == true) {
        return {
          'ok': true,
          'data': response.data['data'],
          'message': response.data['message'] ?? 'Fetch successful',
        };
      } else {
        return {
          'ok': false,
          'data': null,
          'message': response.data['message'] ?? 'Failed to fetch technical consultation',
        };
      }
    } on DioException catch (e) {
      // Handle 404 specifically - technical consultation stage may not exist yet
      if (e.response?.statusCode == 404) {
        return {
          'ok': true,
          'data': {
            'messages': [],
            'timer': null,
            '_id': null,
          },
          'message': 'Technical consultation not started yet',
        };
      }
      
      return {
        'ok': false,
        'data': null,
        'message': 'Network or server error: ${e.message}',
      };
    } catch (e) {
      return {
        'ok': false,
        'data': null,
        'message': 'Unexpected error: $e',
      };
    }
  }}

import 'dart:io';
import 'package:dio/dio.dart';
import 'api_service_auth.dart';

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
      print('🚀 Creating message API call:');
      print('🚀 Project ID: $projectId');
      print('🚀 Message: $message');
      print('🚀 Sender ID: $senderId');
      print('🚀 Attachments: ${attachments?.length ?? 0}');
      
      final response;
      if (attachments == null || attachments.isEmpty) {
        // Use JSON for text-only messages
        final jsonData = {
          'message': message,
          'sender': senderId,
          'senderRole': senderRole,
        };
        print('🚀 JSON data: $jsonData');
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
        
        print('🚀 FormData fields: ${formData.fields}');
        print('🚀 FormData files: ${formData.files.length}');
        response = await _dio.post(
          '/api/technicalconsultation/createmessage/$projectId',
          data: formData,
        );
      }
      
      print('🚀 Response status: ${response.statusCode}');
      print('🚀 Response data: ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ API Error: ${e.response?.statusCode}');
      print('❌ Error data: ${e.response?.data}');
      print('❌ Error message: ${e.message}');
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create message',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getMessages(String projectId) async {
    try {
      final response = await _dio.get('/api/technicalconsultation/getmessages/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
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
      final response = await _dio.put('/api/technicalconsultation/completionstatus/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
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
      print('📅 Setting deadline:');
      print('📅 Project ID: $projectId');
      print('📅 Form ID: $formId');
      print('📅 Deadline: ${deadline.toIso8601String()}');
      print('📅 Full URL: https://houseofram.in/api/technicalconsultation/deadline/$projectId/$formId');
      print('📅 Request Method: PUT');
      print('📅 Payload: {"deadLine": "${deadline.toIso8601String()}"}');
      
      final response = await _dio.put(
        '/api/technicalconsultation/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );
      
      print('📅 Response status: ${response.statusCode}');
      print('📅 Response data: ${response.data}');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Deadline Error: ${e.response?.statusCode}');
      print('❌ Error data: ${e.response?.data}');
      print('❌ Error message: ${e.message}');
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to set deadline',
      );
    }
  }
}

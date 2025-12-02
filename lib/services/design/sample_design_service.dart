import 'dart:io';
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class SampleDesignService {
  static Future<ApiResponse<List<dynamic>>> createRoom({
    required String projectId,
    required String roomName,
  }) async {
    try {
      final response = await ApiService.dio.post(
        '/api/sampledesign/$projectId/rooms',
        data: {'roomName': roomName},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      print('Create Room Response: ${response.statusCode}');
      print('Response Data: ${response.data}');
      
      // Return the data array directly
      if (response.data['ok'] == true && response.data['data'] is List) {
        return ApiResponse<List<dynamic>>(
          success: true,
          statusCode: response.statusCode!,
          message: response.data['message'] ?? 'Room created',
          data: response.data['data'] as List<dynamic>,
        );
      }
      
      return ApiResponse<List<dynamic>>(success: false, statusCode: response.statusCode!, message: response.data['message'] ?? 'Failed to create room');
    } on DioException catch (e) {
      print('DioException: ${e.response?.statusCode} - ${e.response?.data}');
      return ApiResponse<List<dynamic>>(success: false, statusCode: e.response?.statusCode ?? 0, message: e.response?.data?['message'] ?? 'Failed to create room');
    } catch (e) {
      print('Error: $e');
      return ApiResponse<List<dynamic>>(success: false, statusCode: 0, message: 'Failed to create room: ${e.toString()}');
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> uploadFiles({
    required String projectId,
    required String roomName,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();
      
      for (var file in files) {
        formData.files.add(MapEntry(
          'files',
          await MultipartFile.fromFile(
            file.path, 
            filename: file.path.split(Platform.pathSeparator).last,
          ),
        ));
      }

      final response = await ApiService.dio.post(
        '/api/sampledesign/$projectId/rooms/$roomName/upload',
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = _extractErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to upload files. Please try again.',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getSampleDesign({
    required String projectId,
  }) async {
    try {
      final response = await ApiService.dio.get(
        '/api/sampledesign/$projectId/rooms',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = _extractErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to get sample design. Please try again.',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> deleteFile({
    required String projectId,
    required String roomName,
    required String fileId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/sampledesign/$projectId/rooms/$roomName/delete/$fileId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = _extractErrorMessage(e);
      if (errorMessage == 'An error occurred. Please try again.') {
        errorMessage = 'Failed to delete file. Please try again.';
      }
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to delete file. Please try again.',
      );
    }
  }

  // Use centralized error message extraction from ApiService
  static String _extractErrorMessage(DioException e) {
    return ApiService.getDetailedErrorMessage(e);
  }

  static Future<ApiResponse<Map<String, dynamic>>> deleteRoom({
    required String projectId,
    required String roomId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/sampledesign/$projectId/$roomId/deleteroom',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = _extractErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to delete room. Please try again.',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '/api/sampledesign/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = _extractErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to update deadline. Please try again.',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> markCompleted({
    required String projectId,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '/api/sampledesign/completionstatus/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      print('Mark Completed Response: ${response.statusCode}');
      print('Response Data: ${response.data}');
      
      // Handle "Already completed" as success
      if (response.statusCode == 400 && response.data['message']?.toString().toLowerCase().contains('already completed') == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Stage already completed',
          data: response.data,
        );
      }
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('DioException in markCompleted: ${e.response?.statusCode} - ${e.response?.data}');
      
      // Handle "Already completed" as success even in exceptions
      if (e.response?.statusCode == 400 && e.response?.data?['message']?.toString().toLowerCase().contains('already completed') == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Stage already completed',
          data: e.response?.data,
        );
      }
      
      String errorMessage = _extractErrorMessage(e);
      return ApiResponse(
        success: false, 
        statusCode: e.response?.statusCode ?? 0, 
        message: errorMessage,
      );
    } catch (e) {
      print('General error in markCompleted: $e');
      return ApiResponse(success: false, statusCode: 0, message: 'Network Error: ${e.toString()}');
    }
  }
}
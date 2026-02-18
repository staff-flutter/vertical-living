import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path/path.dart' as path;
import '../core/api_service_auth.dart';
class WorkReportService {
  static Future<ApiResponse<Map<String, dynamic>>> createWorkReport({
    required String projectId,
    required String organizationId,
    required String workerName,
    required String date,
    required String placeOfWork,
    required String reportingTime,
    required String workStartTime,
    required String travelingTime,
    required String workDone,
    required String finishingTime,
    required String shiftDone,
    required String placeOfStay,
    required List<Map<String, dynamic>> images,
  }) async {
    final url = '/api/workreports/create/$projectId/$organizationId';
    
    final body = {
      'workerName': workerName,
      'date': date,
      'placeOfWork': placeOfWork,
      'reportingTime': reportingTime,
      'workStartTime': workStartTime,
      'travelingTime': travelingTime,
      'workDone': workDone,
      'finishingTime': finishingTime,
      'shiftDone': shiftDone,
      'placeOfStay': placeOfStay,
      'images': images,
    };

    try {
      final response = await ApiService.dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Work report created successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create work report',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create work report',
      );
    }
  }

  static Future<ApiResponse<List<Map<String, dynamic>>>> getWorkReports({
    required String projectId,
  }) async {
    const endpoint = 'getWorkReports';
    final url = '/api/workreports/getreports/$projectId';

    try {
      final response = await ApiService.dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data['data'] as List;
        final reports = data.map((item) => Map<String, dynamic>.from(item)).toList();
        
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: 'Work reports fetched successfully',
          data: reports,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch work reports',
        data: [],
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to fetch work reports',
        data: [],
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> uploadImage({
    required File imageFile,
  }) async {
    try {
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: path.basename(imageFile.path),
        ),
      });

      final response = await ApiService.dio.post(
        '/api/images/upload',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: 'Image uploaded successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to upload image',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to upload image',
      );
    }
  }
}
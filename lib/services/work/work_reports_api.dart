import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';

class WorkReportsService {
  static Dio get _dio => ApiService.dio;

  /// POST: Create work report with images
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
    try {

      final requestData = {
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

      final response = await _dio.post(
        '/api/workreports/$projectId/$organizationId/create',
        data: requestData,
      );

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to create work report',
      );
    }
  }

  /// GET: Get all reports based on project
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllReports(String projectId) async {
    try {

      final response = await _dio.get('/api/workreports/$projectId/get');

      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        
        if (data.containsKey('data')) {
          
        }
      }

      // Handle the response structure
      if (response.statusCode == 200 && response.data['ok'] == true) {
        final reportsData = response.data['data'];
        List<Map<String, dynamic>> reports = [];
        
        if (reportsData is List) {
          reports = List<Map<String, dynamic>>.from(reportsData);
        }
        
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: response.statusCode!,
          message: response.data['message'] ?? 'Reports fetched successfully',
          data: reports,
        );
      }
      
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch reports',
        data: [],
      );
    } on DioException catch (e) {

      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to fetch reports',
        data: [],
      );
    }
  }

  /// GET: Get images by date for specific daily task
  static Future<ApiResponse<Map<String, dynamic>>> getImagesByDate({
    required String projectId,
    required String id,
    required String dailyTaskId,
  }) async {
    try {

      final response = await _dio.get('/api/workreports/$projectId/$id/$dailyTaskId/images');

      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        
        if (data.containsKey('data')) {
          
        }
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to fetch images',
      );
    }
  }

  /// DELETE: Delete work report
  static Future<ApiResponse<Map<String, dynamic>>> deleteWorkReport(String reportId) async {
    try {

      final response = await _dio.delete(
        '/api/workreports/delete/$reportId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      // Handle HTML error responses
      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Delete endpoint not found on server',
        );
      }
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.statusCode == 404 ? 'Delete endpoint not available' : (e.message ?? 'Failed to delete work report'),
      );
    }
  }
}
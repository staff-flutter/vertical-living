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
      print('\n📊 === CREATE WORK REPORT API DEBUG ===');
      print('📍 Endpoint: /api/workreports/$projectId/$organizationId/create');
      print('📋 Project ID: $projectId');
      print('🏢 Organization ID: $organizationId');
      print('👤 Worker Name: $workerName');
      print('📅 Date: $date');
      print('📍 Place of Work: $placeOfWork');
      print('🖼️ Images Count: ${images.length}');
      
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
      
      print('\n📦 Request Data:');
      print('   Worker Name: $workerName');
      print('   Date: $date');
      print('   Place of Work: $placeOfWork');
      print('   Work Done: $workDone');
      print('   Images: ${jsonEncode(images)}');
      
      final response = await _dio.post(
        '/api/workreports/$projectId/$organizationId/create',
        data: requestData,
      );
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('=== END CREATE WORK REPORT API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ CREATE WORK REPORT API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END CREATE WORK REPORT API ERROR ===\n');
      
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
      print('\n📋 === GET ALL REPORTS API DEBUG ===');
      print('📍 Endpoint: /api/workreports/$projectId/get');
      print('📋 Project ID: $projectId');
      
      final response = await _dio.get('/api/workreports/$projectId/get');
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('   Data Type: ${response.data.runtimeType}');
      
      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        print('   Response Keys: ${data.keys.toList()}');
        if (data.containsKey('data')) {
          print('   Reports Count: ${(data['data'] as List?)?.length ?? 0}');
        }
      }
      print('=== END GET ALL REPORTS API DEBUG ===\n');
      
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
      print('\n❌ GET ALL REPORTS API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END GET ALL REPORTS API ERROR ===\n');
      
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
      print('\n🖼️ === GET IMAGES BY DATE API DEBUG ===');
      print('📍 Endpoint: /api/workreports/$projectId/$id/$dailyTaskId/images');
      print('📋 Project ID: $projectId');
      print('🆔 ID: $id');
      print('📝 Daily Task ID: $dailyTaskId');
      
      final response = await _dio.get('/api/workreports/$projectId/$id/$dailyTaskId/images');
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('   Data Type: ${response.data.runtimeType}');
      
      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        print('   Response Keys: ${data.keys.toList()}');
        if (data.containsKey('data')) {
          print('   Images Data: ${data['data']}');
        }
      }
      print('=== END GET IMAGES BY DATE API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ GET IMAGES BY DATE API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END GET IMAGES BY DATE API ERROR ===\n');
      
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
      print('\n🗑️ === DELETE WORK REPORT API DEBUG ===');
      print('📍 Full URL: ${_dio.options.baseUrl}/api/workreports/delete/$reportId');
      print('🆔 Report ID: $reportId');
      print('🔑 Headers: ${_dio.options.headers}');
      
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
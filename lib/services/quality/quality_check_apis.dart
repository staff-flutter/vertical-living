// ---- API Service with error handling ----
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class QualityCheckApi {
  static final Dio dio = ApiService.dio;

  static String _parseError(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (error.message != null && error.message!.isNotEmpty) return error.message!;
      return "A network or server error occurred. Please try again.";
    }
    return "Something went wrong. Please try again.";
  }

  static Future<Map<String, dynamic>> fetchDetails(String projectId) async {
    try {
      final response = await dio.get('/api/qualitycheck/$projectId');
      return response.data['data'];
    } catch (err) {
      throw _parseError(err);
    }
  }

  static Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      final response = await dio.put(
        '/api/qualitycheck/deadline/$projectId/$formId',
        data: {'deadLine': deadLine.toIso8601String()},
      );
      return response.data;
    } catch (err) {
      throw _parseError(err);
    }
  }

  static Future<Map<String, dynamic>> markCompleted(String projectId) async {
    try {
      final response = await dio.put('/api/qualitycheck/completionstatus/$projectId');
      return response.data;
    } catch (err) {
      throw _parseError(err);
    }
  }

  static Future<Map<String, dynamic>> fetchRoom(String projectId, String roomName) async {
    try {
      final res = await dio.get('/api/qualitycheck/$projectId/$roomName');
      return res.data['data'];
    } catch (e) { throw _parseError(e); }
  }

  static Future<Map<String, dynamic>> addItem({
    required String projectId,
    required String roomName,
    required Map<String, dynamic> payload,
  }) async {
    try {
      dynamic requestData;
      
      // Check if payload contains a file (MultipartFile)
      bool hasFile = payload.values.any((value) => value is MultipartFile);
      
      if (hasFile) {
        // Create FormData for file upload
        requestData = FormData.fromMap(payload);
        print('Sending as FormData with file');
      } else {
        // Send as regular JSON
        requestData = payload;
        print('Sending as JSON data');
      }
      
      final res = await dio.post('/api/qualitycheck/$projectId/$roomName/item/create', data: requestData);
      return res.data['data'];
    } catch (e) { throw _parseError(e); }
  }

  static Future<Map<String, dynamic>> editItem({
    required String projectId,
    required String roomName,
    required String itemId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      dynamic requestData;
      
      // Check if payload contains a file (MultipartFile)
      bool hasFile = payload.values.any((value) => value is MultipartFile);
      
      if (hasFile) {
        // Create FormData for file upload
        requestData = FormData.fromMap(payload);
        print('Sending edit as FormData with file');
      } else {
        // Send as regular JSON
        requestData = payload;
        print('Sending edit as JSON data');
      }
      
      final res = await dio.put('/api/qualitycheck/$projectId/$roomName/$itemId/item/edit', data: requestData);
      return res.data['data'];
    } catch (e) { throw _parseError(e); }
  }

  static Future<void> deleteItem({
    required String projectId,
    required String roomName,
    required String itemId,
  }) async {
    try {
      await dio.delete('/api/qualitycheck/$projectId/$roomName/$itemId/item/delete');
    } catch (e) { throw _parseError(e); }
  }
}

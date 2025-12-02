import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class ProjectDeliveryApiService {
  static final Dio dio = ApiService.dio;

  static String _parseError(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
      return "Network or server error. Please try again.";
    }
    return "Something went wrong. Please try again.";
  }

  // GET /api/projectdelivery/:projectId
  static Future<Map<String, dynamic>> getDetails(String projectId) async {
    try {
      final res = await dio.get('/api/projectdelivery/$projectId');
      return res.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw _parseError(e);
    }
  }

  // POST /api/projectdelivery/:projectId/upload
  // files: List<MultipartFile>
  static Future<List<dynamic>> uploadFiles({
    required String projectId,
    required List<MultipartFile> files,
  }) async {
    try {
      final formData = FormData.fromMap({'files': files});
      final res = await dio.post('/api/projectdelivery/$projectId/upload', data: formData);
      return (res.data['data'] as List?) ?? <dynamic>[];
    } catch (e) {
      throw _parseError(e);
    }
  }

  // DELETE /api/projectdelivery/:projectId/upload/:fileId
  static Future<List<dynamic>> deleteFile({
    required String projectId,
    required String fileId,
  }) async {
    try {
      final res = await dio.delete('/api/projectdelivery/$projectId/upload/$fileId');
      return (res.data['data'] as List?) ?? <dynamic>[];
    } catch (e) {
      throw _parseError(e);
    }
  }

  // PUT /api/projectdelivery/:projectId/client-confirmation
  static Future<Map<String, dynamic>> updateClientConfirmation({
    required String projectId,
    required bool confirmed,
  }) async {
    try {
      final res = await dio.put(
        '/api/projectdelivery/$projectId/client-confirmation',
        data: {'confirmed': confirmed},
      );
      return res.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw _parseError(e);
    }
  }

  // PUT /api/projectdelivery/:projectId/owner-confirmation
  static Future<Map<String, dynamic>> updateOwnerConfirmation({
    required String projectId,
    required bool confirmed,
  }) async {
    try {
      final res = await dio.put(
        '/api/projectdelivery/$projectId/owner-confirmation',
        data: {'confirmed': confirmed},
      );
      return res.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw _parseError(e);
    }
  }

  // PUT /api/projectdelivery/deadline/:projectId/:formId
  static Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      final res = await dio.put(
        '/api/projectdelivery/deadline/$projectId/$formId',
        data: {'deadLine': deadLine.toIso8601String()},
      );
      return res.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw _parseError(e);
    }
  }

  // PUT /api/projectdelivery/completionstatus/:organizationId/:projectId
  static Future<Map<String, dynamic>> markCompleted({
    required String organizationId,
    required String projectId,
  }) async {
    try {
      final res = await dio.put(
        '/api/projectdelivery/completionstatus/$organizationId/$projectId',
      );
      return res.data['data'] as Map<String, dynamic>;
    } catch (e) {
      throw _parseError(e);
    }
  }
}


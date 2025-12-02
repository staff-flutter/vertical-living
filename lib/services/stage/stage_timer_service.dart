import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';


class StageTimerService {
  static Dio get _dio => ApiService.dio;

  static Future<ApiResponse<Map<String, dynamic>>> startStageTimer({
    required String projectId,
    required String stageName,
  }) async {
    try {
      final response = await _dio.post(
        '/api/project/stage/start/$projectId',
        data: {
          'stageName': stageName,
          'startedAt': DateTime.now().toIso8601String(),
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to start timer',
      );
    }
  }
}
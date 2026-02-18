import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class NotificationService {
  static final Dio _dio = ApiService.dio;

  static Future<ApiResponse> getAllNotifications({int page = 1, int limit = 20}) async {
    try {
      final response = await _dio.get(
        '/api/notification/getAllNotification',
        queryParameters: {'page': page, 'limit': limit},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get notifications');
    }
  }

  static Future<ApiResponse> getUnreadCount() async {
    try {
      final response = await _dio.get('/api/notification/unread-count');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to get unread count');
    }
  }

  static Future<ApiResponse> markAllAsRead() async {
    try {
      final response = await _dio.patch('/api/notification/mark-all-read');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to mark all as read');
    }
  }

  static Future<ApiResponse> deleteNotification(String notificationId) async {
    try {
      final response = await _dio.delete('/api/notification/$notificationId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed to delete notification');
    }
  }
}

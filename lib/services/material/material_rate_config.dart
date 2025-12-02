import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class MaterialRateConfigService {
  static final Dio _dio = ApiService.dio;

  // Helper to process and log response
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[MaterialRateConfigService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper to process errors
  T handleError<T>(Object error, [StackTrace? stackTrace]) {
    String message;
    if (error is DioException) {
      message = '[MaterialRateConfigService] ERROR: ${error.requestOptions.method} ${error.requestOptions.path} - ${error.message}';
      if (error.response != null) {
        print('$message\nServer Response: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      } else {
        print(message);
        throw error.message.toString();
      }
    } else {
      print('[MaterialRateConfigService] UNKNOWN ERROR: $error');
      throw error.toString();
    }
  }

  /// 1. Get all material categories for an organization
  Future<List<dynamic>> getCategories(String organizationId) async {
    try {
      final response = await _dio.get('/api/quote/rateconfig/categories/$organizationId');
      return processResponse<List<dynamic>>(response, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return []; // Will not hit, as handleError throws, but allows analysis/IDE usage
    }
  }

  /// 2. Get all material items under a specific category
  Future<List<dynamic>> getCategoryItems(String categoryId) async {
    try {
      final response = await _dio.get('/api/quote/rateconfig/categories/$categoryId/items');
      return processResponse<List<dynamic>>(response, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 3. Create a new material category
  Future<Map<String, dynamic>> createCategory(String organizationId, String name, List<Map<String, dynamic>> fields) async {
    try {
      final response = await _dio.post('/api/quote/rateconfig/categories', data: {
        'organizationId': organizationId,
        'name': name,
        'fields': fields,
      });
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 4. Delete a category and all its items
  Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
    try {
      final response = await _dio.delete('/api/quote/rateconfig/categories/$categoryId');
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 5. Create multiple items under a category
  Future<List<dynamic>> createCategoryItems(String organizationId, String categoryId, List<Map<String, dynamic>> items) async {
    try {
      final response = await _dio.post('/api/quote/rateconfig/categories/$organizationId/$categoryId/items', data: {
        'items': items,
      });
      return processResponse<List<dynamic>>(response, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 6. Update a single material item
  Future<Map<String, dynamic>> updateItem(String itemId, Map<String, dynamic> fields) async {
    try {
      final response = await _dio.put('/api/quote/rateconfig/items/$itemId', data: fields);
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 7. Delete a single material item
  Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      final response = await _dio.delete('/api/quote/rateconfig/items/$itemId');
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}

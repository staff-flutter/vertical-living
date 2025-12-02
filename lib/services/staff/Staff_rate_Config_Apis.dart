import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

// Your ApiService should expose the shared Dio instance as .dio

class LabourRateConfigService {
  static final Dio _dio = ApiService.dio; // Use your global Dio instance

  static T _processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[LabourRateConfigService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  static T _handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[LabourRateConfigService] ERROR: ${error.requestOptions.method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[LabourRateConfigService] UNKNOWN: $error');
    throw error.toString();
  }

  /// 1. Get all labour categories for an organization
  static Future<List<dynamic>> getCategories(String organizationId) async {
    try {
      final res = await _dio.get('/api/quote/labour/rateconfig/categories/$organizationId');
      return _processResponse<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }

  /// 2. Get all labour items under an organization
  static Future<List<dynamic>> getItems(String organizationId) async {
    try {
      final res = await _dio.get('/api/quote/labour/rateconfig/categories/$organizationId/items');
      return _processResponse<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }

  /// 3. Get total labour salary/cost for an organization
  static Future<num> getTotalSalary(String organizationId) async {
    try {
      final res = await _dio.get('/api/quote/labour/rateconfig/categories/$organizationId/singlesalary');
      return _processResponse<num>(res, transform: (data) => data['data'] ?? 0);
    } catch (e, stack) {
      _handleError(e, stack);
      return 0;
    }
  }

  /// 4. Create a new labour category
  static Future<Map<String, dynamic>> createCategory({
    required String organizationId,
    required String name,
    required List<Map<String, dynamic>> fields,
  }) async {
    try {
      final res = await _dio.post('/api/quote/labour/rateconfig/categories', data: {
        'organizationId': organizationId,
        'name': name,
        'fields': fields,
      });
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 5. Delete a labour category and all its items
  static Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
    try {
      final res = await _dio.delete('/api/quote/labour/rateconfig/categories/$categoryId');
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 6. Create multiple labour items
  static Future<List<dynamic>> createItems({
    required String organizationId,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final res = await _dio.post('/api/quote/labour/rateconfig/categories/$organizationId/items', data: {
        'items': items,
      });
      return _processResponse<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }

  /// 7. Update a single labour item (optional)
  static Future<Map<String, dynamic>> updateItem(String itemId, Map<String, dynamic> updates) async {
    try {
      final res = await _dio.put('/api/quote/labour/rateconfig/items/$itemId', data: updates);
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 8. Delete a single labour item
  static Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      final res = await _dio.delete('/api/quote/labour/rateconfig/items/$itemId');
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }
}

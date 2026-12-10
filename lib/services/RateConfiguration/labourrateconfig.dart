import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class LabourRateConfigService {
  static final Dio _dio = ApiService.dio;

  // Helper to process and log response
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper to process errors
  T handleError<T>(Object error, [StackTrace? stackTrace]) {
    if (error is DioException) {
      if (error.response != null) {
        throw error.response?.data ?? error.message;
      } else {
        throw error.message.toString();
      }
    } else {
      throw error.toString();
    }
  }

  /// 291. Get all labour categories for an organization
  Future<List<dynamic>> getCategories(String organizationId) async {
    try {
      final response = await _dio.get(
        '/api/quote/labour/rateconfig/categories/$organizationId',
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 292. Get all labour items for a specific category under an organization
  Future<List<dynamic>> getItems(
    String organizationId,
    String categoryId,
  ) async {
    final url =
        '/api/quote/labour/rateconfig/categories/$organizationId/$categoryId/items';
    try {
      final response = await _dio.get(url);
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 293. Get total labour salary/cost for an organization (single day total)
  Future<num> getSingleSalary(String organizationId) async {
    try {
      final response = await _dio.get(
        '/api/quote/labour/rateconfig/categories/$organizationId/singlesalary',
      );
      return processResponse<num>(
        response,
        transform: (data) => data['data'] ?? 0,
      );
    } catch (e, stack) {
      handleError(e, stack);
      return 0;
    }
  }

  /// 294. Create a new labour category
  Future<Map<String, dynamic>> createCategory({
    required String organizationId,
    required String name,
    required List<Map<String, dynamic>> fields,
  }) async {
    try {
      final response = await _dio.post(
        '/api/quote/labour/rateconfig/categories',
        data: {
          'organizationId': organizationId,
          'name': name,
          'fields': fields,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 295. Delete a labour category and all its items
  Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
    try {
      final response = await _dio.delete(
        '/api/quote/labour/rateconfig/categories/$categoryId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 296. Create multiple labour items under an organization
  // Future<List<dynamic>> createItems({
  //   required String organizationId,
  //   required List<Map<String, dynamic>> items,
  // }) async {
  //   try {
  //     final response = await _dio.post(
  //       '/api/quote/labour/rateconfig/categories/$organizationId/items',
  //       data: {'items': items},
  //     );
  //     return processResponse<List<dynamic>>(
  //       response,
  //       transform: (data) => data['data'] ?? [],
  //     );
  //   } catch (e, stack) {
  //     handleError(e, stack);
  //     return [];
  //   }
  // }
  /// 296. Create multiple labour items under an organization + category
  Future<List<dynamic>> createItems({
    required String organizationId,
    required String categoryId,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final response = await _dio.post(
        '/api/quote/labour/rateconfig/categories/$organizationId/$categoryId/items',
        data: {'items': items},
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 297. Update a single labour item
  Future<Map<String, dynamic>> updateItem(
    String itemId,
    Map<String, dynamic> fields,
  ) async {
    try {
      final response = await _dio.put(
        '/api/quote/labour/rateconfig/items/$itemId',
        data: fields,
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 298. Delete a single labour item
  Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      final response = await _dio.delete(
        '/api/quote/labour/rateconfig/items/$itemId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}

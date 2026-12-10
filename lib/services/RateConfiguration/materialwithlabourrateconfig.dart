import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';

class MaterialWithLabourRateConfigService {
  static final Dio _dio = ApiService.dio;

  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    if (transform != null) return transform(response.data);
    return response.data;
  }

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

  /// 290-J. Get all material-with-labour categories for an organization
  Future<List<dynamic>> getCategories(String organizationId) async {
    try {
      final response = await _dio.get(
        '/api/quote/materialwithlabour/rateconfig/categories/$organizationId',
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

  /// 290-K. Get all items under a specific category
  Future<List<dynamic>> getItems(
    String organizationId,
    String categoryId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/quote/materialwithlabour/rateconfig/categories/$organizationId/$categoryId/items',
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

  /// 290-L. Legacy: total salary by categoryId
  Future<num> getSingleSalaryLegacy(
    String organizationId,
    String categoryId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/quote/materialwithlabour/rateconfig/categories/$organizationId/singlesalary/$categoryId',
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

  /// 290-M. Template version: total salary by category name
  Future<Map<String, dynamic>> getSingleSalaryByName(
    String organizationId,
    String categoryName,
  ) async {
    try {
      final response = await _dio.get(
        '/api/quote/materialwithlabour/rateconfig/categories/$organizationId/singlesalary',
        queryParameters: {'categoryName': categoryName},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) =>
            data is Map<String, dynamic> ? data : {'data': data},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290-N. Create a new material-with-labour category
  Future<Map<String, dynamic>> createCategory(
    Map<String, dynamic> categorySchema,
  ) async {
    try {
      final response = await _dio.post(
        '/api/quote/materialwithlabour/rateconfig/categories',
        data: categorySchema,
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

  /// 290-O. Update one description field: whatsIncluded / whatsNotIncluded / disclaimer
  /// ⚠️ Confirm the exact `field` value strings against the web app's payload.
  Future<Map<String, dynamic>> updateCategoryDescription({
    required String categoryId,
    required String field,
    required String content,
  }) async {
    try {
      final response = await _dio.put(
        '/api/quote/materialwithlabour/rateconfig/categories/$categoryId/description',
        data: {'field': field, 'content': content},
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

  /// 290-P. Delete category and its items
  Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
    try {
      final response = await _dio.delete(
        '/api/quote/materialwithlabour/rateconfig/categories/$categoryId',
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

  /// 290-Q. Create one or more items under a category
  Future<List<dynamic>> createItems({
    required String organizationId,
    required String categoryId,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final response = await _dio.post(
        '/api/quote/materialwithlabour/rateconfig/categories/$organizationId/$categoryId/items',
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

  /// 290-R. Update a single item
  Future<Map<String, dynamic>> updateItem(
    String itemId,
    Map<String, dynamic> fields,
  ) async {
    try {
      final response = await _dio.put(
        '/api/quote/materialwithlabour/rateconfig/items/$itemId',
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

  /// 290-S. Delete a single item
  Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      final response = await _dio.delete(
        '/api/quote/materialwithlabour/rateconfig/items/$itemId',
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

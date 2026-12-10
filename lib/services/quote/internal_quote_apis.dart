import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class InternalQuoteAPIs {
  static final Dio _dio = ApiService.dio;

  static T _processResponse<T>(
    Response response, {
    T Function(dynamic)? transform,
  }) {
    if (transform != null) return transform(response.data);
    return response.data;
  }

  static T _handleError<T>(Object error, [StackTrace? stack]) {
    String errorMessage = 'Unknown error occurred';

    if (error is DioException) {
      if (error.response != null) {
        final responseData = error.response?.data;
        if (responseData is Map) {
          errorMessage =
              responseData['message'] ??
              responseData['error'] ??
              'Server error';
        } else {
          errorMessage = responseData?.toString() ?? 'Server error';
        }
      } else {
        errorMessage = error.message ?? 'Network error';
      }
    } else {
      errorMessage = error.toString();
    }

    throw errorMessage;
  }

  /// 1. Create a new material quote
  static Future<Map<String, dynamic>> createQuote({
    required String organizationId,
    required dynamic projectId,
    required List<dynamic> furnitures,
    required num grandTotal,
    String? notes,
  }) async {
    try {
      String pId;
      if (projectId is Map) {
        pId = projectId['_id'];
      } else {
        pId = projectId.toString();
      }
      final res = await _dio.post(
        '/api/quote/quotegenerate/createquote/$organizationId/$pId',
        data: {
          "furnitures": furnitures,
          "grandTotal": grandTotal,
          if (notes != null) "notes": notes,
        },
      );
      return _processResponse<Map<String, dynamic>>(
        res,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 2. Edit an existing material quote
  static Future<Map<String, dynamic>> editQuote({
    required String organizationId,
    required dynamic projectId,
    required String id,
    required List<dynamic> furnitures,
    required num grandTotal,
    String? notes,
    String? quoteNo,
  }) async {
    try {
      String pId;
      if (projectId is Map) {
        pId = projectId['_id'];
      } else {
        pId = projectId.toString();
      }
      final res = await _dio.put(
        '/api/quote/quotegenerate/editquote/$organizationId/$pId/$id',
        data: {
          "furnitures": furnitures,
          "grandTotal": grandTotal,
          if (notes != null) "notes": notes,
          if (quoteNo != null) "quoteNo": quoteNo,
        },
      );
      return _processResponse<Map<String, dynamic>>(
        res,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 3. Get all material quotes (supports optional filters in params)
  static Future<List<dynamic>> getQuotes({
    required String organizationId,
    dynamic projectId,
    String? createdAt,
    String? quoteNo,
  }) async {
    try {
      String? pId;
      if (projectId is Map) {
        pId = projectId['_id'];
      } else {
        pId = projectId?.toString();
      }
      final res = await _dio.get(
        '/api/quote/quotegenerate/getquotes/$organizationId',
        queryParameters: {
          if (pId != null) "projectId": pId,
          if (createdAt != null) "createdAt": createdAt,
          if (quoteNo != null) "quoteNo": quoteNo,
        },
      );
      return _processResponse<List<dynamic>>(
        res,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }

  /// 4. Delete a material quote by ID
  static Future<bool> deleteQuote(String id) async {
    try {
      final res = await _dio.delete('/api/quote/quotegenerate/deletequote/$id');
      _processResponse(res);
      return true;
    } catch (e, stack) {
      _handleError(e, stack);
      return false;
    }
  }
}

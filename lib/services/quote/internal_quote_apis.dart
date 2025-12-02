import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class QuoteGenerateService {
  static final Dio _dio = ApiService.dio;

  static T _processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[QuoteGenerateService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  static T _handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[QuoteGenerateService] ERROR: ${error.requestOptions.method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[QuoteGenerateService] UNKNOWN: $error');
    throw error.toString();
  }

  /// 1. Create a new material quote
  static Future<Map<String, dynamic>> createQuote({
    required String organizationId,
    required String projectId,
    required List<dynamic> furnitures,
    required num grandTotal,
    String? notes,
  }) async {
    try {
      final res = await _dio.post(
        '/api/quote/quotegenerate/createquote/$organizationId/$projectId',
        data: {
          "furnitures": furnitures,
          "grandTotal": grandTotal,
          if (notes != null) "notes": notes,
        },
      );
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 2. Edit an existing material quote
  static Future<Map<String, dynamic>> editQuote({
    required String organizationId,
    required String projectId,
    required String id,
    required List<dynamic> furnitures,
    required num grandTotal,
    String? notes,
    String? quoteNo,
  }) async {
    try {
      final res = await _dio.put(
        '/api/quote/quotegenerate/editquote/$organizationId/$projectId/$id',
        data: {
          "furnitures": furnitures,
          "grandTotal": grandTotal,
          if (notes != null) "notes": notes,
          if (quoteNo != null) "quoteNo": quoteNo,
        },
      );
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 3. Get all material quotes (supports optional filters in params)
  static Future<List<dynamic>> getQuotes({
    required String organizationId,
    String? projectId,
    String? createdAt,
    String? quoteNo,
  }) async {
    try {
      final res = await _dio.get(
        '/api/quote/quotegenerate/getquotes/$organizationId',
        queryParameters: {
          if (projectId != null) "projectId": projectId,
          if (createdAt != null) "createdAt": createdAt,
          if (quoteNo != null) "quoteNo": quoteNo,
        },
      );
      return _processResponse<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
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

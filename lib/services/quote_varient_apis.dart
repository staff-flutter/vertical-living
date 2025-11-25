import 'package:dio/dio.dart';
import 'api_service_auth.dart'; // Make sure this exposes ApiService.dio

class QuoteVariantService {
  static final Dio _dio = ApiService.dio;

  static T _processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[QuoteVariantService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  static T _handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[QuoteVariantService] ERROR: ${error.requestOptions.method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[QuoteVariantService] UNKNOWN: $error');
    throw error.toString();
  }

  /// 1. Get single material quote by ID
  static Future<Map<String, dynamic>> getSingleQuote({
    required String organizationId,
    required String id,
  }) async {
    try {
      final res = await _dio.get(
        '/api/quote/quotegenerate/getquotesingle/$organizationId/$id',
      );
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 2. Get material items by category for quote
  static Future<List<dynamic>> getMaterialsByCategory({
    required String organizationId,
    required String categoryName,
  }) async {
    try {
      final res = await _dio.get(
        '/api/quote/quotegenerate/getmaterials/$organizationId/$categoryName',
      );
      return _processResponse<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }

  /// 3. Generate a PDF for a quote variant and save it
  static Future<Map<String, dynamic>> generatePdfVariant({
    required String quoteId,
    required String brandName,
    required String organizationId,
    required String projectId,
    required List<dynamic> furnitures,
    required num grandTotal,
    String? notes,
    String? templateType,
  }) async {
    try {
      final res = await _dio.post(
        '/api/quote/quotegenerate/generatepdf/$quoteId/create',
        data: {
          "brandName": brandName,
          "organizationId": organizationId,
          "projectId": projectId,
          "furnitures": furnitures,
          "grandTotal": grandTotal,
          if (notes != null) "notes": notes,
          if (templateType != null) "templateType": templateType
        },
      );
      return _processResponse<Map<String, dynamic>>(res, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  /// 4. Get all quote variants for a project
  static Future<List<dynamic>> getQuoteVariants({
    required String projectId,
  }) async {
    try {
      final res = await _dio.get(
        '/api/quote/quotegenerate/getquotepdf/quote/$projectId',
      );
      return _processResponse<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }
}

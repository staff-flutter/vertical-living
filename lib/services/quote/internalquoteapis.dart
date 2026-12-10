import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'dart:convert';

class InternalQuoteGenerateService {
  static final Dio _dio = ApiService.dio;

  // ─────────────────────────────────────────────────────────────────────────
  // 299 · POST /api/quote/quotegenerate/createmainquote
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> createMainQuote({
    required String organizationId,
    required String projectId,
    required String mainQuoteName,
    required String quoteCategory,
    required String quoteType,
  }) async {
    try {
      final response = await _dio.post(
        '/api/quote/quotegenerate/createmainquote',
        data: {
          'organizationId': organizationId,
          'projectId': projectId,
          'mainQuoteName': mainQuoteName,
          'quoteCategory': quoteCategory,
          'quoteType': quoteType,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 300 · PUT /api/quote/quotegenerate/updatemainquote/:id
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> updateMainQuote({
    required String id,
    required String projectId,
    required String mainQuoteName,
    required String quoteCategory,
    required String quoteType,
  }) async {
    try {
      final response = await _dio.put(
        '/api/quote/quotegenerate/updatemainquote/$id',
        data: {
          'projectId': projectId,
          'mainQuoteName': mainQuoteName,
          'quoteCategory': quoteCategory,
          'quoteType': quoteType,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 301 · PUT /api/quote/quotegenerate/editquote/:organizationId/:projectId/:id
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> editQuote({
    required String organizationId,
    required String projectId,
    required String id,
    required List<Map<String, dynamic>> furnitures,
    required List<Map<String, dynamic>> commonMaterials,
    List<File>? images,
    required num grandTotal,
    required num globalProfitPercent,
    String? notes,
  }) async {
    try {
      final formData = FormData();

      formData.fields.add(MapEntry('furnitures', jsonEncode(furnitures)));
      formData.fields.add(
        MapEntry('commonMaterials', jsonEncode(commonMaterials)),
      );
      // for (int i = 0; i < furnitures.length; i++) {
      //   furnitures[i].forEach((key, value) {
      //     final encoded = (value is Map || value is List)
      //         ? jsonEncode(value)
      //         : value.toString();
      //     formData.fields.add(MapEntry('furnitures[$i][$key]', encoded));
      //   });
      // }

      // for (int i = 0; i < commonMaterials.length; i++) {
      //   commonMaterials[i].forEach((key, value) {
      //     final encoded = (value is Map || value is List)
      //         ? jsonEncode(value)
      //         : value.toString();
      //     formData.fields.add(MapEntry('commonMaterials[$i][$key]', encoded));
      //   });
      // }

      if (images != null) {
        for (final file in images) {
          formData.files.add(
            MapEntry(
              'images',
              await MultipartFile.fromFile(
                file.path,
                filename: file.path.split('/').last,
              ),
            ),
          );
        }
      }

      formData.fields.add(MapEntry('grandTotal', grandTotal.toString()));
      formData.fields.add(
        MapEntry('globalProfitPercent', globalProfitPercent.toString()),
      );
      if (notes != null) {
        formData.fields.add(MapEntry('notes', notes));
      }

      final response = await _dio.put(
        '/api/quote/quotegenerate/editquote/$organizationId/$projectId/$id',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      if (e is DioException) {
        debugPrint(
          'DIO RESPONSE DATA FULL: ${e.response?.data}'.split('').join(),
        );
        // or more reliably, chunk it:
        final dataStr = e.response?.data.toString() ?? '';
        for (var i = 0; i < dataStr.length; i += 800) {
          debugPrint(
            dataStr.substring(
              i,
              i + 800 > dataStr.length ? dataStr.length : i + 800,
            ),
          );
        }
        debugPrint('DIO ERROR TYPE: ${e.type}');
        debugPrint('DIO ERROR MESSAGE: ${e.message}');
        debugPrint('DIO RESPONSE STATUS: ${e.response?.statusCode}');
        debugPrint('DIO RESPONSE DATA: ${e.response?.data}');
      } else {
        debugPrint('NON-DIO ERROR: $e');
      }
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 302 · GET /api/quote/quotegenerate/getquotes/:organizationId
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> getQuotes({
    required String organizationId,
    String? projectId,
    String? search,
    String? startDate,
    String? endDate,
    String? quoteType,
    String? createdAt,
    String? quoteNo,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (projectId != null) queryParams['projectId'] = projectId;
      if (search != null) queryParams['search'] = search;
      if (startDate != null) queryParams['startDate'] = startDate;
      if (endDate != null) queryParams['endDate'] = endDate;
      if (quoteType != null) queryParams['quoteType'] = quoteType;
      if (createdAt != null) queryParams['createdAt'] = createdAt;
      if (quoteNo != null) queryParams['quoteNo'] = quoteNo;

      final response = await _dio.get(
        '/api/quote/quotegenerate/getquotes/$organizationId',
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 303 · GET /api/quote/quotegenerate/getsinglequote/:id
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> getSingleQuote({
    required String id,
  }) async {
    try {
      final response = await _dio.get(
        '/api/quote/quotegenerate/getsinglequote/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 304 · DELETE /api/quote/quotegenerate/deletequote/:id
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> deleteQuote({
    required String id,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/quote/quotegenerate/deletequote/$id',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 305 · PUT /api/quote/quotegenerate/copyquote/:id
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> copyQuote({
    required String id,
  }) async {
    try {
      final response = await _dio.put('/api/quote/quotegenerate/copyquote/$id');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // 306 · PUT /api/quote/quotegenerate/sqftrate/update/:id
  // ─────────────────────────────────────────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> updateSqftRateQuote({
    required String id,
    required List<Map<String, dynamic>> sqftRateWork,
    required num grandTotal,
    required num globalProfitPercent,
    String? notes,
  }) async {
    try {
      final response = await _dio.put(
        '/api/quote/quotegenerate/sqftrate/update/$id',
        data: {
          'sqftRateWork': sqftRateWork,
          'grandTotal': grandTotal,
          'globalProfitPercent': globalProfitPercent,
          if (notes != null) 'notes': notes,
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }
}

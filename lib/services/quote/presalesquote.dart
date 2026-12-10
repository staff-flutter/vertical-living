// // import 'package:dio/dio.dart';
// // import '../core/api_service_auth.dart';

// // class PreSalesQuoteAPIs {
// //   static final Dio _dio = ApiService.dio;

// //   // ─── Response & Error helpers (same pattern as InternalQuoteAPIs) ────────

// //   static T _processResponse<T>(
// //     Response response, {
// //     T Function(dynamic)? transform,
// //   }) {
// //     if (transform != null) return transform(response.data);
// //     return response.data;
// //   }

// //   static T _handleError<T>(Object error, [StackTrace? stack]) {
// //     String errorMessage = 'Unknown error occurred';

// //     if (error is DioException) {
// //       if (error.response != null) {
// //         final responseData = error.response?.data;
// //         if (responseData is Map) {
// //           errorMessage =
// //               responseData['message'] ??
// //               responseData['error'] ??
// //               'Server error';
// //         } else {
// //           errorMessage = responseData?.toString() ?? 'Server error';
// //         }
// //       } else {
// //         errorMessage = error.message ?? 'Network error';
// //       }
// //     } else {
// //       errorMessage = error.toString();
// //     }

// //     throw errorMessage;
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #315  POST /api/quote/presales/createmainquote
// //   //       Create initial pre-sales quote
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> createMainQuote({
// //     required String organizationId,
// //     required String mainQuoteName,
// //   }) async {
// //     try {
// //       final res = await _dio.post(
// //         '/api/quote/presales/createmainquote',
// //         data: {
// //           'organizationId': organizationId,
// //           'mainQuoteName': mainQuoteName,
// //         },
// //       );
// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #316  PUT /api/quote/presales/updatemainquote/:quoteId
// //   //       Update pre-sales quote name only
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> updateMainQuoteName({
// //     required String quoteId,
// //     required String mainQuoteName,
// //   }) async {
// //     try {
// //       final res = await _dio.put(
// //         '/api/quote/presales/updatemainquote/$quoteId',
// //         data: {'mainQuoteName': mainQuoteName},
// //       );
// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #317  GET /api/quote/presales/getall
// //   //       Get all pre-sales quotes with filters & pagination
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> getAllQuotes({
// //     required String organizationId,
// //     String? search,
// //     String? status,
// //     int page = 1,
// //     int limit = 10,
// //     String? startDate,
// //     String? endDate,
// //   }) async {
// //     try {
// //       final res = await _dio.get(
// //         '/api/quote/presales/getall',
// //         queryParameters: {
// //           'organizationId': organizationId,
// //           'page': page,
// //           'limit': limit,
// //           if (search != null && search.isNotEmpty) 'search': search,
// //           if (status != null && status.isNotEmpty) 'status': status,
// //           if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
// //           if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
// //         },
// //       );
// //       // Returns both the list and pagination meta
// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => {
// //           'quotes': data['data'] ?? [],
// //           'total': data['total'] ?? 0,
// //           'page': data['page'] ?? page,
// //           'limit': data['limit'] ?? limit,
// //         },
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {'quotes': [], 'total': 0, 'page': 1, 'limit': limit};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #318  GET /api/quote/presales/single/:quoteId
// //   //       Get a single pre-sales quote
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> getSingleQuote({
// //     required String quoteId,
// //   }) async {
// //     try {
// //       final res = await _dio.get('/api/quote/presales/single/$quoteId');
// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #319  PUT /api/quote/presales/update/:quoteId
// //   //       Full update: config, pricing, status
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> updateQuote({
// //     required String quoteId,
// //     required String organizationId,
// //     Map<String, dynamic>? clientData,
// //     String? projectDetails,
// //     num? carpetArea,
// //     String? purpose,
// //     String? bhk,
// //     String? finishTier,
// //     Map<String, dynamic>? config,
// //     num? totalAmount,
// //     String? status,
// //     String? globalDimType,
// //     num? globalProfitPercentage,
// //   }) async {
// //     try {
// //       final res = await _dio.put(
// //         '/api/quote/presales/update/$quoteId',
// //         data: {
// //           'organizationId': organizationId,
// //           if (clientData != null) 'clientData': clientData,
// //           if (projectDetails != null) 'projectDetails': projectDetails,
// //           if (carpetArea != null) 'carpetArea': carpetArea,
// //           if (purpose != null) 'purpose': purpose,
// //           if (bhk != null) 'bhk': bhk,
// //           if (finishTier != null) 'finishTier': finishTier,
// //           if (config != null) 'config': config,
// //           if (totalAmount != null) 'totalAmount': totalAmount,
// //           if (status != null) 'status': status,
// //           if (globalDimType != null) 'globalDimType': globalDimType,
// //           if (globalProfitPercentage != null)
// //             'globalProfitPercentage': globalProfitPercentage,
// //         },
// //       );
// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #320  PUT /api/quote/presales/update/quotepdfdetails/:quoteId
// //   //       Update PDF details + optional file uploads (multipart/form-data)
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> updateQuotePDFDetails({
// //     required String quoteId,
// //     String? clientDataTextArea,
// //     String? projectDetailsTextArea,
// //     String? whatsIncluded,
// //     String? whatsNotIncluded,
// //     String? whatIsFree,
// //     String? termsAndConditions,
// //     String? disclaimer,
// //     String? brandlist,
// //     Map<String, dynamic>? processedConfig,
// //     List<String>? filePaths, // local file paths for upload
// //   }) async {
// //     try {
// //       final formData = FormData();

// //       // ── Text fields ──────────────────────────────────────
// //       if (clientDataTextArea != null) {
// //         formData.fields.add(MapEntry('clientDataTextArea', clientDataTextArea));
// //       }
// //       if (projectDetailsTextArea != null) {
// //         formData.fields.add(
// //           MapEntry('projectDetailsTextArea', projectDetailsTextArea),
// //         );
// //       }
// //       if (whatsIncluded != null) {
// //         formData.fields.add(MapEntry('whatsIncluded', whatsIncluded));
// //       }
// //       if (whatsNotIncluded != null) {
// //         formData.fields.add(MapEntry('whatsNotIncluded', whatsNotIncluded));
// //       }
// //       if (whatIsFree != null) {
// //         formData.fields.add(MapEntry('whatIsFree', whatIsFree));
// //       }
// //       if (termsAndConditions != null) {
// //         formData.fields.add(MapEntry('TermsAndConditions', termsAndConditions));
// //       }
// //       if (disclaimer != null) {
// //         formData.fields.add(MapEntry('disclaimer', disclaimer));
// //       }
// //       if (brandlist != null) {
// //         formData.fields.add(MapEntry('brandlist', brandlist));
// //       }
// //       if (processedConfig != null) {
// //         formData.fields.add(
// //           MapEntry('processedConfig', processedConfig.toString()),
// //         );
// //       }

// //       // ── File attachments ─────────────────────────────────
// //       if (filePaths != null && filePaths.isNotEmpty) {
// //         for (final path in filePaths) {
// //           formData.files.add(
// //             MapEntry('files[]', await MultipartFile.fromFile(path)),
// //           );
// //         }
// //       }

// //       final res = await _dio.put(
// //         '/api/quote/presales/update/quotepdfdetails/$quoteId',
// //         data: formData,
// //         options: Options(contentType: 'multipart/form-data'),
// //       );

// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #321  DELETE /api/quote/presales/delete/:quoteId
// //   //       Delete a pre-sales quote
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<bool> deleteQuote(String quoteId) async {
// //     try {
// //       final res = await _dio.delete('/api/quote/presales/delete/$quoteId');
// //       _processResponse(res);
// //       return true;
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return false;
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #322  PUT /api/quote/presales/clone/:quoteId
// //   //       Clone an existing pre-sales quote
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<Map<String, dynamic>> cloneQuote({
// //     required String quoteId,
// //   }) async {
// //     try {
// //       final res = await _dio.put('/api/quote/presales/clone/$quoteId');
// //       return _processResponse<Map<String, dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   // ─────────────────────────────────────────────────────────────────────────
// //   // #323  GET /api/quote/quotegenerate/getmaterials/:orgId/:categoryName
// //   //       Get brand/material items by category
// //   // ─────────────────────────────────────────────────────────────────────────
// //   static Future<List<dynamic>> getMaterialsByCategory({
// //     required String organizationId,
// //     required String categoryName,
// //   }) async {
// //     try {
// //       final encodedCategory = Uri.encodeComponent(categoryName);
// //       final res = await _dio.get(
// //         '/api/quote/quotegenerate/getmaterials/$organizationId/$encodedCategory',
// //       );
// //       return _processResponse<List<dynamic>>(
// //         res,
// //         transform: (data) => data['data'] ?? [],
// //       );
// //     } catch (e, stack) {
// //       _handleError(e, stack);
// //       return [];
// //     }
// //   }
// // }
// import 'package:dio/dio.dart';
// import '../core/api_service_auth.dart';

// class PreSalesQuoteAPIs {
//   static final Dio _dio = ApiService.dio;

//   // ─── Response & Error helpers (same pattern as InternalQuoteAPIs) ────────

//   static T _processResponse<T>(
//     Response response, {
//     T Function(dynamic)? transform,
//   }) {
//     if (transform != null) return transform(response.data);
//     return response.data;
//   }

//   static T _handleError<T>(Object error, [StackTrace? stack]) {
//     String errorMessage = 'Unknown error occurred';

//     if (error is DioException) {
//       if (error.response != null) {
//         final responseData = error.response?.data;
//         if (responseData is Map) {
//           errorMessage =
//               responseData['message'] ??
//               responseData['error'] ??
//               'Server error';
//         } else {
//           errorMessage = responseData?.toString() ?? 'Server error';
//         }
//       } else {
//         errorMessage = error.message ?? 'Network error';
//       }
//     } else {
//       errorMessage = error.toString();
//     }

//     throw errorMessage;
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #315  POST /api/quote/presales/createmainquote
//   //       Create initial pre-sales quote
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> createMainQuote({
//     required String organizationId,
//     required String mainQuoteName,
//   }) async {
//     try {
//       final res = await _dio.post(
//         '/api/quote/presales/createmainquote',
//         data: {
//           'organizationId': organizationId,
//           'mainQuoteName': mainQuoteName,
//         },
//       );
//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #316  PUT /api/quote/presales/updatemainquote/:quoteId
//   //       Update pre-sales quote name only
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> updateMainQuoteName({
//     required String quoteId,
//     required String mainQuoteName,
//   }) async {
//     try {
//       final res = await _dio.put(
//         '/api/quote/presales/updatemainquote/$quoteId',
//         data: {'mainQuoteName': mainQuoteName},
//       );
//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #317  GET /api/quote/presales/getall
//   //       Get all pre-sales quotes with filters & pagination
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> getAllQuotes({
//     required String organizationId,
//     String? search,
//     String? status,
//     int page = 1,
//     int limit = 10,
//     String? startDate,
//     String? endDate,
//   }) async {
//     try {
//       final res = await _dio.get(
//         '/api/quote/presales/getall',
//         queryParameters: {
//           'organizationId': organizationId,
//           'page': page,
//           'limit': limit,
//           if (search != null && search.isNotEmpty) 'search': search,
//           if (status != null && status.isNotEmpty) 'status': status,
//           if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
//           if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
//         },
//       );
//       // Returns both the list and pagination meta
//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => {
//           'quotes': data['data'] ?? [],
//           'total': data['total'] ?? 0,
//           'page': data['page'] ?? page,
//           'limit': data['limit'] ?? limit,
//         },
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {'quotes': [], 'total': 0, 'page': 1, 'limit': limit};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #318  GET /api/quote/presales/single/:quoteId
//   //       Get a single pre-sales quote
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> getSingleQuote({
//     required String quoteId,
//   }) async {
//     try {
//       final res = await _dio.get('/api/quote/presales/single/$quoteId');
//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #319  PUT /api/quote/presales/update/:quoteId
//   //       Full update: config, pricing, status
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> updateQuote({
//     required String quoteId,
//     required String organizationId,
//     Map<String, dynamic>? clientData,
//     Map<String, dynamic>? projectDetails,
//     num? carpetArea,
//     String? purpose,
//     String? bhk,
//     String? finishTier,
//     Map<String, dynamic>? config,
//     num? totalAmount,
//     String? status,
//     String? globalDimType,
//     num? globalProfitPercentage,
//   }) async {
//     try {
//       final res = await _dio.put(
//         '/api/quote/presales/update/$quoteId',
//         data: {
//           'organizationId': organizationId,
//           if (clientData != null) 'clientData': clientData,
//           if (projectDetails != null) 'projectDetails': projectDetails,
//           if (carpetArea != null) 'carpetArea': carpetArea,
//           if (purpose != null) 'purpose': purpose,
//           if (bhk != null) 'bhk': bhk,
//           if (finishTier != null) 'finishTier': finishTier,
//           if (config != null) 'config': config,
//           if (totalAmount != null) 'totalAmount': totalAmount,
//           if (status != null) 'status': status,
//           if (globalDimType != null) 'globalDimType': globalDimType,
//           if (globalProfitPercentage != null)
//             'globalProfitPercentage': globalProfitPercentage,
//         },
//       );
//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #320  PUT /api/quote/presales/update/quotepdfdetails/:quoteId
//   //       Update PDF details + optional file uploads (multipart/form-data)
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> updateQuotePDFDetails({
//     required String quoteId,
//     String? clientDataTextArea,
//     String? projectDetailsTextArea,
//     String? whatsIncluded,
//     String? whatsNotIncluded,
//     String? whatIsFree,
//     String? termsAndConditions,
//     String? disclaimer,
//     String? brandlist,
//     Map<String, dynamic>? processedConfig,
//     List<String>? filePaths, // local file paths for upload
//   }) async {
//     try {
//       final formData = FormData();

//       // ── Text fields ──────────────────────────────────────
//       if (clientDataTextArea != null) {
//         formData.fields.add(MapEntry('clientDataTextArea', clientDataTextArea));
//       }
//       if (projectDetailsTextArea != null) {
//         formData.fields.add(
//           MapEntry('projectDetailsTextArea', projectDetailsTextArea),
//         );
//       }
//       if (whatsIncluded != null) {
//         formData.fields.add(MapEntry('whatsIncluded', whatsIncluded));
//       }
//       if (whatsNotIncluded != null) {
//         formData.fields.add(MapEntry('whatsNotIncluded', whatsNotIncluded));
//       }
//       if (whatIsFree != null) {
//         formData.fields.add(MapEntry('whatIsFree', whatIsFree));
//       }
//       if (termsAndConditions != null) {
//         formData.fields.add(MapEntry('TermsAndConditions', termsAndConditions));
//       }
//       if (disclaimer != null) {
//         formData.fields.add(MapEntry('disclaimer', disclaimer));
//       }
//       if (brandlist != null) {
//         formData.fields.add(MapEntry('brandlist', brandlist));
//       }
//       if (processedConfig != null) {
//         formData.fields.add(
//           MapEntry('processedConfig', processedConfig.toString()),
//         );
//       }

//       // ── File attachments ─────────────────────────────────
//       if (filePaths != null && filePaths.isNotEmpty) {
//         for (final path in filePaths) {
//           formData.files.add(
//             MapEntry('files[]', await MultipartFile.fromFile(path)),
//           );
//         }
//       }

//       final res = await _dio.put(
//         '/api/quote/presales/update/quotepdfdetails/$quoteId',
//         data: formData,
//         options: Options(contentType: 'multipart/form-data'),
//       );

//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #321  DELETE /api/quote/presales/delete/:quoteId
//   //       Delete a pre-sales quote
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<bool> deleteQuote(String quoteId) async {
//     try {
//       final res = await _dio.delete('/api/quote/presales/delete/$quoteId');
//       _processResponse(res);
//       return true;
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return false;
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #322  PUT /api/quote/presales/clone/:quoteId
//   //       Clone an existing pre-sales quote
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<Map<String, dynamic>> cloneQuote({
//     required String quoteId,
//   }) async {
//     try {
//       final res = await _dio.put('/api/quote/presales/clone/$quoteId');
//       return _processResponse<Map<String, dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return {};
//     }
//   }

//   // ─────────────────────────────────────────────────────────────────────────
//   // #323  GET /api/quote/quotegenerate/getmaterials/:orgId/:categoryName
//   //       Get brand/material items by category
//   // ─────────────────────────────────────────────────────────────────────────
//   static Future<List<dynamic>> getMaterialsByCategory({
//     required String organizationId,
//     required String categoryName,
//   }) async {
//     try {
//       final encodedCategory = Uri.encodeComponent(categoryName);
//       final res = await _dio.get(
//         '/api/quote/quotegenerate/getmaterials/$organizationId/$encodedCategory',
//       );
//       return _processResponse<List<dynamic>>(
//         res,
//         transform: (data) => data['data'] ?? [],
//       );
//     } catch (e, stack) {
//       _handleError(e, stack);
//       return [];
//     }
//   }
// }
import 'dart:convert';

import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';

class PreSalesQuoteAPIs {
  static final Dio _dio = ApiService.dio;

  // ─── Response & Error helpers (same pattern as InternalQuoteAPIs) ────────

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
      // ── TEMP DEBUG: print the real backend response ──────
      // ignore: avoid_print
      print(
        '=== Dio error on ${error.requestOptions.method} ${error.requestOptions.path} ===',
      );
      // ignore: avoid_print
      print('Status code: ${error.response?.statusCode}');
      // ignore: avoid_print
      print('Response data: ${error.response?.data}');
      // ignore: avoid_print
      print('Request data sent: ${error.requestOptions.data}');
      // ───────────────────────────────────────────────────────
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

  // ─────────────────────────────────────────────────────────────────────────
  // #315  POST /api/quote/presales/createmainquote
  //       Create initial pre-sales quote
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> createMainQuote({
    required String organizationId,
    required String mainQuoteName,
  }) async {
    try {
      final res = await _dio.post(
        '/api/quote/presales/createmainquote',
        data: {
          'organizationId': organizationId,
          'mainQuoteName': mainQuoteName,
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

  // ─────────────────────────────────────────────────────────────────────────
  // #316  PUT /api/quote/presales/updatemainquote/:quoteId
  //       Update pre-sales quote name only
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> updateMainQuoteName({
    required String quoteId,
    required String mainQuoteName,
  }) async {
    try {
      final res = await _dio.put(
        '/api/quote/presales/updatemainquote/$quoteId',
        data: {'mainQuoteName': mainQuoteName},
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

  // ─────────────────────────────────────────────────────────────────────────
  // #317  GET /api/quote/presales/getall
  //       Get all pre-sales quotes with filters & pagination
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getAllQuotes({
    required String organizationId,
    String? search,
    String? status,
    int page = 1,
    int limit = 10,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final res = await _dio.get(
        '/api/quote/presales/getall',
        queryParameters: {
          'organizationId': organizationId,
          'page': page,
          'limit': limit,
          if (search != null && search.isNotEmpty) 'search': search,
          if (status != null && status.isNotEmpty) 'status': status,
          if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
          if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
        },
      );
      // Returns both the list and pagination meta
      return _processResponse<Map<String, dynamic>>(
        res,
        transform: (data) => {
          'quotes': data['data'] ?? [],
          'total': data['total'] ?? 0,
          'page': data['page'] ?? page,
          'limit': data['limit'] ?? limit,
        },
      );
    } catch (e, stack) {
      _handleError(e, stack);
      return {'quotes': [], 'total': 0, 'page': 1, 'limit': limit};
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // #318  GET /api/quote/presales/single/:quoteId
  //       Get a single pre-sales quote
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getSingleQuote({
    required String quoteId,
  }) async {
    try {
      final res = await _dio.get('/api/quote/presales/single/$quoteId');
      return _processResponse<Map<String, dynamic>>(
        res,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // #319  PUT /api/quote/presales/update/:quoteId
  //       Full update: config, pricing, status
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> updateQuote({
    required String quoteId,
    required String organizationId,
    Map<String, dynamic>? clientData,
    String? projectDetails,
    num? carpetArea,
    String? purpose,
    String? bhk,
    String? finishTier,
    Map<String, dynamic>? config,
    num? totalAmount,
    String? status,
    String? globalDimType,
    num? globalProfitPercentage,
  }) async {
    try {
      final res = await _dio.put(
        '/api/quote/presales/update/$quoteId',
        data: {
          'organizationId': organizationId,
          if (clientData != null) 'clientData': clientData,
          if (projectDetails != null) 'projectDetails': projectDetails,
          if (carpetArea != null) 'carpetArea': carpetArea,
          if (purpose != null) 'purpose': purpose,
          if (bhk != null) 'bhk': bhk,
          if (finishTier != null) 'finishTier': finishTier,
          if (config != null) 'config': config,
          if (totalAmount != null) 'totalAmount': totalAmount,
          if (status != null) 'status': status,
          if (globalDimType != null) 'globalDimType': globalDimType,
          if (globalProfitPercentage != null)
            'globalProfitPercentage': globalProfitPercentage,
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

  // ─────────────────────────────────────────────────────────────────────────
  // #320  PUT /api/quote/presales/update/quotepdfdetails/:quoteId
  //       Update PDF details + optional file uploads (multipart/form-data)
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> updateQuotePDFDetails({
    required String quoteId,
    String? clientDataTextArea,
    String? projectDetailsTextArea,
    String? whatsIncluded,
    String? whatsNotIncluded,
    String? whatIsFree,
    String? termsAndConditions,
    String? disclaimer,
    String? brandlist,
    Map<String, dynamic>? processedConfig,
    List<String>? filePaths, // local file paths for upload
  }) async {
    try {
      final formData = FormData();

      // ── Text fields ──────────────────────────────────────
      if (clientDataTextArea != null) {
        formData.fields.add(MapEntry('clientDataTextArea', clientDataTextArea));
      }
      if (projectDetailsTextArea != null) {
        formData.fields.add(
          MapEntry('projectDetailsTextArea', projectDetailsTextArea),
        );
      }
      if (whatsIncluded != null) {
        formData.fields.add(MapEntry('whatsIncluded', whatsIncluded));
      }
      if (whatsNotIncluded != null) {
        formData.fields.add(MapEntry('whatsNotIncluded', whatsNotIncluded));
      }
      if (whatIsFree != null) {
        formData.fields.add(MapEntry('whatIsFree', whatIsFree));
      }
      if (termsAndConditions != null) {
        formData.fields.add(MapEntry('TermsAndConditions', termsAndConditions));
      }
      if (disclaimer != null) {
        formData.fields.add(MapEntry('disclaimer', disclaimer));
      }
      if (brandlist != null) {
        formData.fields.add(MapEntry('brandlist', brandlist));
      }
      // ── FIX: was processedConfig.toString() — that produces Dart's
      // debug-string format (e.g. {key: value, list: [Instance of 'X']}),
      // NOT valid JSON. The backend's JSON.parse() then chokes on the
      // first unquoted bareword it hits. jsonEncode() produces real JSON.
      if (processedConfig != null) {
        formData.fields.add(
          MapEntry('processedConfig', jsonEncode(processedConfig)),
        );
      }

      // ── File attachments ─────────────────────────────────
      if (filePaths != null && filePaths.isNotEmpty) {
        for (final path in filePaths) {
          formData.files.add(
            MapEntry('files[]', await MultipartFile.fromFile(path)),
          );
        }
      }

      final res = await _dio.put(
        '/api/quote/presales/update/quotepdfdetails/$quoteId',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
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

  // ─────────────────────────────────────────────────────────────────────────
  // #321  DELETE /api/quote/presales/delete/:quoteId
  //       Delete a pre-sales quote
  // ─────────────────────────────────────────────────────────────────────────
  static Future<bool> deleteQuote(String quoteId) async {
    try {
      final res = await _dio.delete('/api/quote/presales/delete/$quoteId');
      _processResponse(res);
      return true;
    } catch (e, stack) {
      _handleError(e, stack);
      return false;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // #322  PUT /api/quote/presales/clone/:quoteId
  //       Clone an existing pre-sales quote
  // ─────────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> cloneQuote({
    required String quoteId,
  }) async {
    try {
      final res = await _dio.put('/api/quote/presales/clone/$quoteId');
      return _processResponse<Map<String, dynamic>>(
        res,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      _handleError(e, stack);
      return {};
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // #323  GET /api/quote/quotegenerate/getmaterials/:orgId/:categoryName
  //       Get brand/material items by category
  // ─────────────────────────────────────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getMaterialsByCategory({
    required String organizationId,
    required String categoryName,
  }) async {
    try {
      final encodedCategory = Uri.encodeComponent(categoryName);
      final res = await _dio.get(
        '/api/quote/quotegenerate/getmaterials/$organizationId/$encodedCategory',
      );
      final list = _processResponse<List<dynamic>>(
        res,
        transform: (data) => data['data'] ?? [],
      );
      // Keep the FULL map per brand (id, name, data, cost, thickness, etc.)
      // instead of collapsing to just a name string.
      return list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e, stack) {
      _handleError(e, stack);
      return [];
    }
  }
}

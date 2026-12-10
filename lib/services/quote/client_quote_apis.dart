// import 'package:dio/dio.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// class ClientQuoteApis {
//   static final Dio _dio = ApiService.dio;

//   static Future<Map<String, dynamic>> _handleResponse(Future<Response> request) async {
//     try {
//       final response = await request;
//       if (response.data['ok'] == true) {
//         return response.data;
//       } else {
//         throw response.data['message'] ?? 'API error';
//       }
//     } on DioException catch (e) {
//       throw e.response?.data['message'] ?? e.message ?? 'Network error';
//     }
//   }

//   static Future<Map<String, dynamic>> getAllClientQuotes(
//     String organizationId, {
//     String? projectId,
//     String? quoteNo,
//     String? createdAt,
//   }) async {
//     final query = <String, String>{};
//     if (projectId != null && projectId.isNotEmpty) query['projectId'] = projectId;
//     if (quoteNo != null && quoteNo.isNotEmpty) query['quoteNo'] = quoteNo;
//     if (createdAt != null && createdAt.isNotEmpty) query['createdAt'] = createdAt;

//     return _handleResponse(
//       _dio.get(
//         '/api/quote/quotegenerate/getallquotevarients/$organizationId',
//         queryParameters: query.isEmpty ? null : query,
//       ),
//     );
//   }

//   static Future<Map<String, dynamic>> getSingleClientQuote(
//       String organizationId, String id) async {
//     return _handleResponse(
//       _dio.get('/api/quote/quotegenerate/getsingleclientquote/$organizationId/$id'),
//     );
//   }

//   static Future<Map<String, dynamic>> storeToPaymentStage(
//       String organizationId, String id) async {
//     return _handleResponse(
//       _dio.put('/api/quote/quotegenerate/storetopaymentstage/$organizationId/$id', data: {}),
//     );
//   }
// }
import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ClientQuoteApis {
  static final Dio _dio = ApiService.dio;

  static Future<Map<String, dynamic>> _handleResponse(
    Future<Response> request,
  ) async {
    try {
      final response = await request;
      if (response.data['ok'] == true) {
        return response.data;
      } else {
        throw response.data['message'] ?? 'API error';
      }
    } on DioException catch (e) {
      throw e.response?.data['message'] ?? e.message ?? 'Network error';
    }
  }

  // 307 — Get all client quote variants for an organization
  static Future<Map<String, dynamic>> getAllClientQuotes(
    String organizationId, {
    String? projectId,
    String? quoteNo,
    String? createdAt,
  }) async {
    final query = <String, String>{};
    if (projectId != null && projectId.isNotEmpty)
      query['projectId'] = projectId;
    if (quoteNo != null && quoteNo.isNotEmpty) query['quoteNo'] = quoteNo;
    if (createdAt != null && createdAt.isNotEmpty)
      query['createdAt'] = createdAt;

    return _handleResponse(
      _dio.get(
        '/api/quote/quotegenerate/v1/getallquotevarients/$organizationId',
        queryParameters: query.isEmpty ? null : query,
      ),
    );
  }

  // 308 — Get single client quote by ID
  static Future<Map<String, dynamic>> getSingleClientQuote(
    String organizationId,
    String id,
  ) async {
    return _handleResponse(
      _dio.get(
        '/api/quote/quotegenerate/getsingleclientquote/$organizationId/$id',
      ),
    );
  }

  // 309 — Send selected quote to payment stage
  static Future<Map<String, dynamic>> storeToPaymentStage(
    String organizationId,
    String id,
  ) async {
    return _handleResponse(
      _dio.put(
        '/api/quote/quotegenerate/storetopaymentstage/$organizationId/$id',
        data: {},
      ),
    );
  }

  // 310 — Get all client quotes for a project (dropdown)
  static Future<Map<String, dynamic>> getClientQuotesDropdown(
    String organizationId,
    String projectId,
  ) async {
    return _handleResponse(
      _dio.get(
        '/api/quote/quotegenerate/getallclientquote/dropdown/$organizationId/$projectId',
      ),
    );
  }

  // 311 — Create order material from a quote
  static Future<Map<String, dynamic>> createOrderMaterial(
    String quoteId,
  ) async {
    return _handleResponse(
      _dio.post(
        '/api/quote/quotegenerate/extract/createordermaterial/$quoteId',
      ),
    );
  }

  // 312 — Generate PDF for quote (type 1, 2, 3; type 4 prints UI directly)
  static Future<Map<String, dynamic>> generateClientQuotePdf(
    String projectId,
    String quoteId,
  ) async {
    return _handleResponse(
      _dio.put(
        '/api/quote/quotegenerate/clientquote/generatepdf/$projectId/$quoteId',
      ),
    );
  }

  // 313 — Delete a quote
  static Future<Map<String, dynamic>> deleteQuote(String quoteId) async {
    return _handleResponse(
      _dio.delete('/api/quote/quotegenerate/delete/$quoteId'),
    );
  }

  // 314 — Update type-4 quote (disclaimer, dimensions, furniture, etc.)
  static Future<Map<String, dynamic>> updateType4Quote(
    String quoteId, {
    required String clientDetails,
    required String projectDetails,
    required String whatsIncluded,
    required String whatsNotIncluded,
    required String whatIsFree,
    required String termsAndConditions,
    required String disclaimer,
    required String brandlist,
    required List<Map<String, dynamic>> furnitureUpdates,
    // Each map must contain: { '_id': String, 'dimention': String, 'scopeOfWork': String }
  }) async {
    return _handleResponse(
      _dio.put(
        '/api/quote/quotegenerate/$quoteId/update',
        data: {
          'clientDetails': clientDetails,
          'projectDetails': projectDetails,
          'whatsIncluded': whatsIncluded,
          'whatsNotIncluded': whatsNotIncluded,
          'whatIsFree': whatIsFree,
          'TermsAndConditions': termsAndConditions,
          'disclaimer': disclaimer,
          'brandlist': brandlist,
          'furnitureUpdates': furnitureUpdates,
        },
      ),
    );
  }
}

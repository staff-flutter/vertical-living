import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ClientQuoteApis {
  static final Dio _dio = ApiService.dio;

  static Future<Map<String, dynamic>> _handleResponse(Future<Response> request) async {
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

  static Future<Map<String, dynamic>> getAllClientQuotes(
    String organizationId, {
    String? projectId,
    String? quoteNo,
    String? createdAt,
  }) async {
    final query = <String, String>{};
    if (projectId != null && projectId.isNotEmpty) query['projectId'] = projectId;
    if (quoteNo != null && quoteNo.isNotEmpty) query['quoteNo'] = quoteNo;
    if (createdAt != null && createdAt.isNotEmpty) query['createdAt'] = createdAt;

    return _handleResponse(
      _dio.get(
        '/api/quote/quotegenerate/getallquotevarients/$organizationId',
        queryParameters: query.isEmpty ? null : query,
      ),
    );
  }

  static Future<Map<String, dynamic>> getSingleClientQuote(
      String organizationId, String id) async {
    return _handleResponse(
      _dio.get('/api/quote/quotegenerate/getsingleclientquote/$organizationId/$id'),
    );
  }

  static Future<Map<String, dynamic>> storeToPaymentStage(
      String organizationId, String id) async {
    return _handleResponse(
      _dio.put('/api/quote/quotegenerate/storetopaymentstage/$organizationId/$id', data: {}),
    );
  }
}

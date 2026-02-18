import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class QuoteVariantApi {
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

  static Future<Map<String, dynamic>> getSingleQuote(String organizationId, String id) async {
    return _handleResponse(
      _dio.get('/api/quote/quotegenerate/getquotesingle/$organizationId/$id'),
    );
  }

  static Future<Map<String, dynamic>> getMaterialItems(String organizationId, String categoryName) async {
    return _handleResponse(
      _dio.get('/api/quote/quotegenerate/getmaterials/$organizationId/$categoryName'),
    );
  }

  static Future<Map<String, dynamic>> getSingleLabourSalary(String organizationId) async {
    return _handleResponse(
      _dio.get('/api/quote/labour/rateconfig/categories/$organizationId/singlesalary'),
    );
  }

  static Future<Map<String, dynamic>> generatePdf(String quoteId, Map<String, dynamic> data) async {
    return _handleResponse(
      _dio.post('/api/quote/quotegenerate/generatepdf/$quoteId/create', data: data),
    );
  }

  static Future<Map<String, dynamic>> getProjectQuotes(String projectId) async {
    return _handleResponse(
      _dio.get('/api/quote/quotegenerate/getquotepdf/quote/$projectId'),
    );
  }
  
  static Future<Map<String, dynamic>> getAllQuotes(String organizationId, {String? projectId}) async {
    return _handleResponse(
      _dio.get(
        '/api/quote/quotegenerate/getquotes/$organizationId',
        queryParameters: projectId != null ? {'projectId': projectId} : {},
      ),
    );
  }

  static Future<Map<String, dynamic>> deleteQuote(String quoteId) async {
    return _handleResponse(
      _dio.delete('/api/quote/quotegenerate/deletequote/$quoteId'),
    );
  }

  static Future<Map<String, dynamic>> getProjects(String organizationId) async {
    return _handleResponse(
      _dio.get('/api/project/getprojects/$organizationId'),
    );
  }
}

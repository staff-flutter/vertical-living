import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ShortlistedDesignService {
  final Dio dio;
  ShortlistedDesignService(this.dio);

  // GET /api/shortlisteddesign/getshortlisteddesigns/:projectId
  Future<Response> getShortlistedDesigns(String projectId) async {
    return dio.get('/api/shortlisteddesign/getshortlisteddesigns/$projectId');
  }

  // GET /api/shortlisteddesign/getsiteimages/:projectId
  Future<Response> getSiteImages(String projectId) async {
    return dio.get('/api/shortlisteddesign/getsiteimages/$projectId');
  }

  // POST /api/shortlisteddesign/upload/:projectId
  Future<Response> uploadSelections({
    required String projectId,
    required List<Map<String, dynamic>>
    selections, // payload format: see doc in your spec
  }) async {
    return dio.post(
      '/api/shortlisteddesign/upload/$projectId',
      data: {'selections': selections},
    );
  }

  // GET /api/shortlisteddesign/getreferencedesigns/:organizationId?tags=
  Future<Response> getReferenceLibrary({
    required String organizationId,
    String? tagsCsv,
  }) async {
    final path = '/api/shortlisteddesign/getreferencedesigns/$organizationId';
    final query = tagsCsv != null && tagsCsv.isNotEmpty
        ? {'tags': tagsCsv}
        : null;
    return dio.get(path, queryParameters: query);
  }

  // GET /api/shortlisteddesign/getsuggestedtags?q=
  Future<Response> getSuggestedTags(String q) async {
    return dio.get(
      '/api/shortlisteddesign/getsuggestedtags',
      queryParameters: {'q': q},
    );
  }

  // DELETE /api/shortlisteddesign/deletepdf/:id
  Future<Response> deletePdf(String id) async {
    return dio.delete('/api/shortlisteddesign/deletepdf/$id');
  }
}

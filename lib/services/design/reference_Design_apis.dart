import 'package:dio/dio.dart';

class ReferenceDesignService {
  final Dio dio;
  ReferenceDesignService(this.dio);

  // POST /api/shortlist/referencedesign/:organizationId/uploaddesign
  Future<Response> uploadReferenceImages({
    required String organizationId,
    required List<MultipartFile> files,
    List<String>? tags,
  }) async {
    try {
      final formData = FormData.fromMap({
        'files': files,
        if (tags != null && tags.isNotEmpty) 'tags': tags,
      });
      return await dio.post(
        '/api/shortlist/referencedesign/$organizationId/uploaddesign',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Failed to upload images');
    }
  }

  // GET /api/shortlist/referencedesign/getdesigns/:organizationId
  Future<Response> getReferenceImages({required String organizationId}) async {
    try {
      return await dio.get('/api/shortlist/referencedesign/getdesigns/$organizationId');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Failed to load images');
    }
  }

  // DELETE /api/shortlist/referencedesign/deletedesign/:organizationId/:imageId
  Future<Response> deleteReferenceImage({
    required String organizationId,
    required String imageId,
  }) async {
    try {
      return await dio.delete('/api/shortlist/referencedesign/deletedesign/$organizationId/$imageId');
    } on DioException catch (e) {
      throw Exception(e.response?.data?['message'] ?? 'Failed to delete image');
    }
  }
}

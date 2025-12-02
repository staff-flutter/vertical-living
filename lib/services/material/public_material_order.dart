import 'package:dio/dio.dart';

class PublicOrderMaterialService {
  final Dio dio;

  PublicOrderMaterialService(this.dio);

  // Helper for successful responses
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[PublicOrderMaterialService] SUCCESS: ${response.requestOptions
        .method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper for errors
  T handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[PublicOrderMaterialService] ERROR: ${error.requestOptions
          .method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response error: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[PublicOrderMaterialService] UNKNOWN ERROR: $error');
    throw error.toString();
  }

  // --- Subitem APIs ---
  Future<List<dynamic>> getPublicSubitems(String projectId) async {
    try {
      final response = await dio.get(
          '/api/publicordermaterial/$projectId/getpublicsubitems');
      return processResponse<List<dynamic>>(response, transform: (data) {
        if (data['data'] != null && data['data']['subItems'] != null) {
          return data['data']['subItems'];
        }
        return [];
      });
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  Future<List<dynamic>> addSubItem({
    required String projectId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.post(
          '/api/publicordermaterial/$projectId/addsubitem', data: {
        'subItemName': subItemName,
        'quantity': quantity,
        'unit': unit,
      });
      return processResponse<List<dynamic>>(
          response, transform: (data) => data['subItems'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  Future<List<dynamic>> deleteSubItem({
    required String projectId,
    required String subItemId,
  }) async {
    try {
      final response = await dio.delete(
          '/api/publicordermaterial/$projectId/deletesubitem/$subItemId');
      return processResponse<List<dynamic>>(
          response, transform: (data) => data['subItems'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  Future<List<dynamic>> updateSubItem({
    required String projectId,
    required String subItemId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.put(
          '/api/publicordermaterial/$projectId/updatesubitem/$subItemId',
          data: {
            'subItemName': subItemName,
            'quantity': quantity,
            'unit': unit,
          });
      return processResponse<List<dynamic>>(
          response, transform: (data) => data['subItems'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }


  // --- PDF/link APIs ---
  Future<Map<String, dynamic>> generatePdfLink({
    required String projectId,
    required String organizationId,
  }) async {
    try {
      final response = await dio.patch(
          '/api/publicordermaterial/generatelink/$projectId/$organizationId');
      return processResponse<Map<String, dynamic>>(
          response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
  Future<List<dynamic>> getProjects(String organizationId) async {
    try {
      final response = await dio.get('/api/publicordermaterial/getprojects/$organizationId');
      return processResponse<List<dynamic>>(response, transform: (data) => data['data'] ?? []);
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  Future<Map<String, dynamic>> updatePublicShop({
    required String projectId,
    required String shopName,
    required String address,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final response = await dio.put('/api/publicordermaterial/$projectId/shop', data: {
        'shopName': shopName,
        'address': address,
        'contactPerson': contactPerson,
        'phoneNumber': phoneNumber,
      });
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}

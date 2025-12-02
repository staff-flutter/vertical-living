// --- Material Arrival APIs ---
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class MaterialcheckService {
  static final Dio dio = ApiService.dio;

  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[MaterialCheckService] SUCCESS: ${response.requestOptions
        .method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper for errors
  T handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[MaterialCheckService] ERROR: ${error.requestOptions
          .method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response error: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[MaterialCheckService] UNKNOWN ERROR: $error');
    throw error.toString();
  }

  Future<Map<String, dynamic>> updateUnitVerification({
    required String projectId,
    required String unitName,
    required bool isVerified,
  }) async {
    try {
      final response = await dio.put(
          '/api/materialarrivalcheck/updateverification/$projectId/$unitName',
          data: {'isVerified': isVerified});
      return processResponse<Map<String, dynamic>>(
          response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> updateArrivalImageAndQuantity({
    required String projectId,
    required String fieldId,
    required int quantity,
    required String imagePath, // Local file path
  }) async {
    try {
      final formData = FormData.fromMap({
        'quantity': quantity,
        'upload': await MultipartFile.fromFile(imagePath),
      });
      final response = await dio.put(
          '/api/materialarrivalcheck/updateImage/$projectId/$fieldId',
          data: formData);
      return processResponse<Map<String, dynamic>>(
          response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> verifyAllUnits({
    required String projectId,
    required bool isVerified,
  }) async {
    try {
      final response = await dio.put(
          '/api/materialarrivalcheck/verifyall/$projectId',
          data: {'isVerified': isVerified});
      return processResponse<Map<String, dynamic>>(
          response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> getArrivalDetails(String projectId) async {
    try {
      final response = await dio.get(
          '/api/materialarrivalcheck/getalldetails/$projectId');
      return processResponse<Map<String, dynamic>>(
          response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<bool> completeStage({required String projectId}) async {
    try {
      final response = await dio.put('/api/materialarrivalcheck/completionstatus/$projectId');
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }



  Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {
      final response = await dio.put(
        '/api/materialarrivalcheck/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> generateShareableLink(String projectId) async {
    try {
      final response = await dio.post('/api/materialarrivalcheck/$projectId/generate-link');
      print('[MaterialArrivalService] generateShareableLink response: ${response.data}');
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}





import 'package:dio/dio.dart';

class MaterialArrivalService {
  final Dio dio;

  MaterialArrivalService(this.dio);

  // Helper for successful responses
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[MaterialArrivalService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper for errors
  T handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[MaterialArrivalService] ERROR: ${error.requestOptions.method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response error: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[MaterialArrivalService] UNKNOWN ERROR: $error');
    throw error.toString();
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
import 'package:dio/dio.dart';

class MaterialArrivalService {
  final Dio dio;

  MaterialArrivalService(this.dio);

  // Helper for successful responses
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper for errors
  T handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      
      if (error.response != null) {
        
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    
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
      
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> updateVerification(String projectId, String orderNumber, String subItemId, Map<String, dynamic> body) async {
    try {
      final response = await dio.put('/api/materialarrivalcheck/updateverification/$projectId/$orderNumber/$subItemId', data: body);
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> updateQuantity(String projectId, String orderNumber, String subItemId, Map<String, dynamic> body) async {
    try {
      final response = await dio.put('/api/materialarrivalcheck/updatequantity/$projectId/$orderNumber/$subItemId', data: body);
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> uploadImage(String projectId, String orderNumber, String subItemId, MultipartFile file) async {
    try {
      final formData = FormData.fromMap({'upload': file});
      final response = await dio.put('/api/materialarrivalcheck/uploadImage/staff/$projectId/$orderNumber/$subItemId', data: formData);
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> updateImage(String projectId, String orderNumber, String subItemId, MultipartFile file, {int? quantity}) async {
    try {
      final formData = FormData.fromMap({
        'upload': file,
        if (quantity != null) 'quantity': quantity,
      });
      final response = await dio.put('/api/materialarrivalcheck/updateImage/$projectId/$orderNumber/$subItemId', data: formData);
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}
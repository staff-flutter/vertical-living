import 'package:dio/dio.dart';

class ClientRequirementsService {
  final Dio dio;

  ClientRequirementsService(this.dio);

  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    
    if (transform != null) return transform(response.data);
    return response.data;
  }

  T handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      
      if (error.response != null) {
        
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    
    throw error.toString();
  }

  Future<Map<String, dynamic>> getRequirementForm(String projectId) async {
    try {
      
      final response = await dio.get('/api/requirementform/getrequirementform/$projectId');

      if (response.data is Map) {
        
      }
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> markFormCompleted({
    required String projectId,
    required String formId,
  }) async {

    try {
      
      final response = await dio.patch(
        '/api/requirementform/formcompleted/$projectId/$formId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      // Treat status code 200 and 400 as success
      // 400 often means "already completed" which is a valid success state
      if (response.statusCode == 200 || response.statusCode == 400) {
        
        final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
        
        return result;
      }
      
      // For other status codes, still process but log
      
      final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
      
      return result;
    } on DioException catch (e) {

      // Handle 400 status code in exception as well
      if (e.response?.statusCode == 400) {
        
        final result = e.response?.data ?? {'message': 'Form already completed'};
        
        return result is Map<String, dynamic> ? result : {'message': result.toString()};
      }

      rethrow;
    } catch (e, stack) {

      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {
      final response = await dio.patch(
        '/api/requirementform/deadline/$projectId/$formId',
        data: {'deadLine': deadline.toIso8601String()},
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}


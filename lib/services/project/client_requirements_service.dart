import 'package:dio/dio.dart';

class ClientRequirementsService {
  final Dio dio;

  ClientRequirementsService(this.dio);

  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[ClientRequirementsService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  T handleError<T>(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      print('[ClientRequirementsService] ERROR: ${error.requestOptions.method} ${error.requestOptions.path} - ${error.message}');
      if (error.response != null) {
        print('Response error: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    print('[ClientRequirementsService] UNKNOWN ERROR: $error');
    throw error.toString();
  }

  Future<Map<String, dynamic>> getRequirementForm(String projectId) async {
    try {
      print('🔵 [ClientRequirementsService] getRequirementForm called for projectId: $projectId');
      final response = await dio.get('/api/requirementform/getrequirementform/$projectId');
      print('🔍 [ClientRequirementsService] Raw response: ${response.data}');
      print('🔍 [ClientRequirementsService] Response status: ${response.statusCode}');
      print('🔍 [ClientRequirementsService] Response type: ${response.data.runtimeType}');
      if (response.data is Map) {
        print('🔍 [ClientRequirementsService] Response keys: ${(response.data as Map).keys}');
      }
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
    } catch (e, stack) {
      print('🔴 [ClientRequirementsService] Error in getRequirementForm: $e');
      handleError(e, stack);
      return {};
    }
  }

  Future<Map<String, dynamic>> markFormCompleted({
    required String projectId,
    required String formId,
  }) async {
    print('🔵 [ClientRequirementsService] markFormCompleted called');
    print('🔵 [ClientRequirementsService] projectId: $projectId');
    print('🔵 [ClientRequirementsService] formId: $formId');
    print('🔵 [ClientRequirementsService] Endpoint: /api/requirementform/formcompleted/$projectId/$formId');
    
    try {
      print('🟡 [ClientRequirementsService] Making PATCH request...');
      final response = await dio.patch(
        '/api/requirementform/formcompleted/$projectId/$formId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );
      
      print('✅ [ClientRequirementsService] Response received');
      print('✅ [ClientRequirementsService] Status code: ${response.statusCode}');
      print('✅ [ClientRequirementsService] Response data: ${response.data}');
      print('✅ [ClientRequirementsService] Response headers: ${response.headers}');
      
      // Treat status code 200 and 400 as success
      // 400 often means "already completed" which is a valid success state
      if (response.statusCode == 200 || response.statusCode == 400) {
        print('✅ [ClientRequirementsService] Form marked as completed (status: ${response.statusCode})');
        final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
        print('✅ [ClientRequirementsService] Processed response: $result');
        return result;
      }
      
      // For other status codes, still process but log
      print('⚠️ [ClientRequirementsService] Unexpected status code: ${response.statusCode}');
      final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
      print('✅ [ClientRequirementsService] Processed response (unexpected status): $result');
      return result;
    } on DioException catch (e) {
      print('🔴 [ClientRequirementsService] DioException caught');
      print('🔴 [ClientRequirementsService] Error type: ${e.type}');
      print('🔴 [ClientRequirementsService] Error message: ${e.message}');
      print('🔴 [ClientRequirementsService] Response status code: ${e.response?.statusCode}');
      print('🔴 [ClientRequirementsService] Response data: ${e.response?.data}');
      print('🔴 [ClientRequirementsService] Request path: ${e.requestOptions.path}');
      
      // Handle 400 status code in exception as well
      if (e.response?.statusCode == 400) {
        print('✅ [ClientRequirementsService] Form already completed (400 status) - treating as success');
        final result = e.response?.data ?? {'message': 'Form already completed'};
        print('✅ [ClientRequirementsService] Returning: $result');
        return result is Map<String, dynamic> ? result : {'message': result.toString()};
      }
      
      print('🔴 [ClientRequirementsService] Re-throwing error');
      rethrow;
    } catch (e, stack) {
      print('🔴 [ClientRequirementsService] Unexpected error type: ${e.runtimeType}');
      print('🔴 [ClientRequirementsService] Unexpected error: $e');
      print('🔴 [ClientRequirementsService] Stack trace: $stack');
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


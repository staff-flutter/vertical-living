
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
    print('🔵 [ClientRequirementsService] getRequirementForm called');
    print('🔵 [ClientRequirementsService] projectId: $projectId');
    print('🔵 [ClientRequirementsService] Endpoint: /api/requirementform/getrequirementform/$projectId');

    try {
      print('🟡 [ClientRequirementsService] Making GET request...');
      final response = await dio.get('/api/requirementform/getrequirementform/$projectId');
      print('✅ [ClientRequirementsService] Response received');
      print('✅ [ClientRequirementsService] Status code: ${response.statusCode}');
      print('✅ [ClientRequirementsService] Response data: ${response.data}');
      print('✅ [ClientRequirementsService] Response data type: ${response.data.runtimeType}');

      final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
      print('✅ [ClientRequirementsService] Processed result: $result');
      print('✅ [ClientRequirementsService] Processed result type: ${result.runtimeType}');
      print('✅ [ClientRequirementsService] Result keys: ${result.keys}');

      return result;
    } catch (e, stack) {
      print('🔴 [ClientRequirementsService] Error in getRequirementForm');
      print('🔴 [ClientRequirementsService] Error type: ${e.runtimeType}');
      print('🔴 [ClientRequirementsService] Error: $e');
      print('🔴 [ClientRequirementsService] Stack trace: $stack');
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
      
      // ✅ Only treat 200 as success
      if (response.statusCode == 200) {
        print('✅ [ClientRequirementsService] Form marked as completed successfully');
        final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
        return result;
      }
      
      // ✅ For non-200 status codes, throw error with response data
      print('🔴 [ClientRequirementsService] Error status code: ${response.statusCode}');
      final errorData = response.data;
      if (errorData is Map && errorData.containsKey('message')) {
        throw errorData['message'];
      } else {
        throw 'Request failed with status ${response.statusCode}';
      }
    } on DioException catch (e) {
      print('🔴 [ClientRequirementsService] DioException caught');
      print('🔴 [ClientRequirementsService] Error type: ${e.type}');
      print('🔴 [ClientRequirementsService] Error message: ${e.message}');
      print('🔴 [ClientRequirementsService] Response status code: ${e.response?.statusCode}');
      print('🔴 [ClientRequirementsService] Response data: ${e.response?.data}');
      print('🔴 [ClientRequirementsService] Request path: ${e.requestOptions.path}');
      
      // ✅ Handle all error status codes properly
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map && errorData.containsKey('message')) {
          throw errorData['message'];
        } else {
          throw errorData.toString();
        }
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

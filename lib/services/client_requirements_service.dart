
import 'package:dio/dio.dart';
import '../utils/error_helper.dart';

class ClientRequirementsService {
  final Dio dio;

  ClientRequirementsService(this.dio);

  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    
    if (transform != null) return transform(response.data);
    return response.data;
  }

  Never handleError(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      String errorMessage = 'An error occurred';
      
      if (error.response?.data != null) {
        final responseData = error.response!.data;
        if (responseData is Map && responseData.containsKey('message')) {
          errorMessage = responseData['message'];
        } else if (responseData is String) {
          errorMessage = responseData;
        } else {
          errorMessage = error.message ?? 'Request failed';
        }
      } else {
        errorMessage = error.message ?? 'Network error occurred';
      }
      
      throw ErrorHelper.getClientRequirementsError(errorMessage, statusCode);
    }
    
    throw ErrorHelper.getClientRequirementsError(error.toString(), null);
  }

  Future<Map<String, dynamic>> getRequirementForm(String projectId) async {

    try {
      
      final response = await dio.get('/api/requirementform/getrequirementform/$projectId');

      final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});

      return result;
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

      // ✅ Only treat 200 as success
      if (response.statusCode == 200) {
        
        final result = processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
        return result;
      }
      
      // ✅ Handle 400 status code for "already completed" as success
      if (response.statusCode == 400) {
        final errorData = response.data;
        String errorMessage = 'Request failed';
        
        if (errorData is Map && errorData.containsKey('message')) {
          errorMessage = errorData['message'];
        }
        
        // If it's "already completed", treat as success
        if (errorMessage.toLowerCase().contains('already completed') || 
            errorMessage.toLowerCase().contains('stage already completed')) {
          return {'success': true, 'message': 'Stage already completed'};
        }
      }
      
      // ✅ For other non-200 status codes, throw error with response data
      final errorData = response.data;
      String errorMessage = 'Request failed';
      
      if (errorData is Map && errorData.containsKey('message')) {
        errorMessage = errorData['message'];
      } else {
        errorMessage = 'Request failed with status ${response.statusCode}';
      }
      
      throw ErrorHelper.getClientRequirementsError(errorMessage, response.statusCode);
    } on DioException catch (e) {

      // ✅ Handle all error status codes properly
      String errorMessage = 'Request failed';
      
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map && errorData.containsKey('message')) {
          errorMessage = errorData['message'];
        } else {
          errorMessage = errorData.toString();
        }
      } else {
        errorMessage = e.message ?? 'Network error occurred';
      }
      
      // If it's "already completed", treat as success
      if (errorMessage.toLowerCase().contains('already completed') || 
          errorMessage.toLowerCase().contains('stage already completed')) {
        return {'success': true, 'message': 'Stage already completed'};
      }
      
      throw ErrorHelper.getClientRequirementsError(errorMessage, e.response?.statusCode);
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
        options: Options(validateStatus: (status) => status != null && status < 500),
      );
      
      if (response.statusCode == 200) {
        return processResponse<Map<String, dynamic>>(response, transform: (data) => data ?? {});
      }
      
      final errorData = response.data;
      String errorMessage = 'Failed to update deadline';
      
      if (errorData is Map && errorData.containsKey('message')) {
        errorMessage = errorData['message'];
      } else {
        errorMessage = 'Request failed with status ${response.statusCode}';
      }
      
      throw ErrorHelper.getClientRequirementsError(errorMessage, response.statusCode);
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}

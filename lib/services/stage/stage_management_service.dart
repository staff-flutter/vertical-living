import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';


class StageManagementService {
  static Dio get _dio => ApiService.dio;

  /// Complete a stage using the correct API endpoint
  static Future<ApiResponse<Map<String, dynamic>>> completeStage({
    String? formId,
    required String projectId,
    required int stageIndex,
  }) async {
    try {
      String endpoint;
      switch (stageIndex) {
        case 1: // Requirement Form
          endpoint = '/api/requirementform/formcompleted/$projectId/$formId';
          break;
        case 2: // Site Measurement
          endpoint = '/api/sitemeasurement/completionstatus/$projectId';
          break;
        case 3: // Sample Design
          endpoint = '/api/sampledesign/completionstatus/$projectId';
          break;
        default:
          throw Exception('Stage $stageIndex completion not implemented');
      }

      final response = await _dio.put(endpoint);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to complete stage',
      );
    }
  }

  /// Reset a stage using the correct API endpoint
  static Future<ApiResponse<Map<String, dynamic>>> resetStage({
    required String projectId,
    required int stageIndex,
  }) async {
    try {
      String endpoint;
      switch (stageIndex) {
        case 1: // Requirement Form
          endpoint = '/api/stage1/requirementform/$projectId';
          break;
        case 2: // Site Measurement
          endpoint = '/api/stage2/sitemeasurement/$projectId';
          break;
        case 3: // Sample Design
          endpoint = '/api/stage3/sampledesign/$projectId';
          break;
        default:
          throw Exception('Stage $stageIndex reset not implemented');
      }

      final response = await _dio.put(endpoint);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to reset stage',
      );
    }
  }

  /// Smart reset that handles dependencies properly
  static Future<ApiResponse<Map<String, dynamic>>> smartResetStage({
    required String projectId,
    required int stageIndex,
  }) async {
    try {
      print('🔄 Smart Reset for Stage $stageIndex');

      // For stage 1 (Requirement Form), try direct reset first
      if (stageIndex == 1) {
        print('🔄 Attempting direct reset for Requirement Form');
        final resetResponse = await resetStage(
          projectId: projectId,
          stageIndex: stageIndex,
        );
        
        if (resetResponse.success) {
          return resetResponse;
        }
        
        // If direct reset fails with 500, try alternative approach
        if (resetResponse.statusCode == 500) {
          print('⚠️ Direct reset failed, trying delete approach');
          try {
            final deleteResponse = await _dio.delete(
              '/api/requirementform/deleterequirementform/$projectId',
              options: Options(validateStatus: (status) => status != null && status < 500),
            );
            return ApiResponse.fromJson(deleteResponse.data, deleteResponse.statusCode!);
          } catch (e) {
            return resetResponse; // Return original error
          }
        }
        
        return resetResponse;
      }

      // For other stages, try reset first
      print('🔄 Attempting reset for Stage $stageIndex');
      var resetResponse = await resetStage(
        projectId: projectId,
        stageIndex: stageIndex,
      );
      
      // If 400 error (previous stage not completed), try completing previous stage
      if (!resetResponse.success && resetResponse.statusCode == 400) {
        print('⚠️ Reset failed with 400, trying to complete previous stage');
        // Get requirement form to get formId
        final reqFormResponse = await _dio.get('/api/requirementform/getrequirementform/$projectId');
        if (reqFormResponse.statusCode == 200 && reqFormResponse.data['ok'] == true) {
          final formId = reqFormResponse.data['data']['_id'];
          // Complete requirement form with correct endpoint
          final completeResponse = await _dio.patch(
            '/api/requirementform/formcompleted/$projectId/$formId',
            options: Options(validateStatus: (status) => status != null && status < 500),
          );
        } else {
          print('❌ Could not get requirement form data');
          return resetResponse;
        }
        final completeResponse = reqFormResponse; // Use the form response for status check
        
        if (completeResponse.statusCode == 200) {
          print('✅ Previous stage completed, retrying reset');
          await Future.delayed(Duration(milliseconds: 1000));
          resetResponse = await resetStage(
            projectId: projectId,
            stageIndex: stageIndex,
          );
        } else {
          print('❌ Failed to complete previous stage: ${completeResponse.statusCode}');
        }
      }
      
      return resetResponse;
      
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Smart reset failed: ${e.toString()}',
      );
    }
  }

  /// Complete and reset in sequence for proper stage management
  static Future<ApiResponse<Map<String, dynamic>>> completeAndReset({
    required String projectId,
    required int stageIndex,
  }) async {
    try {
      print('🔄 Complete and Reset for Stage $stageIndex');
      
      // First complete the stage
      final completeResponse = await completeStage(
        projectId: projectId,
        stageIndex: stageIndex,
      );
      
      if (completeResponse.success) {
        print('✅ Stage $stageIndex completed successfully');
        
        // Wait for server to process
        await Future.delayed(Duration(milliseconds: 1000));
        
        // Now reset the stage
        final resetResponse = await resetStage(
          projectId: projectId,
          stageIndex: stageIndex,
        );
        
        if (resetResponse.success) {
          print('✅ Stage $stageIndex reset successfully');
          return resetResponse;
        } else {
          print('❌ Reset failed: ${resetResponse.message}');
          return resetResponse;
        }
      } else {
        print('❌ Complete failed: ${completeResponse.message}');
        return completeResponse;
      }
      
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Complete and reset failed: ${e.toString()}',
      );
    }
  }
}
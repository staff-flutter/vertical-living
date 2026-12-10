import 'dart:io';
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';
import '../../utils/error_helper.dart';

class RequirementFormService {
  static Dio get _dio => ApiService.dio;

  // ===================== ROOM MANAGEMENT =====================

  /// POST: Create room for project
  static Future<ApiResponse<Map<String, dynamic>>> createRoom({
    required String projectId,
    required String roomName,
  }) async {
    try {
      final response = await _dio.post(
        '/api/requirementform/createRoom/$projectId',
        data: {'roomName': roomName},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 400) {
        return ApiResponse(
          success: false,
          statusCode: 400,
          message:
              response.data['message'] ?? 'Bad request - Invalid room data',
        );
      }

      // Handle the case where API returns a List instead of Map
      if (response.data is Map<String, dynamic>) {
        return ApiResponse.fromJson(response.data, response.statusCode!);
      } else {
        // If API returns a List or other format, create a success response
        return ApiResponse(
          success: response.statusCode == 200 || response.statusCode == 201,
          statusCode: response.statusCode ?? 200,
          message: 'Room created successfully',
          data: {},
        );
      }
    } on DioException catch (e) {
      String errorMessage = 'Failed to create room';
      if (e.response?.data is Map) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }

      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }

  /// PUT: Edit room name
  static Future<ApiResponse<Map<String, dynamic>>> editRoom({
    required String projectId,
    required String roomId,
    required String roomName,
  }) async {
    try {
      final response = await _dio.put(
        '/api/requirementform/editroom/$projectId/$roomId',
        data: {'roomName': roomName},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ?? e.message ?? 'Failed to edit room';
      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }

  /// PATCH: Delete room (API expects PATCH method)
  static Future<ApiResponse<Map<String, dynamic>>> deleteRoom({
    required String projectId,
    required String roomId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/requirementform/deleteroom/$projectId/$roomId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        // Verify deletion by checking if room still exists

        await Future.delayed(
          Duration(milliseconds: 500),
        ); // Small delay for DB sync

        final verifyResponse = await getRequirementForm(projectId: projectId);
        if (verifyResponse.success && verifyResponse.data != null) {
          final rooms = verifyResponse.data!['rooms'] as List?;
          final roomExists =
              rooms?.any((room) => room['_id'] == roomId) ?? false;

          if (roomExists) {
            return ApiResponse<Map<String, dynamic>>(
              success: false,
              statusCode: 500,
              message:
                  'Room deletion failed - API returned success but room still exists',
            );
          } else {}
        }
      }

      // Handle both Map and List responses
      if (response.data is Map<String, dynamic>) {
        final apiResponse = ApiResponse<Map<String, dynamic>>.fromJson(
          response.data,
          response.statusCode!,
        );

        return apiResponse;
      } else {
        // If API returns List or other format, create success response
        final apiResponse = ApiResponse<Map<String, dynamic>>(
          success: response.statusCode == 200,
          statusCode: response.statusCode ?? 200,
          message: 'Room deleted successfully',
          data: {},
        );

        return apiResponse;
      }
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to delete room';
      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }
  // ===================== CLIENT INFO DIRECT UPDATE =====================

  /// POST: Update client info directly (no token needed)
  /// POST /api/requirementform/update/clientinfo/:projectId
  /// BODY: { clientData: { clientName, email, whatsapp, location } }
  static Future<ApiResponse<Map<String, dynamic>>> updateClientInfo({
    required String projectId,
    required Map<String, dynamic> clientData,
  }) async {
    try {
      final response = await _dio.put(
        '/api/requirementform/update/clientinfo/$projectId',
        data: {'clientData': clientData},
      );

      if (response.data is String) {
        return ApiResponse(
          success: response.statusCode == 200 || response.statusCode == 201,
          statusCode: response.statusCode ?? 200,
          message: response.data as String,
          data: {},
        );
      }

      if (response.data is Map<String, dynamic>) {
        return ApiResponse.fromJson(response.data, response.statusCode!);
      } else {
        return ApiResponse(
          success: response.statusCode == 200 || response.statusCode == 201,
          statusCode: response.statusCode ?? 200,
          message: 'Client info updated successfully',
          data: {},
        );
      }
    } on DioException catch (e) {
      final errorMessage =
          (e.response?.data is Map<String, dynamic>
              ? (e.response?.data as Map<String, dynamic>)['message']
                  ?.toString()
              : null) ??
          e.message ??
          'Failed to update client info';
      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }
  // ===================== ITEM MANAGEMENT =====================

  /// PUT: Update/Add room item
  static Future<ApiResponse<Map<String, dynamic>>> updateRoomItem({
    required String projectId,
    required String roomId,
    String? itemId, // null for new item
    required String itemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await _dio.put(
        '/api/requirementform/updateroomitem/$projectId/$roomId/${itemId ?? 'null'}',
        data: {'itemName': itemName, 'quantity': quantity, 'unit': unit},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to update item';
      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }

  /// DELETE: Delete room item
  static Future<ApiResponse<Map<String, dynamic>>> deleteRoomItem({
    required String projectId,
    required String roomId,
    required String itemId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/requirementform/deleteitem/$projectId/$roomId/$itemId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage =
          e.response?.data?['message'] ??
          e.message ??
          'Failed to delete item';
      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }

  // ===================== CLIENT DATA MANAGEMENT =====================

  /// POST: Update client data with token
  static Future<ApiResponse<Map<String, dynamic>>> updateClientData({
    required String projectId,
    required String token,
    required Map<String, dynamic> clientData,
  }) async {
    try {
      final response = await _dio.post(
        '/api/requirementform/createrequirement/$projectId?token=$token',
        data: {'clientData': clientData},
      );
      if (response.data is Map<String, dynamic>) {
        return ApiResponse.fromJson(response.data, response.statusCode!);
      } else {
        return ApiResponse(
          success: response.statusCode == 200 || response.statusCode == 201,
          statusCode: response.statusCode ?? 200,
          message: 'Client data updated successfully',
          data: {},
        );
      }
    } on DioException catch (e) {
      final errorMessage =
          (e.response?.data is Map<String, dynamic>
              ? (e.response?.data as Map<String, dynamic>)['message']
                  ?.toString()
              : null) ??
          e.message ??
          'Failed to update client data';
      final userFriendlyMessage = ErrorHelper.getClientRequirementsError(
        errorMessage,
        e.response?.statusCode,
      );

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }

  // ===================== DATA RETRIEVAL =====================

  /// GET: Get all requirement form information
  static Future<ApiResponse<Map<String, dynamic>>> getRequirementForm({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/requirementform/getrequirementform/$projectId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get requirement form',
      );
    }
  }

  /// GET: Get specific room data
  /// not yet implemented
  static Future<ApiResponse<Map<String, dynamic>>> getRoomData({
    required String projectId,
    required String roomId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/requirementform/getroomwise/$projectId/$roomId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get room data',
      );
    }
  }

  // ===================== DEADLINE MANAGEMENT =====================

  /// PATCH: Update deadline
  /// not yet implemented
  static Future<ApiResponse<Map<String, dynamic>>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/requirementform/deadline/$projectId/$formId',
        data: {'deadLine': deadLine.toIso8601String()},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to update deadline',
      );
    }
  }

  /// Alias for updateDeadline - used by work schedule
  static Future<ApiResponse<Map<String, dynamic>>>
  updateRequirementFormDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    return updateDeadline(
      projectId: projectId,
      formId: formId,
      deadLine: deadLine,
    );
  }

  // ===================== FORM SHARING =====================

  /// POST: Create shareable form link
  static Future<ApiResponse<Map<String, dynamic>>> createFormShareLink({
    required String projectId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/requirementform/formsharelink/$projectId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to create share link',
      );
    }
  }

  // ===================== FORM COMPLETION =====================

  /// PATCH: Mark form as completed
  static Future<ApiResponse<Map<String, dynamic>>> markFormCompleted({
    required String projectId,
    required String formId,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/requirementform/formcompleted/$projectId/$formId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to mark form as completed',
      );
    }
  }

  /// PUT: Complete requirement form stage
  static Future<ApiResponse<Map<String, dynamic>>> completeRequirementForm({
    required String projectId,
  }) async {
    try {
      // Try the correct endpoint first
      final response = await _dio.patch(
        '/api/requirementform/formcompleted/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.data is String) {
        return ApiResponse(
          success: response.statusCode == 200,
          statusCode: response.statusCode ?? 200,
          message: response.data as String,
          data: {},
        );
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: 'Requirement form completion not available',
      );
    }
  }

  // ===================== FILE UPLOAD MANAGEMENT =====================

  /// POST: Upload multiple files (common uploads)
  static Future<ApiResponse<Map<String, dynamic>>> uploadMultipleFiles({
    required String projectId,
    required String formId,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();

      for (var file in files) {
        formData.files.add(
          MapEntry(
            'file',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/api/requirementform/upload/multiple/$projectId/$formId',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Upload endpoint not found',
        );
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to upload files',
      );
    }
  }

  /// PATCH: Delete uploaded file (common)
  static Future<ApiResponse<Map<String, dynamic>>> deleteUploadedFile({
    required String projectId,
    required String fileId,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/requirementform/$projectId/deleteuploadedfile/$fileId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete file',
      );
    }
  }

  /// POST: Upload files to specific section (room)
  static Future<ApiResponse<Map<String, dynamic>>> uploadFilesToSection({
    required String projectId,
    required String sectionName, // roomName
    required List<File> files,
  }) async {
    try {
      final formData = FormData();

      for (var file in files) {
        formData.files.add(
          MapEntry(
            'file',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/api/requirementform/$projectId/$sectionName/upload',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Upload endpoint not found for section: $sectionName',
        );
      }

      if (response.statusCode == 500) {
        return ApiResponse(
          success: false,
          statusCode: 500,
          message:
              'Server error - section "$sectionName" may not exist. Create the section first.',
        );
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to upload files to section',
      );
    }
  }

  /// DELETE: Delete file from section
  static Future<ApiResponse<Map<String, dynamic>>> deleteFileFromSection({
    required String projectId,
    required String sectionName, // roomName
    required String fileId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/requirementform/$projectId/$sectionName/$fileId/deletefile',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete file from section',
      );
    }
  }

  /// PUT: Reset requirement form stage
  static Future<ApiResponse<Map<String, dynamic>>> resetStage({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/stage1/requirementform/$projectId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to reset requirement form stage',
      );
    }
  }

  /// DELETE: Delete requirement form (alternative to reset)
  static Future<ApiResponse<Map<String, dynamic>>> deleteRequirementForm({
    required String projectId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/requirementform/deleterequirementform/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to delete requirement form',
      );
    }
  }
}
import 'dart:io';
import 'package:dio/dio.dart';

import 'core/api_service_auth.dart';

class SiteMeasurementService {
  static Dio get _dio => ApiService.dio;

  /// POST: Upload multiple files to site measurement
  static Future<ApiResponse<Map<String, dynamic>>> uploadFiles({
    required String projectId,
    required String formId,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();

      for (var file in files) {
        formData.files.add(MapEntry(
          'file',
          await MultipartFile.fromFile(file.path, filename: file.path
              .split('/')
              .last),
        ));
      }

      final response = await _dio.post(
        '/api/sitemeasurement/upload/multiple/$projectId/$formId',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 45),
        ),
      );

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('SiteMeasurementService.uploadFiles - DioException:');
      print('Status code: ${e.response?.statusCode}');
      print('Response data type: ${e.response?.data?.runtimeType}');
      print('Response data: ${e.response?.data}');
      print('Error message: ${e.message}');

      String errorMessage = 'Failed to upload files';
      
      // Handle 504 Gateway Timeout specifically
      if (e.response?.statusCode == 504) {
        return ApiResponse(
          success: false,
          statusCode: 504,
          message: 'Upload timeout. Please try uploading fewer images at once or check your internet connection.',
        );
      }

      try {
        if (e.response?.data != null) {
          final data = e.response!.data;
          if (data is Map<String, dynamic> && data.containsKey('message')) {
            errorMessage = data['message']?.toString() ?? 'Failed to upload files';
          } else if (data is String) {
            // Check if it's an HTML error page or 504 error
            if (data.contains('<html>') || data.contains('<title>') || data.contains('Gateway Time-out') || data.contains('504')) {
              errorMessage = 'Server timeout. Please try uploading fewer images at once or try again later.';
            } else {
              errorMessage = data;
            }
          } else {
            errorMessage = 'Upload failed with status ${e.response?.statusCode}';
          }
        } else if (e.message != null) {
          errorMessage = e.message!;
        }
      } catch (parseError) {
        print('Error parsing DioException response: $parseError');
        errorMessage = 'Upload failed: ${e.message ?? 'Unknown error'}';
      }

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  /// POST: Upload single file to specific room
  // static Future<ApiResponse<Map<String, dynamic>>> uploadRoomFile({
  //   required String projectId,
  //   required String roomId,
  //   required File file,
  // }) async {
  //   try {
  //     final formData = FormData();
  //     formData.files.add(MapEntry(
  //       'file',
  //       await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
  //     ));
  //
  //     final response = await _dio.post(
  //       '/api/sitemeasurement/uploadroom/$projectId/$roomId',
  //       data: formData,
  //       options: Options(
  //         validateStatus: (status) => status != null && status < 500,
  //         sendTimeout: const Duration(minutes: 5),
  //         receiveTimeout: const Duration(minutes: 5),
  //       ),
  //     );
  //
  //     return ApiResponse.fromJson(response.data, response.statusCode!);
  //   } on DioException catch (e) {
  //     return ApiResponse(
  //       success: false,
  //       statusCode: e.response?.statusCode ?? 0,
  //       message: e.message ?? 'Failed to upload room file',
  //     );
  //   }
  // }

  /// POST: Upload files to specific room
  static Future<ApiResponse<Map<String, dynamic>>> uploadRoomFiles({
    required String projectId,
    required String roomId,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();

      for (var file in files) {
        formData.files.add(MapEntry(
          'file',
          await MultipartFile.fromFile(file.path, filename: file.path
              .split('/')
              .last),
        ));
      }

      final response = await _dio.post(
        '/api/sitemeasurement/uploadroom/$projectId/$roomId',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
      );

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  /// DELETE: Delete file from room
  static Future<ApiResponse<Map<String, dynamic>>> deleteRoomFile({
    required String projectId,
    required String roomId,
    required String uploadId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/sitemeasurement/deleteroom/$projectId/$roomId/$uploadId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  /// PATCH: Update image category name
  /// not yet integrated
  static Future<ApiResponse<Map<String, dynamic>>> updateImageCategory({
    required String projectId,
    required String roomId,
    required String uploadId,
    required String categoryName,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/sitemeasurement/updateimgname/$projectId/$roomId/$uploadId',
        data: {'categoryName': categoryName},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  /// PUT: Update the deadline for a site measurement stage
  static Future<ApiResponse<Map<String, dynamic>>> updateSiteMeasurementDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      final response = await _dio.put(
        '/api/sitemeasurement/deadline/$projectId/$formId',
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

  /// POST: Create a new room
  static Future<ApiResponse<Map<String, dynamic>>> createRoom({
    required String projectId,
    required String name,
    required double length,
    required double breadth,
    required double height,
  }) async {
    try {
      final response = await _dio.post(
        '/api/sitemeasurement/createroom/$projectId',
        data: {
          'room': {
            'name': name,
            'length': length,
            'breadth': breadth,
            'height': height,
          }
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to create room',
      );
    }
  }

  /// GET: Get site measurements
  static Future<ApiResponse<Map<String, dynamic>>> getSiteMeasurements({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/sitemeasurement/getmeasurement/$projectId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to get measurements',
      );
    }
  }

  /// PUT: Update room measurements
  static Future<ApiResponse<Map<String, dynamic>>> updateRoomMeasurement({
    required String projectId,
    required String roomId,
    required String name,
    required double length,
    required double breadth,
    required double height,
  }) async {
    try {
      final response = await _dio.put(
        '/api/sitemeasurement/updateroommeasurement/$projectId/$roomId',
        data: {
          'room': {
            'name': name,
            'length': length,
            'breadth': breadth,
            'height': height,
          }
        },
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to update room',
      );
    }
  }

  /// DELETE: Delete room from site measurements
  static Future<ApiResponse<Map<String, dynamic>>> deleteRoom({
    required String projectId,
    required String roomId,
  }) async {
    try {
      print('🗑️ Deleting room: $roomId from project: $projectId');
      final response = await _dio.patch(
        '/api/sitemeasurement/deleteroom/$projectId/$roomId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      print('🗑️ Delete room response: ${response.statusCode}');
      print('🗑️ Delete room response data: ${response.data}');
      
      if (response.statusCode == 200) {
        // Verify deletion by checking if room still exists
        print('🔍 Verifying room deletion...');
        await Future.delayed(Duration(milliseconds: 500));
        
        final verifyResponse = await getSiteMeasurements(projectId: projectId);
        if (verifyResponse.success && verifyResponse.data != null) {
          final rooms = verifyResponse.data!['rooms'] as List?;
          final roomExists = rooms?.any((room) => room['_id'] == roomId) ?? false;
          
          if (roomExists) {
            print('⚠️ Room still exists after delete - API bug detected');
            return ApiResponse<Map<String, dynamic>>(
              success: false,
              statusCode: 500,
              message: 'Room deletion failed - still exists in database',
            );
          } else {
            print('✅ Room successfully deleted and verified');
          }
        }
      }
      
      // Handle response data type conversion
      final responseData = response.data is Map 
          ? Map<String, dynamic>.from(response.data as Map<dynamic, dynamic>)
          : <String, dynamic>{};
      
      return ApiResponse(
        success: response.statusCode == 200,
        statusCode: response.statusCode ?? 200,
        message: responseData['message'] ?? 'Room deleted successfully',
        data: responseData,
      );
    } on DioException catch (e) {
      print('🚫 Delete room error: ${e.response?.statusCode} - ${e.response?.data}');
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  /// POST: Start timer for stage
  static Future<ApiResponse<Map<String, dynamic>>> startTimer({
    required String projectId,
    required String stageName,
  }) async {
    try {
      final response = await _dio.post(
        '/api/timer/start/$projectId',
        data: {'stageName': stageName},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to start timer',
      );
    }
  }

  /// GET: Get room data
  static Future<ApiResponse<Map<String, dynamic>>> getRoomData({
    required String projectId,
    required String roomId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/sitemeasurement/getroom/$projectId/$roomId',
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



  /// PUT: Reset site measurement stage
  static Future<ApiResponse<Map<String, dynamic>>> resetStage({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put('/api/stage2/sitemeasurement/$projectId');
      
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
        message: e.message ?? 'Failed to reset site measurement stage',
      );
    }
  }

  /// PUT: Complete site measurement stage
  static Future<ApiResponse<Map<String, dynamic>>> completeSiteMeasurement({
    required String projectId,
  }) async {
    try {
      print('✅ Completing Site Measurement for project: $projectId');
      final response = await _dio.put(
        '/api/sitemeasurement/completionstatus/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          receiveTimeout: const Duration(minutes: 5),
          sendTimeout: const Duration(minutes: 5),
        ),
      );
      print('✅ Complete Response: ${response.statusCode} - ${response.data}');
      
      // Handle "Already completed" as success
      if (response.statusCode == 400 && response.data is Map) {
        final message = response.data['message']?.toString().toLowerCase() ?? '';
        if (message.contains('already completed')) {
          return ApiResponse(
            success: true,
            statusCode: 200,
            message: 'Stage already completed',
            data: response.data is Map ? Map<String, dynamic>.from(response.data) : {},
          );
        }
      }
      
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
      print('❌ Complete Site Measurement Error: ${e.response?.statusCode}');
      print('❌ Error Data: ${e.response?.data}');
      
      // Handle "Already completed" as success even in exceptions
      if (e.response?.statusCode == 400 && e.response?.data is Map<String, dynamic>) {
        final message = (e.response!.data as Map<String, dynamic>)['message']?.toString().toLowerCase() ?? '';
        if (message.contains('already completed')) {
          return ApiResponse(
            success: true,
            statusCode: 200,
            message: 'Stage already completed',
            data: e.response?.data is Map ? Map<String, dynamic>.from(e.response!.data) : {},
          );
        }
      }
      
      String userFriendlyMessage;
      if (e.type == DioExceptionType.receiveTimeout || e.type == DioExceptionType.sendTimeout) {
        userFriendlyMessage = 'Operation is taking longer than expected. Please check your internet connection and try again.';
      } else if (e.type == DioExceptionType.connectionTimeout) {
        userFriendlyMessage = 'Unable to connect to server. Please check your internet connection.';
      } else if (e.response?.statusCode == 500) {
        userFriendlyMessage = 'Server error occurred. Please try again later.';
      } else if (e.response?.statusCode == 404) {
        userFriendlyMessage = 'Project not found. Please refresh and try again.';
      } else {
        if (e.response?.data != null && e.response!.data is Map<String, dynamic>) {
          userFriendlyMessage = (e.response!.data as Map<String, dynamic>)['message']?.toString() ?? 'Failed to complete site measurement. Please try again.';
        } else {
          userFriendlyMessage = 'Failed to complete site measurement. Please try again.';
        }
      }
      
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: userFriendlyMessage,
      );
    }
  }

  /// Sync rooms from requirement form to site measurement
  static Future<void> syncRoomsFromRequirementForm({
    required String projectId,
  }) async {
    try {
      print('🔄 Syncing rooms from requirement form to site measurement');
      
      // Get rooms from requirement form
      final reqFormResponse = await _dio.get('/api/requirementform/getrequirementform/$projectId');
      if (reqFormResponse.statusCode == 200 && reqFormResponse.data['ok'] == true) {
        final rooms = reqFormResponse.data['data']['rooms'] as List?;
        
        if (rooms != null && rooms.isNotEmpty) {
          print('📋 Found ${rooms.length} rooms in requirement form');
          
          // Create each room in site measurement
          for (var room in rooms) {
            final roomName = room['roomName'] ?? 'Unknown Room';
            print('➕ Creating room in site measurement: $roomName');
            
            await createRoom(
              projectId: projectId,
              name: roomName,
              length: 0.0, // Default values
              breadth: 0.0,
              height: 0.0,
            );
          }
          print('✅ Room sync completed');
        } else {
          print('ℹ️ No rooms found in requirement form');
        }
      }
    } catch (e) {
      print('❌ Room sync failed: $e');
    }
  }

  /// DELETE: Delete site measurement data (alternative to reset)
  static Future<ApiResponse<Map<String, dynamic>>> deleteSiteMeasurementData({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/sitemeasurement/deletesitemeasurement/$projectId',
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
        message: e.message ?? 'Failed to delete site measurement data',
      );
    }
  }

}
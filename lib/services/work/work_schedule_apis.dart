import 'dart:io';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/api_service_auth.dart';

class WorkScheduleService {
  // Get project work details
  static Future<ApiResponse<Map<String, dynamic>>> getProjectWork(String projectId) async {
    try {
      print('📊 Calling Project Work API: /api/worktasks/getprojectwork/$projectId');
      final response = await ApiService.dio.get('/api/worktasks/getprojectwork/$projectId');
      print('📊 Project Work API Response: ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Project Work API Error: ${e.message}');
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Get workers
  static Future<ApiResponse<List<Map<String, dynamic>>>> getWorkers(String organizationId) async {
    try {
      print('👷 Calling Workers API: /api/worktasks/$organizationId/getworkers');
      final response = await ApiService.dio.get('/api/worktasks/$organizationId/getworkers');
      print('👷 Workers API Response: ${response.data}');
      
      // Handle the response manually since API returns List but we need proper typing
      if (response.statusCode == 200 && response.data['ok'] == true) {
        final workersData = response.data['data'];
        List<Map<String, dynamic>> workers = [];
        
        if (workersData is List) {
          workers = List<Map<String, dynamic>>.from(workersData);
        } else if (workersData is Map) {
          workers = [Map<String, dynamic>.from(workersData)];
        }
        
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: response.statusCode!,
          message: response.data['message'] ?? 'Workers fetched successfully',
          data: workers,
        );
      }
      
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch workers',
        data: [],
      );
    } on DioException catch (e) {
      print('❌ Workers API Error: ${e.message}');
      return ApiResponse<List<Map<String, dynamic>>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed',
        data: [],
      );
    }
  }

  // Get project details
  static Future<ApiResponse<Map<String, dynamic>>> getProjectDetails(String projectId) async {
    try {
      print('📋 Calling Project Details API: /api/projectdetails/getprojectdetails/$projectId');
      final response = await ApiService.dio.get('/api/projectdetails/getprojectdetails/$projectId');
      print('📋 Project Details API Response: ${response.data}');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('❌ Project Details API Error: ${e.message}');
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Get daily schedule
  static Future<ApiResponse<Map<String, dynamic>>> getDailySchedule(String projectId) async {
    try {
      print('\n📅 === GET DAILY SCHEDULE API DEBUG ===');
      print('📍 Endpoint: /api/worktasks/getdailyschedule/$projectId');
      print('📋 Project ID: $projectId');
      
      final response = await ApiService.dio.get('/api/worktasks/getdailyschedule/$projectId');
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('   Data Type: ${response.data.runtimeType}');
      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        print('   Response Keys: ${data.keys.toList()}');
        if (data.containsKey('data')) {
          print('   Data Field Type: ${data['data'].runtimeType}');
          print('   Data Field Content: ${data['data']}');
        }
      }
      print('=== END GET DAILY SCHEDULE API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ GET DAILY SCHEDULE API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END GET DAILY SCHEDULE API ERROR ===\n');
      
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Create daily work schedule
  static Future<ApiResponse<Map<String, dynamic>>> createDailySchedule({
    required String projectId,
    required Map<String, dynamic> projectAssignee,
    required Map<String, dynamic> supervisorCheck,
    required List<Map<String, dynamic>> dailyTasks,
    List<File>? siteImages,
    List<File>? designPlanImages,
    List<File>? comparisonImages,
    File? actualImage,
    File? plannedImage,
  }) async {
    try {
      print('\n🚀 === CREATE DAILY SCHEDULE API DEBUG ===');
      print('📍 Endpoint: /api/worktasks/create/$projectId');
      print('📋 Project ID: $projectId');
      print('👤 Project Assignee: $projectAssignee');
      print('✅ Supervisor Check: $supervisorCheck');
      print('📝 Daily Tasks: $dailyTasks');
      print('🖼️ Site Images Count: ${siteImages?.length ?? 0}');
      print('🎨 Design Images Count: ${designPlanImages?.length ?? 0}');
      
      // Ensure all dates in dailyTasks are in ISO format
      final sanitizedDailyTasks = (dailyTasks as List).map((task) {
        final taskMap = Map<String, dynamic>.from(task);
        if (taskMap['datePlanned'] != null) {
          final dateValue = taskMap['datePlanned'];
          if (dateValue is String) {
            // If not in ISO format, try to parse and convert
            if (!dateValue.contains('T') || !dateValue.contains('Z')) {
              try {
                final parsed = DateTime.parse(dateValue);
                taskMap['datePlanned'] = parsed.toIso8601String();
                print('✅ Fixed datePlanned in API service: ${taskMap['datePlanned']}');
              } catch (e) {
                print('❌ Could not parse datePlanned: $dateValue');
              }
            }
          }
        }
        return taskMap;
      }).toList();
      
      FormData formData = FormData.fromMap({
        'projectAssignee': jsonEncode(projectAssignee),
        'supervisorCheck': jsonEncode(supervisorCheck),
        'dailyTasks': jsonEncode(sanitizedDailyTasks),
      });
      
      print('\n📦 FormData Fields:');
      print('   projectAssignee: ${jsonEncode(projectAssignee)}');
      print('   supervisorCheck: ${jsonEncode(supervisorCheck)}');
      print('   dailyTasks: ${jsonEncode(dailyTasks)}');

      if (siteImages != null) {
        for (var file in siteImages) {
          formData.files.add(MapEntry('siteImages', await MultipartFile.fromFile(file.path)));
        }
        print('   Added ${siteImages.length} site images');
      }
      if (designPlanImages != null) {
        for (var file in designPlanImages) {
          formData.files.add(MapEntry('designPlanImages', await MultipartFile.fromFile(file.path)));
        }
        print('   Added ${designPlanImages.length} design images');
      }
      if (comparisonImages != null) {
        for (var file in comparisonImages) {
          formData.files.add(MapEntry('comparison', await MultipartFile.fromFile(file.path)));
        }
        print('   Added ${comparisonImages.length} comparison images');
      }
      if (actualImage != null) {
        formData.files.add(MapEntry('actualImage', await MultipartFile.fromFile(actualImage.path)));
        print('   Added 1 actual image');
      }
      if (plannedImage != null) {
        formData.files.add(MapEntry('plannedImage', await MultipartFile.fromFile(plannedImage.path)));
        print('   Added 1 planned image');
      }

      print('\n📡 Sending API Request...');
      final response = await ApiService.dio.post('/api/worktasks/create/$projectId', data: formData);
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('=== END CREATE DAILY SCHEDULE API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ CREATE DAILY SCHEDULE API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('   Error Type: ${e.type}');
      print('=== END CREATE DAILY SCHEDULE API ERROR ===\n');
      
      // Extract user-friendly error message from API response
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      return ApiResponse(
        success: false, 
        statusCode: e.response?.statusCode ?? 0, 
        message: errorMessage,
      );
    }
  }

  // Upload daily image
  static Future<ApiResponse<Map<String, dynamic>>> uploadDailyImage({
    required String scheduleId,
    required String taskId,
    required String date,
    required List<File> files,
  }) async {
    try {
      print('\n📤 === UPLOAD DAILY IMAGE API DEBUG ===');
      print('📍 Endpoint: /api/worktasks/$scheduleId/task/$taskId/uploaddailyimage');
      print('📋 Schedule ID: $scheduleId');
      print('🆔 Task ID: $taskId');
      print('📅 Date: $date');
      print('🖼️ Files Count: ${files.length}');
      
      FormData formData = FormData.fromMap({'date': date});
      for (var file in files) {
        formData.files.add(MapEntry('files', await MultipartFile.fromFile(file.path)));
        print('📎 Added file: ${file.path}');
      }

      final response = await ApiService.dio.post('/api/worktasks/$scheduleId/task/$taskId/uploaddailyimage', data: formData);
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('=== END UPLOAD DAILY IMAGE API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ UPLOAD DAILY IMAGE API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END UPLOAD DAILY IMAGE API ERROR ===\n');
      
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Delete daily task
  static Future<ApiResponse<Map<String, dynamic>>> deleteDailyTask(String scheduleId, String taskId) async {
    try {
      final response = await ApiService.dio.delete('/api/worktasks/$scheduleId/$taskId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Generate PDF
  static Future<ApiResponse<Map<String, dynamic>>> generatePdf({
    required String projectId,
    String? scheduleId,
    Map<String, dynamic>? data,
  }) async {
    try {
      final url = scheduleId != null 
        ? '/api/worktasks/generatePdf/work/$projectId/$scheduleId'
        : '/api/worktasks/generatePdf/work/$projectId';

      final response = await ApiService.dio.post(url, data: data);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Update completion status
  static Future<ApiResponse<Map<String, dynamic>>> updateCompletionStatus(String projectId) async {
    try {
      final response = await ApiService.dio.put('/api/worktasks/completionstatus/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }
  static Future<ApiResponse<Map<String, dynamic>>> updateEvent({
    required String projectId,
    required String taskId,
    required Map<String, dynamic> projectAssignee,
    required Map<String, dynamic> supervisorCheck,
    required List<Map<String, dynamic>> dailyTasks,
    List<File>? siteImages,
    List<File>? designPlanImages,
  }) async {
    try {
      print('\n🔄 === UPDATE EVENT API DEBUG ===');
      print('📍 Endpoint: /api/worktasks/update/$projectId/$taskId');
      print('📋 Project ID: $projectId');
      print('🆔 Task ID: $taskId');
      print('👤 Project Assignee: $projectAssignee');
      print('✅ Supervisor Check: $supervisorCheck');
      print('📝 Daily Tasks: $dailyTasks');
      
      // Show exact JSON strings being sent
      final projectAssigneeJson = jsonEncode(projectAssignee);
      final supervisorCheckJson = jsonEncode(supervisorCheck);
      final dailyTasksJson = jsonEncode(dailyTasks);
      
      print('\n📦 EXACT JSON BEING SENT:');
      print('projectAssignee JSON: $projectAssigneeJson');
      print('supervisorCheck JSON: $supervisorCheckJson');
      print('dailyTasks JSON: $dailyTasksJson');
      
      FormData formData = FormData.fromMap({
        'projectAssignee': projectAssigneeJson,
        'supervisorCheck': supervisorCheckJson,
        'dailyTasks': dailyTasksJson,
      });
      
      print('\n📦 FormData fields:');
      for (var field in formData.fields) {
        print('  ${field.key}: ${field.value}');
      }
      
      if (siteImages != null) {
        for (var file in siteImages) {
          formData.files.add(MapEntry('siteImages', await MultipartFile.fromFile(file.path)));
        }
        print('   Added ${siteImages.length} site images');
      }
      if (designPlanImages != null) {
        for (var file in designPlanImages) {
          formData.files.add(MapEntry('designPlanImages', await MultipartFile.fromFile(file.path)));
        }
        print('   Added ${designPlanImages.length} design images');
      }
      
      print('\n📡 Sending PUT request to: /api/worktasks/update/$projectId/$taskId');
      final response = await ApiService.dio.put('/api/worktasks/update/$projectId/$taskId', data: formData);
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('=== END UPDATE EVENT API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ UPDATE EVENT API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END UPDATE EVENT API ERROR ===\n');
      
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }
  
  // Get work schedule
  static Future<ApiResponse<Map<String, dynamic>>> getWorkSchedule(String projectId) async {
    try {
      print('\n📊 === GET WORK SCHEDULE API DEBUG ===');
      print('📍 Endpoint: /api/worktasks/getworkschedule/$projectId');
      print('📋 Project ID: $projectId');
      
      final response = await ApiService.dio.get('/api/worktasks/getworkschedule/$projectId');
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('   Data Type: ${response.data.runtimeType}');
      if (response.data is Map) {
        final data = response.data as Map<String, dynamic>;
        print('   Response Keys: ${data.keys.toList()}');
        if (data.containsKey('data')) {
          print('   Data Field Type: ${data['data'].runtimeType}');
          print('   Data Field Content: ${data['data']}');
        }
      }
      print('=== END GET WORK SCHEDULE API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ GET WORK SCHEDULE API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END GET WORK SCHEDULE API ERROR ===\n');
      
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }
  // Get work schedule by date
  static Future<ApiResponse<Map<String, dynamic>>> getWorkScheduleByDate(String projectId, String date) async {
    try {
      final response = await ApiService.dio.get('/api/worktasks/getworkschedulebydate/$projectId/$date');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    } 
  }
  
  // Alternative create endpoint
  static Future<ApiResponse<Map<String, dynamic>>> createWorkTask({
    required String projectId,
    required Map<String, dynamic> taskData,
  }) async {
    try {
      print('\n🚀 === CREATE WORK TASK API DEBUG (Alternative) ===');
      print('📍 Endpoint: /api/worktasks/createworktask/$projectId');
      print('📋 Project ID: $projectId');
      print('📝 Task Data: $taskData');
      
      final response = await ApiService.dio.post('/api/worktasks/createworktask/$projectId', data: taskData);
      
      print('\n📨 API Response:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Data: ${response.data}');
      print('=== END CREATE WORK TASK API DEBUG ===\n');
      
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      print('\n❌ CREATE WORK TASK API ERROR:');
      print('   Status Code: ${e.response?.statusCode}');
      print('   Error Message: ${e.message}');
      print('   Response Data: ${e.response?.data}');
      print('=== END CREATE WORK TASK API ERROR ===\n');
      
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Download file URL
  static Future<ApiResponse<Map<String, dynamic>>> getDownloadUrl(String key) async {
    try {

      
      final response = await ApiService.dio.get(
        '/api/download-url',
        queryParameters: {
          'key': key,
          'filename': key,
        },
      );

      
      // Handle the download URL response directly
      if (response.statusCode == 200 && response.data != null) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: response.statusCode!,
          message: 'Download URL retrieved successfully',
          data: response.data as Map<String, dynamic>,
        );
      } else {
        return ApiResponse(
          success: false,
          statusCode: response.statusCode ?? 0,
          message: 'Failed to get download URL',
        );
      }
    } on DioException catch (e) {

      
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Get work task main - all stage information
  static Future<ApiResponse<Map<String, dynamic>>> getWorkTaskMain(String projectId) async {
    try {
      final response = await ApiService.dio.get('/api/worktasks/getworktaskmain/$projectId');
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.message ?? 'Failed');
    }
  }

  // Create a correction entry after work, sending imageData as an array
  static Future<ApiResponse<Map<String, dynamic>>> createCorrection({
    required String scheduleId,
    required List<dynamic> imageData, // array of objects, not files!
  }) async {
    try {
      final response = await ApiService.dio.post(
        '/api/worktasks/createcorrection/$scheduleId',
        data: {'imageData': imageData},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
          success: false,
          statusCode: e.response?.statusCode ?? 0,
          message: e.message ?? 'Failed');
    }
  }

// Upload images manually to a comparison, with "correctfiles" field, FormData
  static Future<ApiResponse<Map<String, dynamic>>> uploadSelectImageManually({
    required String scheduleId,
    required String comparisonId,
    required List<File> correctFiles,
  }) async {
    try {
      FormData formData = FormData();
      for (var file in correctFiles) {
        formData.files.add(
          MapEntry('correctfiles', await MultipartFile.fromFile(file.path)),
        );
      }
      final response = await ApiService.dio.put(
        '/api/worktasks/uploadselectimagemanually/$scheduleId/$comparisonId',
        data: formData,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed',
      );
    }
  }

// Upload "corrected" images after correction is done, field "files", FormData
  static Future<ApiResponse<Map<String, dynamic>>> uploadCorrectedImage({
    required String scheduleId,
    required String comparisonId,
    required List<File> files,
  }) async {
    try {
      FormData formData = FormData();
      for (var file in files) {
        formData.files.add(
          MapEntry('files', await MultipartFile.fromFile(file.path)),
        );
      }
      final response = await ApiService.dio.put(
        '/api/worktasks/uploadcorrectedimage/$scheduleId/$comparisonId',
        data: formData,
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed',
      );
    }
  }

// Update comment for a selected image
  static Future<ApiResponse<Map<String, dynamic>>> updateSelectImageComment({
    required String scheduleId,
    required String comparisonId,
    required String selectedImageId,
    required String comment,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '/api/worktasks/updateSelectimagecomment/$scheduleId/$comparisonId/$selectedImageId',
        data: {'comment': comment},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
          success: false,
          statusCode: e.response?.statusCode ?? 0,
          message: e.message ?? 'Failed');
    }
  }

// Delete a corrected image for a comparison
  static Future<ApiResponse<Map<String, dynamic>>> deleteCorrectedImage({
    required String scheduleId,
    required String comparisonId,
    required String imageId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/worktasks/deletecorrectedimages/$scheduleId/$comparisonId/$imageId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
          success: false,
          statusCode: e.response?.statusCode ?? 0,
          message: e.message ?? 'Failed');
    }
  }

// Delete a selected image by staff
  static Future<ApiResponse<Map<String, dynamic>>> deleteSelectImage({
    required String scheduleId,
    required String comparisonId,
    required String selectId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '/api/worktasks/deleteselectimages/$scheduleId/$comparisonId/$selectId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
          success: false,
          statusCode: e.response?.statusCode ?? 0,
          message: e.message ?? 'Failed');
    }
  }

// Update a stage/task deadline
  static Future<ApiResponse<Map<String, dynamic>>> updateWorkTaskDeadline({
    required String projectId,
    required String formId,
    required DateTime deadLine,
  }) async {
    try {
      // Use the same pattern as site measurement: /api/worktasks/deadline/projectId/stageId
      final response = await ApiService.dio.put(
        '/api/worktasks/deadline/$projectId/$formId',
        data: {'deadLine': deadLine.toIso8601String()},
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      return ApiResponse(
          success: false,
          statusCode: e.response?.statusCode ?? 0,
          message: e.message ?? 'Failed');
    }
  }
}
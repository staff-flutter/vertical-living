import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../core/api_service_auth.dart';
import 'work_schedule_apis.dart';

class DailyTaskImageService {
  static final ImagePicker _picker = ImagePicker();
  
  /// Upload images for a daily task
  static Future<ApiResponse<Map<String, dynamic>>> uploadTaskImages({
    required String scheduleId,
    required String taskId,
    required String date,
    required List<File> imageFiles,
  }) async {

    try {
      final response = await WorkScheduleService.uploadDailyImage(
        scheduleId: scheduleId,
        taskId: taskId,
        date: date,
        files: imageFiles,
      );

      return response;
    } catch (e) {
      
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to upload images: $e',
      );
    }
  }
  
  /// Pick images from gallery
  static Future<List<File>> pickImages() async {
    try {
      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      return pickedFiles.map((xFile) => File(xFile.path)).toList();
    } catch (e) {
      
      return [];
    }
  }
  
  /// Get task images from daily schedule
  static List<String> extractTaskImages(Map<String, dynamic>? taskData) {
    if (taskData == null) return [];
    
    final uploadedImages = taskData['uploadedImages'] as List? ?? [];
    List<String> allImageUrls = [];
    
    // Extract images from uploadedImages structure
    for (var dateGroup in uploadedImages) {
      final uploads = dateGroup['uploads'] as List? ?? [];
      for (var upload in uploads) {
        if (upload['url'] != null) {
          allImageUrls.add(upload['url'].toString());
        }
      }
    }
    
    return allImageUrls;
  }
  
  /// Refresh daily schedule to get updated images
  static Future<Map<String, dynamic>?> refreshTaskData({
    required String projectId,
    required String taskId,
  }) async {
    try {

      final response = await WorkScheduleService.getDailySchedule(projectId);
      
      if (response.success && response.data != null) {
        final scheduleData = response.data!['data'] as List?;
        if (scheduleData != null && scheduleData.isNotEmpty) {
          // Find the task in the schedule data
          for (var schedule in scheduleData) {
            if (schedule is Map<String, dynamic>) {
              final dailyTasks = schedule['dailyTasks'] as List?;
              if (dailyTasks != null) {
                for (var task in dailyTasks) {
                  if (task is Map<String, dynamic> && task['_id'] == taskId) {
                    
                    return task;
                  }
                }
              }
            }
          }
        }
      }

      return null;
    } catch (e) {
      
      return null;
    }
  }
}
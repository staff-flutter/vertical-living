import 'package:dio/dio.dart';
import 'core/api_service_auth.dart';

class CleaningApi {
  static Dio get dio {
    // Ensure ApiService is initialized
    final dioInstance = ApiService.dio;
    if (dioInstance.options.baseUrl.isEmpty) {
      
      // Fallback initialization
      dioInstance.options.baseUrl = 'https://houseofram.in';
    }
    return dioInstance;
  }

  static String _parseError(dynamic e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] != null) return data['message'].toString();
      if (e.message != null && e.message!.isNotEmpty) return e.message!;
      return "Network or server error. Please try again.";
    }
    return "Something went wrong. Please try again.";
  }

  // 1. Get all cleaning details
  static Future<Map<String, dynamic>> getProjectCleaning(String projectId) async {
    try {

      final res = await dio.get('/api/cleaning/$projectId');

      final data = res.data['data'];
      
      return data;
    } catch (e) {
      
      throw _parseError(e);
    }
  }

  // 2. Get single room details
  static Future<Map<String, dynamic>> getRoom(String projectId, String roomId) async {
    try {
      
      final res = await dio.get('/api/cleaning/$projectId/$roomId');

      return res.data['data'];
    } catch (e) {
      
      throw _parseError(e);
    }
  }

  // 3. Upload image/pdf files to a room
  static Future<List<dynamic>> uploadFiles(String projectId, String roomId, List<MultipartFile> files) async {
    try {
      final formData = FormData.fromMap({'files': files});
      final res = await dio.post('/api/cleaning/$projectId/$roomId/upload', data: formData);
      return res.data['data'] ?? [];
    } catch (e) { throw _parseError(e); }
  }

  // 4. Delete a file
  static Future<void> deleteFile(String projectId, String roomId, String fileId) async {
    try {
      await dio.delete('/api/cleaning/$projectId/$roomId/$fileId/file');
    } catch (e) { throw _parseError(e); }
  }

  // 5. Update room cleaned status
  static Future<void> updateRoomCleanedStatus(String projectId, String roomId, bool cleaned) async {
    try {
      await dio.put('/api/cleaning/$projectId/$roomId/cleaning-status', data: {
        'completelyCleaned': cleaned,
      });
    } catch (e) { throw _parseError(e); }
  }

  // 6. Update room notes
  static Future<Map<String, dynamic>> updateRoomNotes(String projectId, String roomId, String notes) async {
    try {
      final res = await dio.put('/api/cleaning/$projectId/room/$roomId/notes', data: {'notes': notes});
      return res.data['data'];
    } catch (e) { throw _parseError(e); }
  }

  // 7. Update cleaning stage deadline
  static Future<void> updateDeadline(String projectId, String formId, DateTime deadline) async {
    try {
      await dio.put('/api/cleaning/deadline/$projectId/$formId', data: {
        'deadLine': deadline.toIso8601String(),
      });
    } catch (e) { throw _parseError(e); }
  }

  // 8. Mark cleaning and sanitation as completed
  static Future<void> markCompleted(String projectId) async {
    try {
      
      final res = await dio.put('/api/cleaning/completionstatus/$projectId');
      
    } catch (e) {
      
      throw _parseError(e);
    }
  }
}

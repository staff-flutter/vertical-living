import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/models/staff assignement request.dart';

import '../core/api_service_auth.dart';

// List of valid stage names used for validation
const List<String> VALID_STAGES = [
  'RequirementFormModel', 'SiteMeasurementModel', 'SampleDesignModel',
  'TechnicalConsultationModel', 'PaymentConfirmationModel',
  'OrderMaterialHistoryModel', 'MaterialArrivalModel',
  'WorkMainStageScheduleModel', 'InstallationModel',
  'QualityCheckupModel', 'CleaningAndSanitationModel', 'ProjectDeliveryModel'
];

class StaffAssignmentService {
  /// Gets the assigned staff for a specific project stage from local storage.
  Future<Map<String, String>?> getStageAssignment({
    required String projectId,
    required String stageName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'staff_assignment_${projectId}_$stageName';
      final assignmentJson = prefs.getString(key);
      
      if (assignmentJson != null) {
        final Map<String, dynamic> data = jsonDecode(assignmentJson);
        return {
          'staffId': data['staffId'] as String,
          'staffName': data['staffName'] as String,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Saves the assigned staff for a specific project stage to local storage.
  Future<void> saveStageAssignment({
    required String projectId,
    required String stageName,
    required String staffId,
    required String staffName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'staff_assignment_${projectId}_$stageName';
      final assignmentData = {
        'staffId': staffId,
        'staffName': staffName,
        'assignedAt': DateTime.now().toIso8601String(),
      };
      await prefs.setString(key, jsonEncode(assignmentData));
    } catch (e) {
      // Handle error silently
    }
  }

  /// Removes the assigned staff for a specific project stage from local storage.
  Future<void> removeStageAssignment({
    required String projectId,
    required String stageName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'staff_assignment_${projectId}_$stageName';
      await prefs.remove(key);
    } catch (e) {
      // Handle error silently
    }
  }

  // IMPORTANT: You MUST change this URL to the actual host where your Flask API is running.
  // Use http://10.0.2.2:5000 for Android emulator.
  // Use http://127.0.0.1:5000 if running Flutter in a web browser, or your local IP for a physical device.

  /// Assigns a staff member to a specific project stage via a PUT request.
  ///
  /// Throws an Exception on network error or HTTP status code >= 400.
  Future<StaffAssignmentResponse> assignStaff({
    required String projectId,
    required String staffId,
    required String stageName,
    required String callingUserRole, // Used by server for authorization checks
  }) async {
    if (!VALID_STAGES.contains(stageName)) {
      throw Exception('Invalid stage name provided: $stageName');
    }

    final requestBody = StaffAssignmentRequest(
      projectid: projectId,
      staffid: staffId,
      callingUserId: callingUserRole,
    );

    try {

      final response = await ApiService.dio.put(
        '/api/assignstafftostage/$projectId/$staffId/$stageName',
        data: requestBody.toJson(),
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        return StaffAssignmentResponse.fromJson(response.data);
      } else if (response.statusCode == 403) {
        final errorMessage = response.data['message'] ?? 'Authorization Failed.';
        return StaffAssignmentResponse(message: errorMessage, success: false);
      }

      final errorMessage = response.data['message'] ??
          'API failed with status ${response.statusCode}';
      throw Exception(errorMessage);
    } catch (e) {
      // Handle network errors (e.g., connection refused, DNS lookup failure)
      throw Exception('Network error during staff assignment: $e');
    }
  }
}
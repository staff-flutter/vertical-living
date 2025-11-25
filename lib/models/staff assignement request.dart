class StaffAssignmentRequest {
  final String projectid;
  final String staffid;
  final String callingUserId; // User ID of the person making the API call (Owner, CTO, or Staff)

  StaffAssignmentRequest({
    required this.projectid,
    required this.staffid,
    required this.callingUserId,
  });

  /// Converts the Dart object into a JSON format expected by the Python API.
  Map<String, dynamic> toJson() {
    return {
      'projectid': projectid,
      'staffid': staffid,
      'calling_user_id': callingUserId,
    };
  }
}

class StaffAssignmentResponse {
  final String message;
  final bool success;
  final String? assignedStaffName;

  StaffAssignmentResponse({
    required this.message,
    required this.success,
    this.assignedStaffName,
  });

  /// Factory constructor to parse the JSON response from the API.
  factory StaffAssignmentResponse.fromJson(Map<String, dynamic> json) {
    // Check for success indicators: 'ok' field or 200 status with success message
    final bool isSuccess = json['ok'] == true || 
                          (json['message']?.toString().toLowerCase().contains('success') == true);

    // Extract staff name from assignedTo field
    String? staffName;
    if (json['data'] != null && json['data']['assignedTo'] != null) {
      staffName = json['data']['assignedTo']['staffName'] as String?;
    }

    return StaffAssignmentResponse(
      message: json['message'] ?? 'Unknown response message',
      success: isSuccess,
      assignedStaffName: staffName,
    );
  }
}
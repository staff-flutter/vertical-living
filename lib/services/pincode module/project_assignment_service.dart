// import 'package:dio/dio.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// class ProjectAssignmentService {
//   static final Dio _dio = ApiService.dio;

//   static Map<String, dynamic> _handleError(Object e) {
//     if (e is DioException) {
//       if (e.response?.data is Map<String, dynamic>) {
//         return e.response!.data;
//       }
//       return {
//         'ok': false,
//         'message': e.response?.data?.toString() ?? 'An unknown error occurred',
//       };
//     }
//     return {'ok': false, 'message': e.toString()};
//   }

//   // Assign a project to a vendor with auto-generated terms & conditions
//   static Future<Map<String, dynamic>> assignProject({
//     required String organizationId,
//     required String projectId,
//     required String partnerId,
//     String? customTerms,
//     String? notes,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/pincode/project-assignment/assign-project',
//         data: {
//           'organizationId': organizationId,
//           'projectId': projectId,
//           'partnerId': partnerId,
//           if (customTerms != null) 'customTerms': customTerms,
//           if (notes != null) 'notes': notes,
//         },
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Update assignment status (accept/reject) and acknowledgement
//   static Future<Map<String, dynamic>> updateAssignment(
//     String assignmentId, {
//     required String status,
//     String? notes,
//     String? projectId,
//     String? partnerId,
//   }) async {
//     try {
//       final response = await _dio.patch(
//         '/api/pincode/project-assignment/update/$assignmentId',
//         data: {
//           'status': status,
//           if (notes != null) 'notes': notes,
//           if (projectId != null) 'projectId': projectId,
//           if (partnerId != null) 'partnerId': partnerId,
//         },
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get all assignments with filters, search & pagination
//   // NOTE: filter param names are inferred from the Partner Project Allocation UI
//   // (Project dropdown, Vendors dropdown, Assignment Status dropdown, From/To Date).
//   // Confirm against actual backend query keys and adjust if they differ.
//   static Future<Map<String, dynamic>> getAllAssignments({
//     required String organizationId,
//     int page = 1,
//     int limit = 10,
//     String? projectId,
//     String? partnerId,
//     String? status,
//     String? search,
//     String? fromDate,
//     String? toDate,
//   }) async {
//     try {
//       final queryParameters = <String, dynamic>{
//         'organizationId': organizationId,
//         'page': page,
//         'limit': limit,
//         if (projectId != null) 'projectId': projectId,
//         if (partnerId != null) 'partnerId': partnerId,
//         if (status != null) 'status': status,
//         if (search != null) 'search': search,
//         if (fromDate != null) 'fromDate': fromDate,
//         if (toDate != null) 'toDate': toDate,
//       };

//       final response = await _dio.get(
//         '/api/pincode/project-assignment/get-all',
//         queryParameters: queryParameters,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get single assignment details (with project & vendor info)
//   static Future<Map<String, dynamic>> getSingleAssignment(
//     String assignmentId,
//   ) async {
//     try {
//       final response = await _dio.get(
//         '/api/pincode/project-assignment/get-assignment/$assignmentId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Delete an assignment record
//   static Future<Map<String, dynamic>> deleteAssignment(
//     String assignmentId,
//   ) async {
//     try {
//       final response = await _dio.delete(
//         '/api/pincode/project-assignment/delete-assignment/$assignmentId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get assignment details via public link (no auth) - used for the
//   // WhatsApp/Copy URL acknowledgement link shared with partners
//   static Future<Map<String, dynamic>> getPublicAssignment(
//     String assignmentId,
//   ) async {
//     try {
//       final response = await _dio.get(
//         '/api/pincode/project-assignment/public/$assignmentId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Accept assignment via public link (digital acknowledgement) - no auth
//   static Future<Map<String, dynamic>> publicAcceptAssignment(
//     String assignmentId,
//   ) async {
//     try {
//       final response = await _dio.patch(
//         '/api/pincode/project-assignment/public-accept/$assignmentId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }
// }
import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ProjectAssignmentService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      if (e.response?.data is Map<String, dynamic>) {
        return e.response!.data;
      }
      return {
        'ok': false,
        'message': e.response?.data?.toString() ?? 'An unknown error occurred',
      };
    }
    return {'ok': false, 'message': e.toString()};
  }

  // Assign a project to a vendor with auto-generated terms & conditions
  static Future<Map<String, dynamic>> assignProject({
    required String organizationId,
    required String projectId,
    required String partnerId,
    String? customTerms,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        '/api/pincode/project-assignment/assign-project',
        data: {
          'organizationId': organizationId,
          'projectId': projectId,
          'partnerId': partnerId,
          if (customTerms != null) 'customTerms': customTerms,
          if (notes != null) 'notes': notes,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update assignment status (accept/reject) and acknowledgement.
  //
  // NOTE: now also supports editing which project/partner an assignment
  // points to, and its custom terms — the web "Review Assignment" screen
  // lets you edit Project Target / Assign Partner / Digital Terms while in
  // Edit mode, not just status/notes. customTerms uses the same key as the
  // create route ('customTerms') for consistency.
  static Future<Map<String, dynamic>> updateAssignment(
    String assignmentId, {
    required String status,
    String? notes,
    String? projectId,
    String? partnerId,
    String? customTerms,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/pincode/project-assignment/update/$assignmentId',
        data: {
          'status': status,
          if (notes != null) 'notes': notes,
          if (projectId != null) 'projectId': projectId,
          if (partnerId != null) 'partnerId': partnerId,
          if (customTerms != null) 'customTerms': customTerms,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get all assignments with filters, search & pagination
  // NOTE: filter param names are inferred from the Partner Project Allocation UI
  // (Project dropdown, Vendors dropdown, Assignment Status dropdown, From/To Date).
  // Confirm against actual backend query keys and adjust if they differ.
  static Future<Map<String, dynamic>> getAllAssignments({
    required String organizationId,
    int page = 1,
    int limit = 10,
    String? projectId,
    String? partnerId,
    String? status,
    String? search,
    String? fromDate,
    String? toDate,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
        if (projectId != null) 'projectId': projectId,
        if (partnerId != null) 'partnerId': partnerId,
        if (status != null) 'status': status,
        if (search != null) 'search': search,
        if (fromDate != null) 'fromDate': fromDate,
        if (toDate != null) 'toDate': toDate,
      };

      final response = await _dio.get(
        '/api/pincode/project-assignment/get-all',
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get single assignment details (with project & vendor info)
  static Future<Map<String, dynamic>> getSingleAssignment(
    String assignmentId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/pincode/project-assignment/get-assignment/$assignmentId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Delete an assignment record
  static Future<Map<String, dynamic>> deleteAssignment(
    String assignmentId,
  ) async {
    try {
      final response = await _dio.delete(
        '/api/pincode/project-assignment/delete-assignment/$assignmentId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get assignment details via public link (no auth) - used for the
  // WhatsApp/Copy URL acknowledgement link shared with partners
  static Future<Map<String, dynamic>> getPublicAssignment(
    String assignmentId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/pincode/project-assignment/public/$assignmentId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Accept assignment via public link (digital acknowledgement) - no auth
  static Future<Map<String, dynamic>> publicAcceptAssignment(
    String assignmentId,
  ) async {
    try {
      final response = await _dio.patch(
        '/api/pincode/project-assignment/public-accept/$assignmentId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}

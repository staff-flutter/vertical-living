import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_logger.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/views/permissions/appuser.dart';
import 'package:vertical_living/views/permissions/permissiondata.dart';

/// User + permission management for the OWNER role.
/// Wraps APIs 68, 69, 70, 71, 72.
///
/// Uses the shared ApiService.dio client (cookies, loading interceptor,
/// 401 handling) instead of creating its own Dio instance, so it behaves
/// exactly like the rest of the app's services.
class OrgUserService {
  /// API 68 — POST /api/orgs/registeruser/:organizationId/:role
  /// Register a new user (CTO / Worker / Client / Staff). OWNER only.
  /// [role] must be one of: CTO, worker, client, staff.
  static Future<ApiResponse<AppUser>> registerUser({
    required String organizationId,
    required String role,
    required String name,
    required String email,
    required String password,
    required String phoneNo,
  }) async {
    const endpoint = 'registerOrgUser';
    final url = '/api/orgs/registeruser/$organizationId/$role';
    final body = {
      'name': name,
      'email': email,
      'password': password,
      'phoneNo': phoneNo,
    };

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await ApiService.dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        if (data['ok'] == true) {
          return ApiResponse<AppUser>(
            success: true,
            statusCode: response.statusCode!,
            message: data['message'] ?? 'User registered successfully',
            data: AppUser.fromJson(Map<String, dynamic>.from(data['data'])),
          );
        }
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to register user',
        errorCode: 'REGISTER_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// API 70 — GET /api/orgs/getalluser/:organizationId
  /// Get all users under an organization (all roles). OWNER only.
  static Future<ApiResponse<List<AppUser>>> getAllUsers(
    String organizationId,
  ) async {
    const endpoint = 'getAllOrgUsers';
    final url = '/api/orgs/getalluser/$organizationId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await ApiService.dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        final List rawUsers = data['data'] ?? [];
        final users = rawUsers
            .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        return ApiResponse<List<AppUser>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Users fetched successfully',
          data: users,
        );
      }

      if (response.statusCode == 404) {
        return ApiResponse<List<AppUser>>(
          success: true,
          statusCode: 200,
          message: 'No users found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch users',
        errorCode: 'FETCH_ERROR',
        data: [],
      );
    } catch (e, stackTrace) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
        data: [],
      );
    }
  }

  /// API 71 — GET /api/orgs/getsingleuser/:userId
  /// Get a single user by ID (any role). OWNER only.
  static Future<ApiResponse<AppUser>> getSingleUser(String userId) async {
    const endpoint = 'getSingleOrgUser';
    final url = '/api/orgs/getsingleuser/$userId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await ApiService.dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        return ApiResponse<AppUser>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'User fetched successfully',
          data: AppUser.fromJson(Map<String, dynamic>.from(data['data'])),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch user',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// API 69 — PUT /api/orgs/updatepermission/:userId
  /// Update permissions for any user (staff / worker / client / CTO). OWNER only.
  static Future<ApiResponse<AppUser>> updatePermission(
    String userId,
    PermissionData permission,
  ) async {
    const endpoint = 'updateOrgUserPermission';
    final url = '/api/orgs/updatepermission/$userId';
    final body = {'permission': permission.toJson()};

    try {
      ApiLogger.logRequest('PUT', 'https://houseofram.in$url', body);

      final response = await ApiService.dio.put(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        return ApiResponse<AppUser>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Permission updated successfully',
          data: AppUser.fromJson(Map<String, dynamic>.from(data['data'])),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update permission',
        errorCode: 'UPDATE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// API 72 — DELETE /api/orgs/deleteuser/:userId
  /// Delete a user (Staff / Worker / Client / CTO). OWNER only.
  static Future<ApiResponse<String>> deleteUser(String userId) async {
    const endpoint = 'deleteOrgUser';
    final url = '/api/orgs/deleteuser/$userId';

    try {
      ApiLogger.logRequest('DELETE', 'https://houseofram.in$url', null);

      final response = await ApiService.dio.delete(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        return ApiResponse<String>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'User deleted successfully',
          data: (data['deletedId'] ?? userId).toString(),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete user',
        errorCode: 'DELETE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }
}

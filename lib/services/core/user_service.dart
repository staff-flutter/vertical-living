
import 'package:vertical_living/models/user_role.dart';
import 'api_service_auth.dart';

class UserService {
  static Future<String?> getCurrentUserId() async {
    final role = await ApiService.getCurrentUserRole();
    print('🔍 Current user role: $role');
    if (role == null) return null;
    
    final authResponse = await _getAuthResponse(role);
    print('🔍 Auth response success: ${authResponse.success}');
    print('🔍 Auth response data: ${authResponse.data}');
    
    if (authResponse.success && authResponse.data != null) {
      String? userId;
      switch (role) {
        case UserRole.owner:
          userId = authResponse.data!['userId'];
          break;
        case UserRole.cto:
          userId = authResponse.data!['ctoId'] ?? authResponse.data!['userId'];
          break;
        case UserRole.staff:
          userId = authResponse.data!['staffId'] ?? authResponse.data!['userId'];
          break;
        case UserRole.worker:
          userId = authResponse.data!['workerId'] ?? authResponse.data!['userId'];
          break;
        case UserRole.client:
          userId = authResponse.data!['clientId'] ?? authResponse.data!['userId'];
          break;
      }
      print('🔍 Extracted user ID: $userId');
      return userId;
    }
    return null;
  }

  static Future<ApiResponse<Map<String, dynamic>>> _getAuthResponse(UserRole role) {
    switch (role) {
      case UserRole.owner:
        return ApiService.isAuthenticated();
      case UserRole.cto:
        return ApiService.isAuthenticatedCTO();
      case UserRole.staff:
        return ApiService.isAuthenticatedStaff();
      case UserRole.worker:
        return ApiService.isAuthenticatedWorker();
      case UserRole.client:
        return ApiService.isAuthenticatedClient();
    }
  }

  /// Get current user's name from authentication response
  static Future<String?> getCurrentUserName() async {
    final role = await ApiService.getCurrentUserRole();
    if (role == null) return null;
    
    final authResponse = await _getAuthResponse(role);
    if (authResponse.success && authResponse.data != null) {
      String? userName;
      switch (role) {
        case UserRole.owner:
          userName = authResponse.data!['ownerName'] ?? 
                     authResponse.data!['name'] ?? 
                     authResponse.data!['userName'];
          break;
        case UserRole.cto:
          userName = authResponse.data!['ctoName'] ?? 
                     authResponse.data!['name'] ?? 
                     authResponse.data!['userName'];
          break;
        case UserRole.staff:
          userName = authResponse.data!['staffName'] ?? 
                     authResponse.data!['name'] ?? 
                     authResponse.data!['userName'];
          break;
        case UserRole.worker:
          userName = authResponse.data!['workerName'] ?? 
                     authResponse.data!['name'] ?? 
                     authResponse.data!['userName'];
          break;
        case UserRole.client:
          userName = authResponse.data!['clientName'] ?? 
                     authResponse.data!['name'] ?? 
                     authResponse.data!['userName'];
          break;
      }
      return userName;
    }
    return null;
  }
}
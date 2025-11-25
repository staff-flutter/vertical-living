import '../models/user_role.dart';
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
      final userId = authResponse.data!['userId'];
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
}
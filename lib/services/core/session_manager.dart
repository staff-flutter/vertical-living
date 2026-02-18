import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class SessionManager {
  static const String _lastValidationKey = 'last_session_validation';
  static const Duration _validationInterval = Duration(minutes: 5);

  /// Check if session validation is needed (every 5 minutes)
  static Future<bool> needsValidation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastValidation = prefs.getInt(_lastValidationKey);
      
      if (lastValidation == null) return true;
      
      final lastValidationTime = DateTime.fromMillisecondsSinceEpoch(lastValidation);
      final now = DateTime.now();
      
      return now.difference(lastValidationTime) > _validationInterval;
    } catch (e) {
      return true; // Validate on error
    }
  }

  /// Validate session and update last validation time
  static Future<bool> validateAndUpdateSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userRoleString = prefs.getString('user_role');
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      
      if (!isLoggedIn || userRoleString == null) {
        return false;
      }
      
      final userRole = _parseRole(userRoleString);
      final isValid = await ApiService.validateSession(userRole);
      
      if (isValid) {
        // Update last validation time
        await prefs.setInt(_lastValidationKey, DateTime.now().millisecondsSinceEpoch);
      } else {
        // Clear session data if invalid
        await ApiService.clearAllAppData();
      }
      
      return isValid;
    } catch (e) {
      print('🔐 SessionManager: Validation failed - $e');
      return false;
    }
  }

  /// Clear validation timestamp
  static Future<void> clearValidationTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_lastValidationKey);
    } catch (e) {
      // Ignore errors
    }
  }

  static UserRole _parseRole(String roleString) {
    for (var role in UserRole.values) {
      if (role.toString().split('.').last == roleString) {
        return role;
      }
    }
    return UserRole.owner;
  }
}
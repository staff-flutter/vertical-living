import 'dart:convert';

class ApiLogger {
  static const String _tag = '🔗 API_LOG';

  static void logRequest(String method, String url, Map<String, dynamic>? body) {

    if (body != null) {
      
    }

  }

  static void logApiResponse(
      String endpoint,
      int statusCode,
      String message,
      String? errorCode,
      Map<String, dynamic>? data,
      ) {

    if (errorCode != null) {
      
    }
    if (data != null) {
      
    }
    
  }

  static void logError(String endpoint, String error, StackTrace? stackTrace) {

    if (stackTrace != null) {
      
    }

  }
}

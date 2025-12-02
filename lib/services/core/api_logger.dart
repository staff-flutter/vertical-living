import 'dart:convert';

class ApiLogger {
  static const String _tag = '🔗 API_LOG';

  static void logRequest(String method, String url, Map<String, dynamic>? body) {
    print('\n$_tag ════════════════════════════════════════');
    print('$_tag REQUEST');
    print('$_tag ════════════════════════════════════════');
    print('$_tag Method: $method');
    print('$_tag URL: $url');
    if (body != null) {
      print('$_tag Body: ${jsonEncode(body)}');
    }
    print('$_tag Time: ${DateTime.now().toString()}');
    print('$_tag ════════════════════════════════════════\n');
  }

  static void logApiResponse(
      String endpoint,
      int statusCode,
      String message,
      String? errorCode,
      Map<String, dynamic>? data,
      ) {
    print('\n$_tag ════════════════════════════════════════');
    print('$_tag API RESPONSE - $endpoint');
    print('$_tag ════════════════════════════════════════');
    print('$_tag Status: $statusCode');
    print('$_tag Message: $message');
    if (errorCode != null) {
      print('$_tag Error Code: $errorCode');
    }
    if (data != null) {
      print('$_tag Data: ${jsonEncode(data)}');
    }
    print('$_tag ════════════════════════════════════════\n');
  }

  static void logError(String endpoint, String error, StackTrace? stackTrace) {
    print('\n$_tag ════════════════════════════════════════');
    print('$_tag ERROR - $endpoint');
    print('$_tag ════════════════════════════════════════');
    print('$_tag Error: $error');
    if (stackTrace != null) {
      print('$_tag Stack Trace: $stackTrace');
    }
    print('$_tag Time: ${DateTime.now().toString()}');
    print('$_tag ════════════════════════════════════════\n');
  }
}

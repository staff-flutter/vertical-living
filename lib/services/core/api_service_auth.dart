import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/loading/loading_manager.dart';
import 'api_logger.dart';

class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final String message;
  final T? data;
  final String? errorCode;

  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
    this.errorCode,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, int statusCode) {
    // Handle different data types properly
    dynamic data = json['data'];

    // Convert Map with dynamic keys to Map<String, dynamic>
    if (data is Map && data is! Map<String, dynamic>) {
      data = Map<String, dynamic>.from(data as Map);
    }
    // For getDailySchedule API, preserve the entire response structure
    else if (data is List && T.toString().contains('Map<String, dynamic>')) {
      // Return the full response including the data array
      data = json;
    }

    return ApiResponse(
      success: json['ok'] == true || statusCode == 200 || statusCode == 201,
      statusCode: statusCode,
      message: json['message'] ?? 'Unknown error',
      data: data,
      errorCode: json['error_code'] ?? json['code'],
    );
  }
}

class ApiService {
  static late Dio _dio;
  static final Dio externalDio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
    ),
  );
  static late PersistCookieJar _cookieJar;
  static bool _isClearingSession = false;

  static Dio get dio => _dio;
  // import 'dart:convert';

  static Future<void> initialize() async {
    Directory appDocDir = await getApplicationDocumentsDirectory();
    _cookieJar = PersistCookieJar(
      storage: FileStorage('${appDocDir.path}/.cookies/'),
    );
    _dio = Dio(
      BaseOptions(
        baseUrl: 'https://houseofram.in',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 20),
      ),
    );

    _dio.interceptors.add(CookieManager(_cookieJar));

    // Clear cache on fresh install
    await _clearCacheOnFreshInstall();

    // Add loading interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.extra['isRetry'] == true) {
            return handler.next(options);
          }
          final url = options.uri.toString();
          final shouldSkipLoading = url.contains('/isauthenticated') ||
              url.contains('/refreshtoken') ||
              options.uri.path.contains('/upload') ||
              options.uri.path.contains('/download');
          
          options.extra['showLoading'] = !shouldSkipLoading;

          if (LoadingManager.loadingBloc != null && !shouldSkipLoading) {
            LoadingManager.showLoading(message: 'Loading...');
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (response.requestOptions.extra['isRetry'] == true) {
            return handler.next(response);
          }
          final shouldShowLoading = response.requestOptions.extra['showLoading'] == true;
          if (LoadingManager.loadingBloc != null && shouldShowLoading) {
            LoadingManager.hideLoading();
          }
          return handler.next(response);
        },
        onError: (error, handler) async {
          if (error.requestOptions.extra['isRetry'] == true) {
            return handler.next(error);
          }

          // --- RETRY LOGIC ---
          final extra = error.requestOptions.extra;
          final bool noRetry = extra['noRetry'] == true;
          final bool isGet = error.requestOptions.method.toUpperCase() == 'GET';

          bool isRetryable(DioException err) {
            return err.type == DioExceptionType.connectionTimeout ||
                   err.type == DioExceptionType.receiveTimeout ||
                   err.type == DioExceptionType.sendTimeout ||
                   err.type == DioExceptionType.connectionError ||
                   (err.response?.statusCode != null && [502, 503, 504].contains(err.response!.statusCode));
          }

          int retryCount = 0;
          DioException currentError = error;

          while (isGet && !noRetry && retryCount < 2 && isRetryable(currentError)) {
            final delay = retryCount == 0 ? const Duration(seconds: 1) : const Duration(seconds: 2);
            await Future.delayed(delay);

            try {
              final newExtra = Map<String, dynamic>.from(extra);
              newExtra['isRetry'] = true;
              
              final newOptions = currentError.requestOptions.copyWith(extra: newExtra);

              final response = await _dio.fetch(newOptions);
              // Success!
              final shouldShowLoading = extra['showLoading'] == true;
              if (LoadingManager.loadingBloc != null && shouldShowLoading) {
                LoadingManager.hideLoading();
              }
              response.requestOptions.extra.remove('isRetry');
              return handler.resolve(response);
            } on DioException catch (e) {
              retryCount++;
              currentError = e; // Check if the new error is retryable in the next loop
            }
          }
          // --- END RETRY LOGIC ---

          // Final failure or no retry happened. Proceed with normal path.
          final shouldShowLoading = extra['showLoading'] == true;
          if (LoadingManager.loadingBloc != null && shouldShowLoading) {
            LoadingManager.hideLoading();
          }

          void logErrorDetail(DioException e) {
            final pathOnly = e.requestOptions.uri.path;
            final responseBody = e.response?.data?.toString() ?? '';
            final truncatedBody = responseBody.length > 200 ? '${responseBody.substring(0, 200)}...' : responseBody;
            final logMessage = '${e.type} | ${e.requestOptions.method} $pathOnly | Status: ${e.response?.statusCode} | Body: $truncatedBody';
            ApiLogger.logError('ApiService.onError', logMessage, e.stackTrace);
          }

          // Handle 401 - session expired
          if (currentError.response?.statusCode == 401) {
            final pathLower = currentError.requestOptions.path.toLowerCase();
            final isAuthEndpoint = pathLower.contains('login') || pathLower.contains('otp') || pathLower.contains('register');

            if (!isAuthEndpoint) {
              logErrorDetail(currentError);
              
              if (!_isClearingSession) {
                _isClearingSession = true;
                try {
                  await clearSessionOnly();
                } finally {
                  _isClearingSession = false;
                }
              }

              return handler.reject(
                DioException(
                  requestOptions: currentError.requestOptions,
                  error: 'Session expired. Please login again.',
                  type: DioExceptionType.badResponse,
                  response: currentError.response,
                  stackTrace: currentError.stackTrace,
                ),
              );
            }
          }

          // Map other errors to friendly messages directly in the interceptor
          logErrorDetail(currentError);
          final friendlyMessage = getDetailedErrorMessage(currentError);
          return handler.reject(
            DioException(
              requestOptions: currentError.requestOptions,
              error: friendlyMessage,
              type: currentError.type,
              response: currentError.response,
              stackTrace: currentError.stackTrace,
            ),
          );
        },
      ),
    );
  }

  static Future<UserRole?> getCurrentUserRole() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userRoleString = prefs.getString('user_role');
      if (userRoleString != null) {
        return _parseRole(userRoleString);
      }
      return null;
    } catch (e, stackTrace) {
      ApiLogger.logError('getCurrentUserRole', e.toString(), stackTrace);
      return null;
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

  static Future<void> _clearCacheOnFreshInstall() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isFirstRun = prefs.getBool('is_first_run') ?? true;

      if (isFirstRun) {
        // Clear all SharedPreferences except login state
        final keys = prefs.getKeys();
        for (String key in keys) {
          if (key != 'is_logged_in' && key != 'user_role') {
            await prefs.remove(key);
          }
        }

        // Clear all cookies
        await _cookieJar.deleteAll();

        // Mark as not first run
        await prefs.setBool('is_first_run', false);
      }
    } catch (e, stackTrace) {
      ApiLogger.logError('_clearCacheOnFreshInstall', e.toString(), stackTrace);
    }
  }

  static Future<void> clearAllAppData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Only clear when explicitly logging out, not on session validation failure
      await prefs.clear();
      await _cookieJar.deleteAll();
    } catch (e, stackTrace) {
      ApiLogger.logError('clearAllAppData', e.toString(), stackTrace);
    }
  }

  static Future<void> clearSessionOnly() async {
    try {
      // Clear only session-related data, preserve login state for auto-login
      await _cookieJar.deleteAll();
    } catch (e, stackTrace) {
      ApiLogger.logError('clearSessionOnly', e.toString(), stackTrace);
    }
  }

  static Future<ApiResponse<dynamic>> refreshToken(UserRole role) async {
    String endpoint;
    switch (role) {
      case UserRole.owner:
        endpoint = '/api/auth/refreshtoken';
        break;
      case UserRole.cto:
        endpoint = '/api/auth/CTO/refreshtoken';
        break;
      case UserRole.staff:
        endpoint = '/api/auth/staff/refreshtoken';
        break;
      case UserRole.worker:
        endpoint = '/api/auth/worker/refreshtoken';
        break;
      case UserRole.client:
        endpoint = '/api/auth/client/refreshtoken';
        break;
      default:
        endpoint = '/api/auth/refreshtoken';
    }

    try {
      final response = await _dio.get(endpoint);
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioError catch (e) {
      // Handle 404 errors gracefully - endpoint might not exist
      if (e.response?.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Refresh token endpoint not implemented',
        );
      }
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message.toString(),
      );
    }
  }

  static Future<bool> validateSession(UserRole role) async {
    try {
      ApiResponse<Map<String, dynamic>> response;

      switch (role) {
        case UserRole.owner:
          response = await isAuthenticated();
          break;
        case UserRole.cto:
          response = await isAuthenticatedCTO();
          break;
        case UserRole.staff:
          response = await isAuthenticatedStaff();
          break;
        case UserRole.worker:
          response = await isAuthenticatedWorker();
          break;
        case UserRole.client:
          response = await isAuthenticatedClient();
          break;
        default:
          response = await isAuthenticated();
      }

      return response.success;
    } catch (e) {
      print('🔐 ApiService: Session validation failed - $e');
      return false;
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> isAuthenticated() async {
    try {
      final response = await _dio.get('/api/auth/isauthenticated');
      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioError catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message.toString(),
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> isAuthenticatedCTO() async {
    try {
      final response = await _dio.get('/api/auth/CTO/isauthenticated');
      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioError catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message.toString(),
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>>
  isAuthenticatedStaff() async {
    try {
      final response = await _dio.get('/api/auth/staff/isauthenticated');
      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioError catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message.toString(),
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>>
  isAuthenticatedWorker() async {
    try {
      final response = await _dio.get('/api/auth/worker/isauthenticated');
      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioError catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message.toString(),
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>>
  isAuthenticatedClient() async {
    try {
      final response = await _dio.get('/api/auth/client/isauthenticated');
      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioError catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message.toString(),
      );
    }
  }

  Future<ApiResponse<List<dynamic>>> getOrganizations() async {
    const url = '/api/orgs/getorganizations';

    try {
      final response = await _dio.get(url);
      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data['data'];
        if (data is List) {
          return ApiResponse(
            success: true,
            statusCode: 200,
            message: 'Success',
            data: data,
          );
        } else if (data is Map) {
          return ApiResponse(
            success: true,
            statusCode: 200,
            message: 'Success',
            data: [data],
          );
        } else {
          return ApiResponse(
            success: false,
            statusCode: 200,
            message: 'Unexpected data format',
            data: [],
          );
        }
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to get organizations',
        data: [],
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: e.toString(),
        data: [],
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getSingleOrganization({
    required String orgId,
  }) async {
    final endpoint = '/api/orgs/getsingleorganization/$orgId';
    try {
      final res = await _dio.get(endpoint);

      // ── TEMP DEBUG ──────────────────────────────
      print('=== getSingleOrganization raw response ===');
      print(res.data);
      // ─────────────────────────────────────────────

      return ApiResponse<Map<String, dynamic>>.fromJson(
        res.data as Map<String, dynamic>,
        res.statusCode ?? 200,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to fetch organization',
      );
    }
  }

  // static Future<ApiResponse<Map<String, dynamic>>> getSingleOrganization({
  //   required String orgId,
  // }) async {
  //   final endpoint = '/api/orgs/getsingleorganization/$orgId';
  //   try {
  //     final res = await _dio.get(endpoint);

  //     // Expected response:
  //     // {
  //     //   "message": "fetched successfully",
  //     //   "ok": true,
  //     //   "data": {
  //     //      "type": "startup",
  //     //      "organizationName": "dummy org",
  //     //      "_id": "jldsfl;sjlk;",
  //     //      "address": "5th stre...",
  //     //      "logoUrl": "https://example.com",
  //     //      "userId": "363292738",
  //     //      "organizationPhoneNo": 708709709,
  //     //      "planType": null,
  //     //      "planStatus": "inactive",
  //     //      "planValidTill": null
  //     //   }
  //     // }

  //     return ApiResponse<Map<String, dynamic>>.fromJson(
  //       res.data as Map<String, dynamic>,
  //       res.statusCode ?? 200,
  //     );
  //   } on DioException catch (e) {
  //     return ApiResponse(
  //       success: false,
  //       statusCode: e.response?.statusCode ?? 0,
  //       message: e.message ?? 'Failed to fetch organization',
  //     );
  //   }
  // }

  /// Public method to extract user-friendly error messages from API errors
  /// This should be used by all services to ensure consistent error message handling
  static String getDetailedErrorMessage(dynamic error) {
    // Handle DioException with response data
    if (error is DioException) {
      // First, try to extract message from API response
      if (error.response != null) {
        final statusCode = error.response!.statusCode;
        
        // Only parse server message if it's a 4xx error. For 5xx, use generic error.
        if (statusCode != null && statusCode >= 400 && statusCode < 500 && error.response!.data != null) {
          final responseData = error.response!.data;

        // Handle Map response (most common format)
        if (responseData is Map<String, dynamic>) {
          // Razorpay specific error shape
          if (responseData['error'] is Map<String, dynamic>) {
            final nestedError = responseData['error'] as Map<String, dynamic>;
            if (nestedError['description'] is String && nestedError['description'].toString().isNotEmpty) {
              return nestedError['description'] as String;
            }
          }

          // Try different possible message fields
          String? message = responseData['message'] as String?;
          if (message != null && message.isNotEmpty) {
            return message;
          }

          // Try 'error' field
          message = responseData['error'] as String?;
          if (message != null && message.isNotEmpty) {
            return message;
          }

          // Try 'msg' field
          message = responseData['msg'] as String?;
          if (message != null && message.isNotEmpty) {
            return message;
          }

          // Try 'errorMessage' field
          message = responseData['errorMessage'] as String?;
          if (message != null && message.isNotEmpty) {
            return message;
          }
        }

        // Handle String response
        if (responseData is String) {
          // Try to parse as JSON if it looks like JSON
          try {
            final parsed = jsonDecode(responseData);
            if (parsed is Map<String, dynamic>) {
              String? message = parsed['message'] as String?;
              if (message != null && message.isNotEmpty) {
                return message;
              }
            }
          } catch (_) {
            // If not JSON, return the string itself if it's meaningful and not HTML/XML
            final str = responseData.trim();
            if (str.isNotEmpty &&
                !str.startsWith('<') &&
                !str.contains('DioException') &&
                !str.contains('bad response')) {
              return str;
            }
          }
        }
        }
      }

      // Handle specific DioException types
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return 'Request timeout. Please check your internet connection and try again.';
      }

      if (error.type == DioExceptionType.connectionError) {
        return 'Unable to connect to server. Please check your internet connection.';
      }

      // For status code errors, provide generic message if no specific message found
      if (error.response != null) {
        final statusCode = error.response!.statusCode;
        if (statusCode == 400) {
          return 'Invalid request. Please check your input and try again.';
        } else if (statusCode == 401) {
          return 'Authentication failed. Please login again.';
        } else if (statusCode == 403) {
          return 'You do not have permission to perform this action.';
        } else if (statusCode == 404) {
          return 'The requested resource was not found.';
        } else if (statusCode == 500) {
          return 'Server error occurred. Please try again later.';
        }
      }
    }

    // Handle other error types
    final errorString = error.toString();
    if (errorString.contains('Failed host lookup')) {
      return 'Server unreachable. Please check if the server is online.';
    } else if (errorString.contains('connection timeout') ||
        errorString.contains('TimeoutException')) {
      return 'Request timeout. Server took too long to respond.';
    } else if (errorString.contains('SocketException')) {
      return 'Network error. Please check your internet connection.';
    }

    // Last resort: return a generic friendly message
    return 'An unexpected error occurred. Please try again.';
  }

  // ============================================
  // ORGANIZATION APIs
  // ============================================
  Future<ApiResponse<Map<String, dynamic>>> createOrganization({
    required String organizationName,
    required String type,
    required String address,
    required String logoUrl,
    required String organizationPhoneNo,
  }) async {
    const endpoint = 'createOrganization';
    const url = '/api/orgs/createorganziation';
    final body = {
      'organizationName': organizationName,
      'type': type,
      'address': address,
      'logoUrl': logoUrl,
      'organizationPhoneNo': organizationPhoneNo,
    };

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) {
            // Accept any status code to handle manually
            return status != null && status < 500;
          },
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      // Handle specific status codes
      if (response.statusCode == 401) {
        return ApiResponse(
          success: false,
          statusCode: 401,
          message: 'Unauthorized. Please login again.',
          errorCode: 'UNAUTHORIZED',
        );
      }

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'API endpoint not found',
          errorCode: 'NOT_FOUND',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return ApiResponse(
          success: false,
          statusCode: 0,
          message: 'Request timeout. Server is not responding.',
          errorCode: 'TIMEOUT',
        );
      }

      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), StackTrace.current);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'UNKNOWN_ERROR',
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> deleteOrganization(
    String orgId,
  ) async {
    const endpoint = 'deleteOrganization';
    final url = '/api/orgs/deleteorganization/$orgId';

    try {
      ApiLogger.logRequest('DELETE', 'https://houseofram.in$url', null);

      final response = await _dio.delete(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Delete organization endpoint not found',
          errorCode: 'ENDPOINT_NOT_FOUND',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ============================================
  // AUTHENTICATION APIs
  // ============================================
  // ─── LOGIN (Unified) ───────────────────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> login({
    required String email,
    required String password,
  }) async {
    const endpoint = 'login';
    const url = '/api/auth/v1/login';
    final body = {'email': email, 'password': password};

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Login endpoint not found',
          errorCode: 'ENDPOINT_NOT_FOUND',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ─── REGISTER (Unified — all roles except owner) ──────────────────────────
  // For owner registration, pass invite token from the owner invite link.
  // invite is always sent in the request body (never as query param).

  Future<ApiResponse<Map<String, dynamic>>> registerUser({
    required String email,
    required String password,
    required String
    name, // maps to username / staffName / workerName etc. on backend
    required String phoneNo,
    String? invite, // required for all roles; owner invite also goes here
  }) async {
    const endpoint = 'registerUser';
    const url = '/api/auth/v1/registeruser';
    final body = <String, dynamic>{
      'email': email,
      'password': password,
      'name': name,
      'phoneNo': phoneNo,
      if (invite != null) 'invite': invite,
    };

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Registration endpoint not found',
          errorCode: 'ENDPOINT_NOT_FOUND',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ─── REGISTER ORG + OWNER (110A) ──────────────────────────────────────────

  Future<ApiResponse<Map<String, dynamic>>> registerOrgAndOwner({
    required String email,
    required String password,
    required String username,
    required String phoneNo,
    required String organizationName,
    required String type,
    required String address,
    required String registeredEntity,
    String? logoUrl,
    String? organizationPhoneNo,
    String? secondaryPhoneNo,
    String? website,
    String? gstin,
  }) async {
    const endpoint = 'registerOrgAndOwner';
    const url = '/api/auth/v1/register/org-and-owner';
    final body = <String, dynamic>{
      'email': email,
      'password': password,
      'username': username,
      'phoneNo': phoneNo,
      'organizationName': organizationName,
      'type': type,
      'address': address,
      'registeredEntity': registeredEntity,
      if (logoUrl != null) 'logoUrl': logoUrl,
      if (organizationPhoneNo != null)
        'organizationPhoneNo': organizationPhoneNo,
      if (secondaryPhoneNo != null) 'secondaryPhoneNo': secondaryPhoneNo,
      if (website != null) 'website': website,
      if (gstin != null) 'gstin': gstin,
    };

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Org+Owner registration endpoint not found',
          errorCode: 'ENDPOINT_NOT_FOUND',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ─── FORGOT PASSWORD (Unified) ────────────────────────────────────────────

  static Future<ApiResponse<Map<String, dynamic>>> forgotPassword({
    required String email,
  }) async {
    const endpoint = '/api/auth/v1/forgotpassword';
    try {
      final res = await _dio.post(
        endpoint,
        data: {'email': email},
        options: Options(contentType: Headers.jsonContentType),
      );
      return ApiResponse<Map<String, dynamic>>.fromJson(
        res.data as Map<String, dynamic>,
        res.statusCode ?? 200,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to send reset email',
      );
    }
  }

  // ─── RESET PASSWORD (Unified) ─────────────────────────────────────────────

  static Future<ApiResponse<Map<String, dynamic>>> resetPassword({
    required String token,
    required String password,
  }) async {
    const endpoint = '/api/auth/v1/resetpassword';
    try {
      final res = await _dio.post(
        endpoint,
        data: {'token': token, 'password': password},
        options: Options(contentType: Headers.jsonContentType),
      );
      return ApiResponse<Map<String, dynamic>>.fromJson(
        res.data as Map<String, dynamic>,
        res.statusCode ?? 200,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Password reset failed',
      );
    }
  }

  // ─── LOGOUT (Unified) ─────────────────────────────────────────────────────
  // Backend knows which role to log out from the JWT cookie it reads.

  Future<ApiResponse<Map<String, dynamic>>> logout() async {
    const endpoint = 'logout';
    const url = '/api/auth/v1/logout'; // single unified logout

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', null);

      final response = await _dio.post(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      _cookieJar.deleteAll();

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);
      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // UPDATE ORGANIZATION
  // ✅ UPDATE SINGLE ORGANIZATION FIELD
  Future<ApiResponse<Map<String, dynamic>>> updateOrganizationField({
    required String orgId,
    required String fieldName,
    required String fieldValue,
  }) async {
    const endpoint = 'updateOrganizationField';
    final url = '/api/orgs/updateorganization/$orgId';

    // Build body with only one field
    final body = {fieldName: fieldValue};

    try {
      ApiLogger.logRequest('PUT', 'https://houseofram.in$url', body);

      final response = await _dio.put(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 400) {
        return ApiResponse(
          success: false,
          statusCode: 400,
          message: response.data['message'] ?? 'Invalid update request',
          errorCode: 'BAD_REQUEST',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> updateOrganization({
    required String orgId,
    required String organizationName,
    required String address,
    required String organizationPhoneNo,
  }) async {
    const endpoint = 'updateOrganization';
    final url = '/api/orgs/updateorganization/$orgId';
    final body = {
      'organizationName': organizationName,
      'address': address,
      'organizationPhoneNo': organizationPhoneNo,
    };

    try {
      ApiLogger.logRequest('PUT', 'https://houseofram.in$url', body);

      final response = await _dio.put(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Organization not found or endpoint missing',
          errorCode: 'NOT_FOUND',
        );
      }

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ===================== STAFF APIS =====================

  /// GET: Fetch all staffs of organization
  /// GET: Fetch all staffs of organization
  Future<ApiResponse<List<Map<String, dynamic>>>> getStaffsOfOrganization({
    required String orgId,
  }) async {
    const endpoint = 'getStaffsOfOrganization';
    final url = '/api/orgs/getstaffsoforganization/$orgId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // ✅ Handle both list and single object responses
        List<Map<String, dynamic>> staffList = [];

        if (data['data'] is List) {
          staffList = List<Map<String, dynamic>>.from(data['data'] ?? []);
        } else if (data['data'] is Map) {
          staffList = [Map<String, dynamic>.from(data['data'] as Map)];
        }

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Staffs fetched successfully',
          data: staffList,
        );
      }

      if (response.statusCode == 404) {
        // No staffs found - return empty list
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: 'No staffs found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch staffs',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// POST: Invite staff to organization
  Future<ApiResponse<Map<String, dynamic>>> inviteStaffToOrganization({
    required String organizationId,
    required String specificRole,
  }) async {
    const endpoint = 'inviteStaffToOrganization';
    final url = '/api/orgs/invitestafftoorganization';
    final body = {
      'organizationId': organizationId,
      'specificRole': specificRole,
    };

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;

        // ✅ FIXED: Handle when 'data' is a String (the invite link)
        String inviteLink = '';

        if (data['data'] is String) {
          // API returns: data: "https://..."
          inviteLink = data['data'] as String;
        } else if (data['data'] is Map) {
          // If it was a map: data: {inviteLink: "..."}
          final dataMap = data['data'] as Map<String, dynamic>;
          inviteLink = dataMap['inviteLink'] as String? ?? '';
        }

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: response.statusCode ?? 200,
          message: data['message'] ?? 'Invitation link generated successfully',
          data: {'inviteLink': inviteLink},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message:
            response.data['message'] ?? 'Failed to generate invitation link',
        errorCode: 'INVITE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// PATCH: Remove staff from organization
  Future<ApiResponse<Map<String, dynamic>>> removeStaffFromOrganization({
    required String staffId,
    required String orgId,
  }) async {
    const endpoint = 'removeStaffFromOrganization';
    final url =
        '/api/orgs/removestafffromorganziation?staffId=$staffId&orgId=$orgId';

    try {
      ApiLogger.logRequest('PATCH', 'https://houseofram.in$url', null);

      final response = await _dio.patch(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Remove staff endpoint not found',
          errorCode: 'ENDPOINT_NOT_FOUND',
        );
      }

      if (response.statusCode == 200) {
        // Handle both Map and String responses
        dynamic responseData = response.data;

        if (responseData is String) {
          return ApiResponse<Map<String, dynamic>>(
            success: true,
            statusCode: 200,
            message: 'Removed staff from organization',
            data: {},
          );
        }

        final data = responseData as Map<String, dynamic>;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Removed staff from organization',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: 'Failed to remove staff',
        errorCode: 'DELETE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ===================== CTO APIS =====================

  /// GET: Fetch all CTOs of organization
  /// GET: Fetch all CTOs of organization
  Future<ApiResponse<List<Map<String, dynamic>>>> getCTOsOfOrganization({
    required String orgId,
  }) async {
    const endpoint = 'getCTOsOfOrganization';
    final url = '/api/orgs/getctooforganization/$orgId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        // ✅ Handle both list and single object responses
        List<Map<String, dynamic>> ctoList = [];

        if (data['data'] is List) {
          ctoList = List<Map<String, dynamic>>.from(data['data'] ?? []);
        } else if (data['data'] is Map) {
          ctoList = [Map<String, dynamic>.from(data['data'] as Map)];
        }

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'CTOs fetched successfully',
          data: ctoList,
        );
      }

      if (response.statusCode == 404) {
        // No CTOs found - return empty list
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: 'No CTOs found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch CTOs',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// POST: Invite CTO to organization
  Future<ApiResponse<Map<String, dynamic>>> inviteCTOToOrganization({
    required String organizationId,
  }) async {
    const endpoint = 'inviteCTOToOrganization';
    final url = '/api/orgs/invitectotoorganization';
    final body = {'organizationId': organizationId};

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        String inviteLink = '';
        if (data['data'] is String) {
          // API returns: data: "https://..."
          inviteLink = data['data'] as String;
        } else if (data['data'] is Map) {
          // If it was a map: data: {inviteLink: "..."}
          final dataMap = data['data'] as Map<String, dynamic>;
          inviteLink = dataMap['inviteLink'] as String? ?? '';
        }

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: response.statusCode ?? 200,
          message: data['message'] ?? 'Invitation link generated successfully',
          data: {'inviteLink': inviteLink},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message:
            response.data['message'] ?? 'Failed to generate invitation link',
        errorCode: 'INVITE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// PATCH: Remove CTO from organization
  Future<ApiResponse<Map<String, dynamic>>> removeCTOFromOrganization({
    required String ctoId,
    required String orgId,
  }) async {
    const endpoint = 'removeCTOFromOrganization';
    final url = '/api/orgs/removectofromorganziation?CTOId=$ctoId&orgId=$orgId';

    try {
      ApiLogger.logRequest('PATCH', 'https://houseofram.in$url', null);

      final response = await _dio.patch(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Removed CTO from organization',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to remove CTO',
        errorCode: 'DELETE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }
  // ===================== PROJECT APIS =====================

  /// GET: Fetch all projects
  Future<ApiResponse<List<Map<String, dynamic>>>> getAllProjects({
    required String orgId,
  }) async {
    const endpoint = 'getAllProjects';
    final url = '/api/project/getprojects/$orgId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final projects = List<Map<String, dynamic>>.from(data['data'] ?? []);

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Projects fetched successfully',
          data: projects,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch projects',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// POST: Create new project
  // Future<ApiResponse<Map<String, dynamic>>> createProject({
  //   required String organizationId,
  //   required String name,
  //   required int durationDays,
  //   required DateTime startDate,
  //   DateTime? endDate,
  //   DateTime? dueDate,
  //   String? description,
  //   String priority = 'medium',
  //   String status = 'Active',
  // }) async {
  //   const endpoint = 'createProject';
  //   final url = '/api/projects/createproject';
  //   final body = {
  //     'organizationId': organizationId,
  //     'name': name,
  //     'durationDays': durationDays,
  //     'startDate': startDate.toIso8601String(),
  //     if (endDate != null) 'endDate': endDate.toIso8601String(),
  //     if (dueDate != null) 'dueDate': dueDate.toIso8601String(),
  //     if (description != null) 'description': description,
  //     'priority': priority,
  //     'status': status,
  //   };
  //
  //   try {
  //     ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);
  //
  //     final response = await _dio.post(
  //       url,
  //       data: body,
  //       options: Options(
  //         validateStatus: (status) => status != null && status < 500,
  //       ),
  //     );
  //
  //
  //
  //
  //     if (response.statusCode == 404) {
  //       return ApiResponse(
  //         success: false,
  //         statusCode: 404,
  //         message: 'Create project endpoint not found',
  //         errorCode: 'ENDPOINT_NOT_FOUND',
  //       );
  //     }
  //
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       // Handle both Map and String responses
  //       dynamic responseData = response.data;
  //
  //       if (responseData is String) {
  //         return ApiResponse<Map<String, dynamic>>(
  //           success: true,
  //           statusCode: response.statusCode ?? 200,
  //           message: 'Project created successfully',
  //           data: {},
  //         );
  //       }
  //
  //       final data = responseData as Map<String, dynamic>;
  //       return ApiResponse<Map<String, dynamic>>(
  //         success: true,
  //         statusCode: response.statusCode ?? 200,
  //         message: data['message'] ?? 'Project created successfully',
  //         data: data['data'] ?? {},
  //       );
  //     }

  //     return ApiResponse(
  //       success: false,
  //       statusCode: response.statusCode ?? 0,
  //       message: 'Failed to create project',
  //       errorCode: 'CREATE_ERROR',
  //     );
  //   } catch (e, stackTrace) {
  //     final errorMessage = getDetailedErrorMessage(e);
  //
  //     ApiLogger.logError(endpoint, e.toString(), stackTrace);
  //     return ApiResponse(
  //       success: false,
  //       statusCode: 0,
  //       message: errorMessage,
  //       errorCode: 'NETWORK_ERROR',
  //     );
  //   }
  // }

  /// GET: Get workers by project - Updated to match API spec
  Future<ApiResponse<List<Map<String, dynamic>>>> getWorkersByProject({
    required String projectId,
  }) async {
    const endpoint = 'getWorkersByProject';
    final url = '/api/orgs/getworker/$projectId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        List<Map<String, dynamic>> workers = [];

        if (data['data'] is List) {
          workers = List<Map<String, dynamic>>.from(data['data'] ?? []);
        } else if (data['data'] is Map) {
          workers = [Map<String, dynamic>.from(data['data'] as Map)];
        }

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Workers fetched successfully',
          data: workers,
        );
      }

      if (response.statusCode == 404 || response.statusCode == 500) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: 'No workers found for this project',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch workers',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// POST: Invite worker to project - Updated to match API spec
  Future<ApiResponse<Map<String, dynamic>>> inviteWorkerToProject({
    required String organizationId,
    required String projectId,
  }) async {
    const endpoint = 'inviteWorkerToProject';
    final url = '/api/orgs/inviteworker/';
    final body = {'organizationId': organizationId, 'projectId': projectId};

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;

        String inviteLink = '';
        if (data['data'] is String) {
          inviteLink = data['data'] as String;
        } else if (data['data'] is Map) {
          final dataMap = data['data'] as Map<String, dynamic>;
          inviteLink = dataMap['inviteLink'] as String? ?? '';
        }

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: response.statusCode ?? 200,
          message: data['message'] ?? 'Invitation link generated successfully',
          data: {'inviteLink': inviteLink},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message:
            response.data['message'] ?? 'Failed to generate invitation link',
        errorCode: 'INVITE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// PUT: Remove worker from project - Updated to match API spec
  Future<ApiResponse<Map<String, dynamic>>> removeWorkerFromProject({
    required String orgId,
    required String workerId,
    required String projectId,
  }) async {
    const endpoint = 'removeWorkerFromProject';
    final url = '/api/orgs/removeworker/$orgId/$workerId/$projectId';

    try {
      ApiLogger.logRequest('PUT', 'https://houseofram.in$url', null);

      final response = await _dio.put(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              data['message'] ?? 'Worker removed from project successfully',
          data: data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to remove worker',
        errorCode: 'DELETE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// GET: Get clients by project - Updated to match API spec
  Future<ApiResponse<List<Map<String, dynamic>>>> getClientsByProject({
    required String orgId,
    required String projectId,
  }) async {
    const endpoint = 'getClientsByProject';
    final url = '/api/orgs/getclientsofproject/$orgId/$projectId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        List<Map<String, dynamic>> clients = [];

        if (data['data'] is List) {
          clients = List<Map<String, dynamic>>.from(data['data'] ?? []);
        } else if (data['data'] is Map) {
          clients = [Map<String, dynamic>.from(data['data'] as Map)];
        }

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'client fetched successfully',
          data: clients,
        );
      }

      if (response.statusCode == 404 || response.statusCode == 500) {
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: 'No clients found for this project',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch clients',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// POST: Invite client to project - Updated to match API spec
  Future<ApiResponse<Map<String, dynamic>>> inviteClientToProject({
    required String projectId,
    required String organizationId,
  }) async {
    const endpoint = 'inviteClientToProject';
    final url = '/api/orgs/inviteclienttoproject';
    final body = {'projectId': projectId, 'organizationId': organizationId};

    try {
      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;

        String inviteLink = '';
        if (data['data'] is String) {
          inviteLink = data['data'] as String;
        } else if (data['data'] is Map) {
          final dataMap = data['data'] as Map<String, dynamic>;
          inviteLink = dataMap['inviteLink'] as String? ?? '';
        }

        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: response.statusCode ?? 200,
          message:
              data['message'] ?? 'Client invite link generated successfully',
          data: {'inviteLink': inviteLink},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message:
            response.data['message'] ?? 'Failed to generate invitation link',
        errorCode: 'INVITE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }
  //---profile apis---

  static Future<ApiResponse<List<dynamic>>> getUsersByRole({
    required String organizationId,
    required String role, // owner | CTO | staff | worker | client
  }) async {
    final endpoint = '/api/getusers/$organizationId/$role';
    try {
      final res = await _dio.get(endpoint);

      // Expected response:
      // { data: membedata, ok: true }
      // membedata can be a List of user objects (with _id, email, name)
      final data = (res.data as Map<String, dynamic>)['data'];

      if (data is List) {
        return ApiResponse<List<dynamic>>(
          success: true,
          statusCode: res.statusCode ?? 200,
          message: (res.data['message'] ?? res.data['Message'] ?? 'Success')
              .toString(),
          data: data,
        );
      } else {
        // Normalize to list even if backend returns single object
        return ApiResponse<List<dynamic>>(
          success: true,
          statusCode: res.statusCode ?? 200,
          message: (res.data['message'] ?? res.data['Message'] ?? 'Success')
              .toString(),
          data: data == null ? <dynamic>[] : <dynamic>[data],
        );
      }
    } on DioException catch (e) {
      return ApiResponse<List<dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to fetch users',
        data: const [],
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> updateProfile({
    required String name,
    required String email,
    required String phoneNo,
  }) async {
    const endpoint = '/api/profile/update-profile';
    try {
      final res = await _dio.put(
        endpoint,
        data: {
          'name': name,
          'email': email,
          'phonNo': phoneNo, // key as per your spec
        },
        options: Options(contentType: Headers.jsonContentType),
      );

      // Expected response:
      // { data: userdata, ok: true, Message: "profile updated successfully" }
      return ApiResponse<Map<String, dynamic>>(
        success:
            (res.data['ok'] == true) ||
            (res.statusCode == 200 || res.statusCode == 201),
        statusCode: res.statusCode ?? 200,
        message: (res.data['Message'] ?? res.data['message'] ?? 'Success')
            .toString(),
        data: (res.data['data'] as Map<String, dynamic>?),
      );
    } on DioException catch (e) {
      return ApiResponse<Map<String, dynamic>>(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Failed to update profile',
        data: null,
      );
    }
  }

  /// PATCH: Complete requirement form with formId
  // static Future<ApiResponse<Map<String, dynamic>>> markRequirementFormComplete({
  //   required String projectId,
  //   required String formId,
  // }) async {
  //   try {
  //
  //     final response = await _dio.patch(
  //       '/api/requirementform/formcompleted/$projectId/$formId',
  //       options: Options(validateStatus: (status) => status != null && status < 500),
  //     );
  //
  //     return ApiResponse.fromJson(response.data, response.statusCode!);
  //   } on DioException catch (e) {
  //
  //
  //
  //     return ApiResponse(success: false, statusCode: e.response?.statusCode ?? 0, message: e.response?.data?['message'] ?? e.message ?? 'Failed to complete requirement form');
  //   }
  // }

  static Future<ApiResponse<String>> generateClientRequirementFormLink({
    required String projectId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/requirementform/formsharelink/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final formLink = response.data['data'] as String;
        return ApiResponse<String>(
          success: true,
          statusCode: 200,
          message: 'Form link generated successfully',
          data: formLink,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to generate form link',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.message ?? 'Error generating form link',
      );
    }
  }

  // ===================== PROJECT APIs =====================

  /// POST: Create project - Updated to match API spec exactly
  Future<ApiResponse<Map<String, dynamic>>> createProject({
    required String organizationId,
    required String projectName,
    required String description,
    required List<String> tags,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime dueDate,
    required int durationInDays,
    required String priority, // "low" | "none" | "medium" | "high"
    required String
    status, // "Active" | "Delayed" | "In Progress" | "In Testing" | "On Track" | "On Hold" | "Approved" | "Cancelled" | "Planning" | "Invoice"
  }) async {
    const endpoint = 'createProject';
    final url = '/api/project/createproject/$organizationId';

    try {
      final body = {
        'projectName': projectName,
        'description': description,
        'tags': tags,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'durationInDays': durationInDays,
        'priority': priority,
        'status': status,
      };

      ApiLogger.logRequest('POST', 'https://houseofram.in$url', body);

      final response = await _dio.post(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Project created successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create project',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(success: false, statusCode: 0, message: errorMessage);
    }
  }

  /// GET: Get projects - Updated to match API spec exactly
  Future<ApiResponse<List<dynamic>>> getProjects(String organizationId) async {
    const endpoint = 'getProjects';
    final url = '/api/project/getprojects/$organizationId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        if (data['data'] != null) {
          final projectsData = data['data'];
          final projects = projectsData is List ? projectsData : [projectsData];
          return ApiResponse<List<dynamic>>(
            success: true,
            statusCode: 200,
            message: data['message'] ?? 'projects retrieved successfully',
            data: projects,
          );
        } else {
          // API returned success but no data - empty projects
          return ApiResponse<List<dynamic>>(
            success: true,
            statusCode: 200,
            message: 'No projects found',
            data: [],
          );
        }
      }

      if (response.statusCode == 404) {
        return ApiResponse<List<dynamic>>(
          success: true,
          statusCode: 200,
          message: 'No projects found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to get projects',
        data: [],
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        data: [],
      );
    }
  }

  /// PUT: Update project - Updated to match API spec exactly
  Future<ApiResponse<Map<String, dynamic>>> updateProject({
    required String projectId,
    required String projectName,
    required String description,
    required List<String> tags,
    required DateTime startDate,
    required DateTime endDate,
    required DateTime dueDate,
    required int durationInDays,
    required String priority,
    required String status,
  }) async {
    const endpoint = 'updateProject';
    final url = '/api/project/updateproject/$projectId';

    try {
      final body = {
        'projectName': projectName,
        'description': description,
        'tags': tags,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'durationInDays': durationInDays,
        'priority': priority,
        'status': status,
      };

      ApiLogger.logRequest('PUT', 'https://houseofram.in$url', body);

      final response = await _dio.put(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'projects information updated',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update project',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(success: false, statusCode: 0, message: errorMessage);
    }
  }

  /// DELETE: Delete project - Updated to match API spec exactly
  Future<ApiResponse<dynamic>> deleteProject(String projectId) async {
    const endpoint = 'deleteProject';
    final url = '/api/project/deleteproject/$projectId';

    try {
      ApiLogger.logRequest('DELETE', 'https://houseofram.in$url', null);

      final response = await _dio.delete(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'projects deleted successfully',
          data: response.data['data'],
        );
      }
      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete project',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(success: false, statusCode: 0, message: errorMessage);
    }
  }

  // ===================== PREREQUISITES APIs =====================

  /// GET: Get all prerequisites details

  static Future<ApiResponse<Map<String, dynamic>>> getPrerequisites({
    required String projectId,
  }) async {
    const endpoint = 'getPrerequisitesDetails';
    final url = '/api/prerequireties/getalldetails/$projectId';

    try {
      ApiLogger.logRequest('GET', 'https://houseofram.in$url', null);

      final response = await _dio.get(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Prerequisites fetched successfully',
          data: data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      if (response.statusCode == 404) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: 'No prerequisites found',
          data: {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to fetch prerequisites',
        errorCode: 'FETCH_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// PATCH: Update prerequisites notes
  static Future<ApiResponse<Map<String, dynamic>>> updatePrerequisitesNotes({
    required String id,
    required String section,
    required String notes,
  }) async {
    const endpoint = 'updatePrerequisitesNotes';
    final url = '/api/prerequireties/update/$id/notes/$section';
    final body = {'notes': notes};

    try {
      ApiLogger.logRequest('PATCH', 'https://houseofram.in$url', body);

      final response = await _dio.patch(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Notes updated successfully',
          data: data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to update notes',
        errorCode: 'UPDATE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  /// PATCH: Update prerequisites boolean
  static Future<ApiResponse<Map<String, dynamic>>> updatePrerequisitesBoolean({
    required String id,
    required String section,
    required bool isRequired,
  }) async {
    const endpoint = 'updatePrerequisitesBoolean';
    final url = '/api/prerequireties/update/$id/boolean/$section';
    final body = {'isRequired': isRequired};

    try {
      ApiLogger.logRequest('PATCH', 'https://houseofram.in$url', body);

      final response = await _dio.patch(
        url,
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data as Map<String, dynamic>;
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: data['message'] ?? 'Boolean updated successfully',
          data: data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 0,
        message: response.data['message'] ?? 'Failed to update boolean',
        errorCode: 'UPDATE_ERROR',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        errorCode: 'NETWORK_ERROR',
      );
    }
  }

  // ===================== ORDERING MATERIAL APIs =====================

  static Future<ApiResponse<Map<String, dynamic>>> getOrderingMaterialDetails({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/orderingmaterial/getalldetails/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        if (response.data['ok'] == true) {
          return ApiResponse<Map<String, dynamic>>(
            success: true,
            statusCode: 200,
            message: response.data['message'] ?? 'Data fetched successfully',
            data: response.data['data'] as Map<String, dynamic>? ?? {},
          );
        } else {
          // API returned ok: false with a message
          return ApiResponse<Map<String, dynamic>>(
            success: false,
            statusCode: 200,
            message: response.data['message'] ?? 'Data not found',
            data: {},
          );
        }
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ??
            'Failed to fetch ordering material details',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch ordering material details',
      );
    }
  }

  // ===================== MATERIAL ARRIVAL APIs =====================

  static Future<ApiResponse<Map<String, dynamic>>> getMaterialArrivalDetails({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/materialarrivalcheck/getalldetails/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        if (response.data['ok'] == true) {
          return ApiResponse<Map<String, dynamic>>(
            success: true,
            statusCode: 200,
            message: response.data['message'] ?? 'Data fetched successfully',
            data: response.data['data'] as Map<String, dynamic>? ?? {},
          );
        } else {
          return ApiResponse<Map<String, dynamic>>(
            success: false,
            statusCode: 200,
            message: response.data['message'] ?? 'Internal server error',
            data: {},
          );
        }
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ??
            'Failed to fetch material arrival details',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch material arrival details',
      );
    }
  }

  // ===================== INSTALLATION APIs =====================

  static Future<ApiResponse<Map<String, dynamic>>> getInstallationDetails({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/installation/$projectId/getalldetail',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        if (response.data['ok'] == true) {
          return ApiResponse<Map<String, dynamic>>(
            success: true,
            statusCode: 200,
            message: response.data['message'] ?? 'Data fetched successfully',
            data: response.data['data'] as Map<String, dynamic>? ?? {},
          );
        } else {
          return ApiResponse<Map<String, dynamic>>(
            success: false,
            statusCode: 200,
            message:
                response.data['message'] ?? 'Installation record not found.',
            data: {},
          );
        }
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to fetch installation details',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch installation details',
      );
    }
  }

  // ===================== QUALITY CHECK APIs =====================

  static Future<ApiResponse<Map<String, dynamic>>> getQualityCheckDetails({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/qualitycheck/getalldetails/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        if (response.data['ok'] == true) {
          return ApiResponse<Map<String, dynamic>>(
            success: true,
            statusCode: 200,
            message: response.data['message'] ?? 'Data fetched successfully',
            data: response.data['data'] as Map<String, dynamic>? ?? {},
          );
        } else {
          return ApiResponse<Map<String, dynamic>>(
            success: false,
            statusCode: 200,
            message: response.data['message'] ?? 'Quality check data not found',
            data: {},
          );
        }
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to fetch quality check details',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch quality check details',
      );
    }
  }

  // ===================== SITE MEASUREMENT APIs =====================

  static Future<ApiResponse<Map<String, dynamic>>> createSiteMeasurement({
    required String projectId,
    required Map<String, dynamic> siteDetails,
  }) async {
    try {
      // Ensure all values are properly typed
      final cleanSiteDetails = <String, dynamic>{};
      siteDetails.forEach((key, value) {
        if (value != null) {
          cleanSiteDetails[key] = value;
        }
      });

      final response = await _dio.post(
        '/api/sitemeasurement/createmeasurement/$projectId',
        data: {'siteDetails': cleanSiteDetails},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 404) {
        return ApiResponse(
          success: false,
          statusCode: 404,
          message: 'Site measurement endpoint not found',
        );
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      String errorMessage = 'Failed to save site measurement';
      if (e.response?.statusCode == 504) {
        errorMessage = 'Server timeout. Please try again.';
      } else if (e.response?.data is Map) {
        errorMessage = e.response?.data?['message'] ?? errorMessage;
      }

      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    } catch (e, stackTrace) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to save site measurement: ${e.toString()}',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> getSiteMeasurement({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/sitemeasurement/getmeasurement/$projectId',
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: 'Failed to load site measurement: ${e.toString()}',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> completeSiteMeasurement({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/sitemeasurement/completionstatus/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ??
              'Site measurement marked as completed',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to complete site measurement',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to complete site measurement',
      );
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> resetSiteMeasurement({
    required String projectId,
  }) async {
    const endpoint = 'resetSiteMeasurement';
    final url = '/api/sitemeasurement/deletesitemeasurement/$projectId';

    try {
      ApiLogger.logRequest('PUT', 'https://houseofram.in$url', null);

      final response = await _dio.put(
        url,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ??
              'Site details resetted and timer restarted successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to reset site measurement',
      );
    } catch (e, stackTrace) {
      final errorMessage = getDetailedErrorMessage(e);

      ApiLogger.logError(endpoint, e.toString(), stackTrace);
      return ApiResponse(success: false, statusCode: 0, message: errorMessage);
    }
  }

  static Future<ApiResponse<Map<String, dynamic>>> deleteSiteMeasurementFile({
    required String projectId,
    required String uploadId,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/sitemeasurement/$projectId/deleteuploadedfile/$uploadId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {
      final errorMessage = getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  // ===================== REQUIREMENT FORM APIs =====================

  // ===================== SAMPLE DESIGN APIs =====================

  static Future<ApiResponse<Map<String, dynamic>>> completeSampleDesign({
    required String projectId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/sampledesign/completionstatus/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ?? 'Sample design marked as completed',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to complete sample design',
      );
    } on DioException catch (e) {
      final errorMessage = getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: errorMessage,
      );
    }
  }

  // ===================== TIMER APIs =====================

  /// POST: Start timer for a project stage
  /// Endpoint: /api/starttimer/start/:stageName/:projectId
  /// Valid stage names: requirementform, sitemeasurement, sampledesign, technicalconsultation,
  /// paymentconfirmation, orderingmaterial, materialarrivalcheck, worktasks, installation,
  /// qualitycheck, cleaning, projectdelivery
  static Future<ApiResponse<Map<String, dynamic>>> startTimer({
    required String stageName,
    required String projectId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/starttimer/start/$stageName/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Timer started successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to start timer',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to start timer',
      );
    }
  }

  /// GET: Get project timers for all stages
  static Future<ApiResponse<Map<String, dynamic>>> getProjectTimers({
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/starttimer/get/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Timers fetched successfully',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch timers',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to fetch timers',
      );
    }
  }

  // ===================== COMMON ORDER APIs =====================

  /// POST: Upload images/PDFs for common order
  static Future<ApiResponse<List<dynamic>>> uploadCommonOrderFiles({
    required String orderId,
    required List<String> filePaths,
  }) async {
    try {
      final formData = FormData();

      for (String filePath in filePaths) {
        formData.files.add(
          MapEntry('files', await MultipartFile.fromFile(filePath)),
        );
      }

      final response = await _dio.post(
        '/api/commonorder/$orderId/upload',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<List<dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Files uploaded successfully',
          data: response.data['data'] as List<dynamic>? ?? [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to upload files',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to upload files',
      );
    }
  }

  /// DELETE: Delete uploaded image/PDF from common order
  static Future<ApiResponse<List<dynamic>>> deleteCommonOrderImage({
    required String orderId,
    required String imageId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/commonorder/$orderId/deleteimage/$imageId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<List<dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Image deleted successfully',
          data: response.data['data'] as List<dynamic>? ?? [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete image',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete image',
      );
    }
  }

  /// POST: Add sub-item to common order
  static Future<ApiResponse<Map<String, dynamic>>> addCommonOrderSubItem({
    required String orderId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await _dio.post(
        '/api/commonorder/$orderId/unit/addsubitem',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to add sub item',
      );
    }
  }

  /// PUT: Update sub-item in common order
  static Future<ApiResponse<Map<String, dynamic>>> updateCommonOrderSubItem({
    required String orderId,
    required String subItemId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$orderId/unit/updatesubitem/$subItemId',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to update sub item',
      );
    }
  }

  /// DELETE: Delete sub-item from common order
  static Future<ApiResponse<Map<String, dynamic>>> deleteCommonOrderSubItem({
    required String orderId,
    required String subItemId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/commonorder/$orderId/unit/deletesubitem/$subItemId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete sub item',
      );
    }
  }

  /// DELETE: Delete all sub-items from common order
  static Future<ApiResponse<Map<String, dynamic>>>
  deleteAllCommonOrderSubItems({required String orderId}) async {
    try {
      final response = await _dio.delete(
        '/api/commonorder/deleteallsubunits/$orderId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete all sub items',
      );
    }
  }

  /// PUT: Submit common order
  static Future<ApiResponse<Map<String, dynamic>>> submitCommonOrder({
    required String orderId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$orderId/submitorder',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to submit order',
      );
    }
  }

  /// PUT: Send to procurement
  static Future<ApiResponse<Map<String, dynamic>>> sendToProcurement({
    required String orderId,
    required String orderItemId,
    required String organizationId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$orderId/$orderItemId/$organizationId/senttoprocurement',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to send to procurement',
      );
    }
  }

  /// GET: Get single ordered item
  static Future<ApiResponse<Map<String, dynamic>>> getSingleOrderedItem({
    required String orderId,
    required String orderItemId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/commonorder/$orderId/$orderItemId/getsingleordereditem',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to get ordered item',
      );
    }
  }

  /// PATCH: Generate PDF link
  static Future<ApiResponse<Map<String, dynamic>>> generateCommonOrderPdfLink({
    required String orderId,
    required String organizationId,
    required String orderItemId,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/commonorder/generatelink/$orderId/$organizationId/$orderItemId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      return ApiResponse<Map<String, dynamic>>.fromJson(
        response.data,
        response.statusCode!,
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to generate PDF link',
      );
    }
  }

  static String formatServerDateTime(String dateTime) {
    try {
      final dt = DateTime.parse(dateTime);
      return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTime;
    }
  }
}


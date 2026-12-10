import 'package:dio/dio.dart';
import 'core/api_service_auth.dart';

class SubscriptionService {
  static final Dio _dio = ApiService.dio;

  // --- BACKEND APIS ---

  /// Step 1: Choose Subscription Plan
  static Future<ApiResponse<Map<String, dynamic>>> chooseSubscriptionMode({
    required String newPlanType,
  }) async {
    try {
      final response = await _dio.post(
        '/api/subscriptionpayment/choosesubscriptionmode',
        data: {'newPlanType': newPlanType},
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'],
          data: response.data['data'], // Contains orderId, amount, currency
        );
      }
      return ApiResponse(success: false, statusCode: response.statusCode ?? 400, message: response.data['message'] ?? 'Failed to initiate plan');
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: ApiService.getDetailedErrorMessage(e));
    }
  }

  /// Step 5: Verify Payment on Backend
  static Future<ApiResponse<dynamic>> verifyPayment({
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    try {
      final response = await _dio.post(
        '/api/subscriptionpayment/verify',
        data: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(success: true, statusCode: 200, message: response.data['message']);
      }
      return ApiResponse(success: false, statusCode: response.statusCode ?? 400, message: response.data?['message']?.toString() ?? 'Failed to verify payment');
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: ApiService.getDetailedErrorMessage(e));
    }
  }

  // --- RAZORPAY DIRECT APIS (Simulated Custom Flow) ---
  // Note: In production, use the official razorpay_flutter SDK.
  // These calls mimic the internal/affordability APIs as requested.

  static Future<bool> sendRazorpayOtp({
    required String keyId,
    required String contact,
  }) async {
    try {
      // Using shared external Dio instance as requested
      final rzpDio = ApiService.externalDio;
      final response = await rzpDio.post(
        'https://api.razorpay.com/v1/customers/eligibility/otp/send',
        queryParameters: {'key_id': keyId},
        data: {'contact': contact},
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  static Future<bool> verifyRazorpayOtp({
    required String keyId,
    required String contact,
    required String otp,
  }) async {
    try {
      final rzpDio = ApiService.externalDio;
      final response = await rzpDio.post(
        'https://api.razorpay.com/v1/customers/eligibility/otp/verify',
        queryParameters: {'key_id': keyId},
        data: {
          'contact': contact,
          'otp': otp,
          // 'amount': amount, // Add if required by API
          // 'currency': currency,
        },
      );
      // Check if response contains customer data indicating success
      return response.data['customer'] != null;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>?> createRazorpayPayment({
    required String keyId,
    required String contact,
    required String currency,
    required double amount,
    required String orderId,
    String method = 'paylater',
    String provider = 'rzpx_postpaid',
  }) async {
    try {
      final rzpDio = ApiService.externalDio;
      // This endpoint usually requires session tokens and complex headers in a real browser environment.
      // We are sending the payload as requested.
      final response = await rzpDio.post(
        'https://api.razorpay.com/v1/standard_checkout/payments/create/ajax',
        queryParameters: {
          'key_id': keyId,
          // 'session_token': '...' // Add if you have a mechanism to get this
        },
        data: {
          'description': 'Subscription Payment',
          'key_id': keyId,
          'contact': contact,
          'currency': currency,
          'amount': amount,
          'order_id': orderId,
          'method': method,
          'provider': provider,
          // Add dummy tracking fields if API insists
          '_library': 'checkoutjs',
          '_platform': 'browser',
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType, // AJAX often uses form-urlencoded
        ),
      );

      // Expecting response: { request: { content: { payment_id: "...", callback_url: "..." } } }
      if (response.data['request'] != null && response.data['request']['content'] != null) {
        return response.data['request']['content'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}

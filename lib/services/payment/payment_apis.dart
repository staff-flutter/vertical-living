import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class PaymentConfirmationService {
  static final Dio _dio = ApiService.dio;

  static T _process<T>(Response res, {T Function(dynamic)? transform}) {
    if (transform != null) return transform(res.data);
    return res.data;
  }

  static T _handleError<T>(Object error) {
    if (error is DioException) {
      throw error.response?.data ?? error.message ?? 'Failed';
    }
    throw error.toString();
  }

  // GET: Payment Confirmation Overview
  static Future<Map<String, dynamic>> getPaymentConfirmation(String projectId) async {
    
    try {
      final res = await _dio.get('/api/paymentconfirmation/getpaymentconfirmation/$projectId', options: Options(extra: {'noRetry': true}));
      
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      
      return _handleError(e);
    }
  }

  // PUT: Toggle Consent Requirement
  static Future<bool> toggleConsent(String projectId) async {
    try {
      final res = await _dio.put('/api/paymentconfirmation/toggleconsent/$projectId', options: Options(extra: {'noRetry': true}));
      return _process<bool>(res, transform: (data) => data['data'] as bool);
    } catch (e) {
      return _handleError(e);
    }
  }

  // POST: Generate Consent Link
  static Future<String> generatePaymentConsentLink(String projectId) async {
    try {
      final res = await _dio.post('/api/paymentconfirmation/generatepaymentconsentlink/$projectId', options: Options(extra: {'noRetry': true}));
      return _process<String>(res, transform: (data) => data['data']['link'] as String);
    } catch (e) {
      return _handleError(e);
    }
  }

  // POST: Accept Consent
  static Future<bool> acceptConsent(String projectId, String token) async {
    try {
      final res = await _dio.post('/api/paymentconfirmation/acceptconsent/$projectId/$token', options: Options(extra: {'noRetry': true}));
      return _process<bool>(res, transform: (data) => data['ok'] == true);
    } catch (e) {
      return _handleError(e);
    }
  }

  // GET: Get Payment Schedule
  static Future<Map<String, dynamic>> getPaymentSchedule(String projectId) async {
    try {
      final res = await _dio.get('/api/paymentconfirmation/getschedule/$projectId', options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // PUT: Client Approval Status
  static Future<Map<String, dynamic>> updateClientApprovalStatus(String projectId, String status) async {
    try {
      final res = await _dio.put('/api/paymentconfirmation/clientapprovalstatus/$projectId', data: { "status": status }, options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // PUT: Update Due Date
  static Future<Map<String, dynamic>> updateDueDate(String projectId, String dueDate) async {

    try {
      final requestData = {"dueDate": dueDate};

      final res = await _dio.put('/api/paymentconfirmation/dueDate/$projectId', data: requestData, options: Options(extra: {'noRetry': true}));

      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      
      if (e is DioException) {

      }
      return _handleError(e);
    }
  }

  // PUT: Client Notes
  static Future<Map<String, dynamic>> updateClientNotes(String projectId, String notes) async {
    try {
      final res = await _dio.put('/api/paymentconfirmation/clientnotes/$projectId', data: {"notes": notes}, options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // PUT: MD Approval Status
  static Future<Map<String, dynamic>> updateMdApprovalStatus(String projectId, String status) async {
    try {
      final res = await _dio.put('/api/paymentconfirmation/mdapprovalstatus/$projectId', data: { "status": status }, options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // PUT: MD Notes
  static Future<Map<String, dynamic>> updateMdNotes(String projectId, String notes) async {
    try {
      final res = await _dio.put('/api/paymentconfirmation/mdnotes/$projectId', data: {"notes": notes}, options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // POST: Create Razorpay Order
  static Future<Map<String, dynamic>> createOrder(String projectId, String clientId) async {
    try {
      final res = await _dio.post('/api/paymentconfirmation/createorder/$projectId', data: { "clientId": clientId }, options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // POST: Verify Payment
  static Future<Map<String, dynamic>> verifyPayment(String projectId, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post('/api/paymentconfirmation/verifypayment/$projectId', data: body, options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // GET: Get Transaction Info
  static Future<Map<String, dynamic>> getTransaction(String projectId) async {
    try {
      final res = await _dio.get('/api/paymentconfirmation/gettransaction/$projectId', options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // GET: Get All Quotes
  static Future<List<dynamic>> getAllQuotes(String projectId) async {
    try {
      final res = await _dio.get('/api/paymentconfirmation/getallquotes/$projectId', options: Options(extra: {'noRetry': true}));
      return _process<List<dynamic>>(res, transform: (data) => data['data'] ?? []);
    } catch (e) {
      return _handleError(e);
    }
  }

  // GET: Get Single Quote
  static Future<Map<String, dynamic>?> getSingleQuote(String projectId, String id) async {
    try {
      final res = await _dio.get('/api/paymentconfirmation/getsinglequotes/$projectId/$id', options: Options(extra: {'noRetry': true}));
      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      return _handleError(e);
    }
  }

  // PUT: Update Stage Deadline
  static Future<Map<String, dynamic>> updateDeadline(String projectId, String formId, String deadLine) async {

    try {
      final requestData = { "deadLine": deadLine };

      final res = await _dio.put('/api/paymentconfirmation/deadline/$projectId/$formId', data: requestData, options: Options(extra: {'noRetry': true}));

      return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
    } catch (e) {
      
      if (e is DioException) {

      }
      return _handleError(e);
    }
  }

  // PUT: Mark Stage as Completed
  // static Future<Map<String, dynamic>> markCompleted(String projectId) async {
  //   try {
  //     final res = await _dio.put('/api/paymentconfirmation/completionstatus/$projectId', options: Options(extra: {'noRetry': true}));
  //     return _process<Map<String, dynamic>>(res, transform: (data) => data['data']);
  //   } catch (e) {
  //     return _handleError(e);
  //   }
  // }

  static Future<ApiResponse<Map<String, dynamic>>> markCompleted({
    required String projectId,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '/api/paymentconfirmation/completionstatus/$projectId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      // Handle "Already completed" as success
      if (response.statusCode == 400 && response.data['message']?.toString().toLowerCase().contains('already completed') == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Stage already completed',
          data: response.data,
        );
      }

      return ApiResponse.fromJson(response.data, response.statusCode!);
    } on DioException catch (e) {

      // Handle "Already completed" as success even in exceptions
      if (e.response?.statusCode == 400 && e.response?.data?['message']?.toString().toLowerCase().contains('already completed') == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Stage already completed',
          data: e.response?.data,
        );
      }

      return ApiResponse(
          success: false,
          statusCode: e.response?.statusCode ?? 0,
          message: 'API Error: ${e.response?.data?['message'] ?? e.message} (Status: ${e.response?.statusCode})'
      );
    } catch (e) {
      
      return ApiResponse(success: false, statusCode: 0, message: 'Network Error: ${e.toString()}');
    }
  }
}

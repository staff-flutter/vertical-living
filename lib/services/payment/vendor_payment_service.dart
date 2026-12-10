// import 'package:dio/dio.dart';

// import '../core/api_service_auth.dart';

// class VendorPaymentService {
//   static final Dio _dio = ApiService.dio;

//   /// GET: Get all vendor payments with filters and pagination
//   static Future<ApiResponse<Map<String, dynamic>>> getAllVendorPayments({
//     String? organizationId,
//     String? vendorId,
//     int? page,
//     int? limit,
//     String? date,
//     String? search,
//     String? sortBy,
//     String? sortOrder,
//     String? createdFromDate,
//     String? createdToDate,
//     String? paymentFromDate,
//     String? paymentToDate,
//   }) async {
//     try {
//       final queryParams = <String, dynamic>{
//         if (organizationId != null) 'organizationId': organizationId,
//         if (vendorId != null) 'vendorId': vendorId,
//         if (page != null) 'page': page,
//         if (limit != null) 'limit': limit,
//         if (date != null) 'date': date,
//         if (search != null) 'search': search,
//         if (sortBy != null) 'sortBy': sortBy,
//         if (sortOrder != null) 'sortOrder': sortOrder,
//         if (createdFromDate != null) 'createdFromDate': createdFromDate,
//         if (createdToDate != null) 'createdToDate': createdToDate,
//         if (paymentFromDate != null) 'paymentFromDate': paymentFromDate,
//         if (paymentToDate != null) 'paymentToDate': paymentToDate,
//       };

//       final response = await _dio.get(
//         '/api/department/accounting/vendorpayment/getall',
//         queryParameters: queryParams,
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Vendor payments retrieved successfully',
//           data: {
//             'payments': response.data['data'] ?? [],
//             'pagination': response.data['pagination'] ?? {},
//           },
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to retrieve vendor payments',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve vendor payments',
//       );
//     }
//   }

//   /// POST: Create new vendor payment
//   static Future<ApiResponse<Map<String, dynamic>>> createVendorPayment({
//     required String vendorId,
//     required String organizationId,
//     required String vendorName,
//     required DateTime paymentDate,
//     required String paymentMode,
//     required String paidThrough,
//     required List<Map<String, dynamic>> items,
//     double? totalAmount,
//     double? totalDueAmount,
//     String? notes,
//   }) async {
//     try {
//       final body = {
//         'vendorId': vendorId,
//         'organizationId': organizationId,
//         'vendorName': vendorName,
//         'paymentDate': paymentDate.toIso8601String().split('T')[0],
//         'paymentMode': paymentMode.toLowerCase(),
//         'paidThrough': paidThrough,
//         'items': items,
//         if (totalAmount != null) 'totalAmount': totalAmount,
//         if (totalDueAmount != null) 'totalDueAmount': totalDueAmount,
//         if (notes != null && notes.isNotEmpty) 'notes': notes,
//       };

//       final response = await _dio.post(
//         '/api/department/accounting/vendorpayment/create',
//         data: body,
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.data is Map && response.data.containsKey('errors')) {

//       }

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Vendor payment created successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to create vendor payment',
//       );
//     } on DioException catch (e) {

//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to create vendor payment',
//       );
//     }
//   }

//   /// GET: Get single vendor payment by ID
//   static Future<ApiResponse<Map<String, dynamic>>> getSingleVendorPayment({
//     required String id,
//   }) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/accounting/vendorpayment/getsingle/$id',
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Vendor payment retrieved successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to retrieve vendor payment',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve vendor payment',
//       );
//     }
//   }

//   /// DELETE: Delete vendor payment by ID
//   static Future<ApiResponse<Map<String, dynamic>>> deleteVendorPayment({
//     required String id,
//   }) async {
//     try {
//       final response = await _dio.delete(
//         '/api/department/accounting/vendorpayment/delete/$id',
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Vendor payment deleted successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to delete vendor payment',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete vendor payment',
//       );
//     }
//   }
// }
import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class VendorPaymentService {
  static final Dio _dio = ApiService.dio;

  // ── 22: GET all vendor payments ─────────────────────────────────────────────

  static Future<ApiResponse<Map<String, dynamic>>> getAllVendorPayments({
    String? organizationId,
    String? vendorId,
    int? page,
    int? limit,
    String? date,
    String? search,
    String? sortBy,
    String? sortOrder,
    String? createdFromDate,
    String? createdToDate,
    String? paymentFromDate,
    String? paymentToDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        if (organizationId != null) 'organizationId': organizationId,
        if (vendorId != null) 'vendorId': vendorId,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
        if (date != null) 'date': date,
        if (search != null) 'search': search,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
        if (createdFromDate != null) 'createdFromDate': createdFromDate,
        if (createdToDate != null) 'createdToDate': createdToDate,
        if (paymentFromDate != null) 'paymentFromDate': paymentFromDate,
        if (paymentToDate != null) 'paymentToDate': paymentToDate,
      };

      final response = await _dio.get(
        '/api/department/accounting/vendorpayment/getall',
        queryParameters: queryParams,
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
              'Vendor payments retrieved successfully',
          data: {
            'payments': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to retrieve vendor payments',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve vendor payments',
      );
    }
  }

  // ── 23: POST create vendor payment ─────────────────────────────────────────

  static Future<ApiResponse<Map<String, dynamic>>> createVendorPayment({
    required String vendorId,
    required String organizationId,
    required String vendorName,
    required DateTime paymentDate,
    required String paymentMode,
    required String paidThrough,
    required List<Map<String, dynamic>> items,
    double? totalAmount,
    double? totalDueAmount,
    String? notes,
  }) async {
    try {
      final body = {
        'vendorId': vendorId,
        'organizationId': organizationId,
        'vendorName': vendorName,
        'paymentDate': paymentDate.toIso8601String().split('T')[0],
        'paymentMode': paymentMode.toLowerCase(),
        'paidThrough': paidThrough,
        'items': items,
        if (totalAmount != null) 'totalAmount': totalAmount,
        if (totalDueAmount != null) 'totalDueAmount': totalDueAmount,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final response = await _dio.post(
        '/api/department/accounting/vendorpayment/create',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ?? 'Vendor payment created successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create vendor payment',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to create vendor payment',
      );
    }
  }

  // ── 23A: PUT update vendor payment ─────────────────────────────────────────

  /// Update an existing vendor payment record by ID.
  /// Uses the same payload shape as [createVendorPayment].
  static Future<ApiResponse<Map<String, dynamic>>> updateVendorPayment({
    required String id,
    required String vendorId,
    required String organizationId,
    required String vendorName,
    required DateTime paymentDate,
    required String paymentMode,
    required String paidThrough,
    required List<Map<String, dynamic>> items,
    double? totalAmount,
    double? totalDueAmount,
    String? notes,
  }) async {
    try {
      final body = {
        'vendorId': vendorId,
        'organizationId': organizationId,
        'vendorName': vendorName,
        'paymentDate': paymentDate.toIso8601String().split('T')[0],
        'paymentMode': paymentMode.toLowerCase(),
        'paidThrough': paidThrough,
        'items': items,
        if (totalAmount != null) 'totalAmount': totalAmount,
        if (totalDueAmount != null) 'totalDueAmount': totalDueAmount,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final response = await _dio.put(
        '/api/department/accounting/vendorpayment/update/$id',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ?? 'Vendor payment updated successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update vendor payment',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to update vendor payment',
      );
    }
  }

  // ── 23B: POST send to payment section ──────────────────────────────────────

  /// Send a vendor payment record to the payments section.
  static Future<ApiResponse<Map<String, dynamic>>> sendToPayment({
    required String id,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/vendorpayment/sendtopayment/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Successfully sent to payment',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to send to payment section',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to send to payment section',
      );
    }
  }

  // ── 24: GET single vendor payment ───────────────────────────────────────────

  static Future<ApiResponse<Map<String, dynamic>>> getSingleVendorPayment({
    required String id,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/vendorpayment/getsingle/$id',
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
              'Vendor payment retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to retrieve vendor payment',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve vendor payment',
      );
    }
  }

  // ── 25: DELETE vendor payment ───────────────────────────────────────────────

  static Future<ApiResponse<Map<String, dynamic>>> deleteVendorPayment({
    required String id,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/vendorpayment/delete/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ?? 'Vendor payment deleted successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete vendor payment',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete vendor payment',
      );
    }
  }
}

import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class ExpenseService {
  static final Dio _dio = ApiService.dio;

  // ===================== EXPENSE APIS =====================

  /// POST: Create new expense
  static Future<ApiResponse<Map<String, dynamic>>> createExpense({
    required String organizationId,
    String? vendorId,
    required String vendorName,
    String? dateOfPayment,
    required double amount,
    required String paidThrough,
    String? notes,
    String? projectId,
  }) async {
    try {
      final body = {
        'organizationId': organizationId,
        'vendorName': vendorName,
        'amount': amount,
        'paidThrough': paidThrough,
        if (vendorId != null) 'vendorId': vendorId,
        if (dateOfPayment != null) 'dateOfPayment': dateOfPayment,
        if (notes != null) 'notes': notes,
      };

      final response = await _dio.post(
        '/api/department/accounting/expense/create',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Expense created successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create expense',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to create expense',
      );
    }
  }

  /// PUT: Update expense
  static Future<ApiResponse<Map<String, dynamic>>> updateExpense({
    required String id,
    String? vendorId,
    String? vendorName,
    String? invoiceNumber,
    String?
    dateOfPayment, // This usually maps to expenseDate or dueDate depending on backend
    String? expenseDate,
    String? dueDate,
    double? amount,
    String? paidThrough,
    String? notes,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (vendorId != null) body['vendorId'] = vendorId;
      if (vendorName != null) body['vendorName'] = vendorName;
      if (invoiceNumber != null) body['invoiceNumber'] = invoiceNumber;
      if (dateOfPayment != null) body['dateOfPayment'] = dateOfPayment;
      if (expenseDate != null) body['expenseDate'] = expenseDate;
      if (dueDate != null) body['dueDate'] = dueDate;
      if (amount != null) body['amount'] = amount;
      if (paidThrough != null) body['paidThrough'] = paidThrough;
      if (notes != null) body['notes'] = notes;

      final response = await _dio.put(
        '/api/department/accounting/expense/update/$id',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 &&
          (response.data['success'] == true || response.data['ok'] == true)) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Expense updated successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update expense',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to update expense',
      );
    }
  }

  /// DELETE: Delete expense
  static Future<ApiResponse<dynamic>> deleteExpense({
    required String id,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/expense/delete/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Expense deleted successfully',
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete expense',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete expense',
      );
    }
  }

  /// GET: Get single expense by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleExpense({
    required String id,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/expense/getsingle/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      if (response.statusCode == 200 &&
          (response.data['ok'] == true || response.data['success'] == true)) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Expense retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve expense',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve expense',
      );
    }
  }

  /// GET: Get all expenses with filters
  static Future<ApiResponse<Map<String, dynamic>>> getAllExpenses({
    required String organizationId,
    String? vendorId,
    String? search,
    String? date,
    double? minAmount,
    double? maxAmount,
    String? paidThrough,
    int? page,
    int? limit,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        if (vendorId != null) 'vendorId': vendorId,
        if (search != null) 'search': search,
        if (date != null) 'date': date,
        if (minAmount != null) 'minAmount': minAmount,
        if (maxAmount != null) 'maxAmount': maxAmount,
        if (paidThrough != null) 'paidThrough': paidThrough,
        if (page != null) 'page': page,
        if (limit != null) 'limit': limit,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
      };

      final response = await _dio.get(
        '/api/department/accounting/expense/getall',
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200) {
        final message =
            response.data['message'] ?? 'Expenses retrieved successfully';
        final isSuccess =
            response.data['success'] == true ||
            message.contains('successfully');

        return ApiResponse<Map<String, dynamic>>(
          success: isSuccess,
          statusCode: 200,
          message: message,
          data: {
            'expenses': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve expenses',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve expenses',
      );
    }
  }

  /// GET: Get expense statistics
  static Future<ApiResponse<Map<String, dynamic>>> getExpenseStatistics({
    required String organizationId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      };

      final response = await _dio.get(
        '/api/department/accounting/expense/getstatistics',
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ?? 'Statistics retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve statistics',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve statistics',
      );
    }
  }

  /// POST: Sync expense to payments department
  static Future<ApiResponse<Map<String, dynamic>>> syncToPayments({
    required String expenseId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/expense/synctopayments/$expenseId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 &&
          (response.data['ok'] == true || response.data['success'] == true)) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Expense sent to payment',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to sync expense',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to sync expense',
      );
    }
  }
}

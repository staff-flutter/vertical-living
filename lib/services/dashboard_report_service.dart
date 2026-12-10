import 'package:dio/dio.dart';

class DashboardReportService {
  final Dio dio;

  DashboardReportService(this.dio);

  T _process<T>(Response response, {T Function(dynamic)? transform}) {
    if (transform != null) return transform(response.data);
    return response.data;
  }

  Never _handleError(Object error, [StackTrace? stack]) {
    if (error is DioException) {
      if (error.response != null) {
        throw error.response?.data ?? error.message;
      }
      throw error.message.toString();
    }
    throw error.toString();
  }

  // ─────────────────────────────────────────────────────────────
  // 333 · Order Material Summary
  // Response: { summary: {...}, procurementStatus: {...} }
  // ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getOrderMaterialSummary({
    required String organizationId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await dio.get(
        '/api/orgs/reports/get/order-material/$organizationId',
        queryParameters: {
          if (startDate != null) 'startDate': startDate,
          if (endDate != null) 'endDate': endDate,
        },
      );
      return _process<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, s) {
      _handleError(e, s);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 334 · Order Material Line Chart
  // Response: monthly ordering trend data
  // ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getOrderMaterialLineChart({
    required String organizationId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await dio.get(
        '/api/orgs/reports/get/order-material-line-chart/$organizationId',
        queryParameters: {
          if (startDate != null) 'startDate': startDate,
          if (endDate != null) 'endDate': endDate,
        },
      );
      return _process<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, s) {
      _handleError(e, s);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 335 · Material Arrival Summary
  // Response: { verificationRate, arrivalEfficiency, pendingVerification }
  // ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getMaterialArrivalSummary({
    required String organizationId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await dio.get(
        '/api/orgs/reports/get/material-arrival/$organizationId',
        queryParameters: {
          if (startDate != null) 'startDate': startDate,
          if (endDate != null) 'endDate': endDate,
        },
      );
      return _process<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, s) {
      _handleError(e, s);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 336 · Material Arrival Line Chart
  // Response: monthly arrival trend data
  // ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getMaterialArrivalLineChart({
    required String organizationId,
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await dio.get(
        '/api/orgs/reports/get/material-arrival-line-chart/$organizationId',
        queryParameters: {
          if (startDate != null) 'startDate': startDate,
          if (endDate != null) 'endDate': endDate,
        },
      );
      return _process<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, s) {
      _handleError(e, s);
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 337 · Projects Report
  // Response: { summary: {...}, projects: [...] }
  // ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getProjectsReport({
    required String organizationId,
    String? status,
    String? priority,
    String? completion,
  }) async {
    try {
      final response = await dio.get(
        '/api/orgs/reports/get/projects/$organizationId',
        queryParameters: {
          if (status != null) 'status': status,
          if (priority != null) 'priority': priority,
          if (completion != null) 'completion': completion,
        },
      );
      return _process<Map<String, dynamic>>(
        response,
        transform: (data) => data ?? {},
      );
    } catch (e, s) {
      _handleError(e, s);
    }
  }
}

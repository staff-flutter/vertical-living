import 'package:dio/dio.dart';
import 'package:vertical_living/models/EB%20MODELS/ebanalyticsmodel.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

/// EB Analytics calls (dashboard summary, per-premises analytics, chart data,
/// billing KPIs), matching the confirmed ApiService.dio pattern.
class EBAnalyticsService {
  static const _base = '/api/eb/logs/analytics';

  /// GET /api/eb/logs/analytics/:organizationId/dashboard
  static Future<ApiResponse<EBDashboardStats>> getDashboardStats(
    String organizationId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/$organizationId/dashboard',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<EBDashboardStats>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Dashboard stats fetched',
          data: EBDashboardStats.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch dashboard stats',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// GET /api/eb/logs/analytics/:organizationId/premises
  static Future<ApiResponse<List<PremisesConsumptionAnalytics>>>
  getPremisesAnalytics(String organizationId) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/$organizationId/premises',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final raw = response.data['data'];
        final list = raw is List ? raw : (raw == null ? [] : [raw]);
        return ApiResponse<List<PremisesConsumptionAnalytics>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Premises analytics fetched',
          data: list
              .map(
                (e) => PremisesConsumptionAnalytics.fromJson(
                  e as Map<String, dynamic>,
                ),
              )
              .toList(),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to fetch premises analytics',
        data: <PremisesConsumptionAnalytics>[],
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
        data: <PremisesConsumptionAnalytics>[],
      );
    }
  }

  /// GET /api/eb/logs/analytics/:organizationId/line-chart/consumption
  /// period: today | week | month | year | custom
  static Future<ApiResponse<ConsumptionChartResponse>> getConsumptionChart({
    required String organizationId,
    required String period,
    String? premisesId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    try {
      final query = <String, dynamic>{
        'period': period,
        if (premisesId != null && premisesId.isNotEmpty)
          'premisesId': premisesId,
        if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
        if (toDate != null) 'toDate': toDate.toIso8601String(),
      };

      final response = await ApiService.dio.get(
        '$_base/$organizationId/line-chart/consumption',
        queryParameters: query,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<ConsumptionChartResponse>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Consumption chart fetched',
          data: ConsumptionChartResponse.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message:
            response.data['message'] ?? 'Failed to fetch consumption chart',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// GET /api/eb/logs/analytics/:organizationId/bill/kpi
  static Future<ApiResponse<EBBillKpi>> getBillKpi(
    String organizationId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/$organizationId/bill/kpi',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<EBBillKpi>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Bill KPI fetched',
          data: EBBillKpi.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch bill KPI',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// GET /api/eb/logs/analytics/:organizationId/:premisesId/charge
  /// view: monthly | yearly
  static Future<ApiResponse<Map<String, dynamic>>> getPremisesChargeHistory({
    required String organizationId,
    required String premisesId,
    required String view,
    int? year,
    int? fromYear,
    int? toYear,
  }) async {
    try {
      final query = <String, dynamic>{
        'view': view,
        if (year != null) 'year': year,
        if (fromYear != null) 'fromYear': fromYear,
        if (toYear != null) 'toYear': toYear,
      };

      final response = await ApiService.dio.get(
        '$_base/$organizationId/$premisesId/charge',
        queryParameters: query,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Charge history fetched',
          data: response.data['data'] as Map<String, dynamic>? ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch charge history',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }
}

import 'package:dio/dio.dart';
import 'package:vertical_living/models/EB%20MODELS/eblogmodel.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

/// EB Log CRUD calls, matching the confirmed ApiService.dio pattern used by
/// PremisesService / TariffService.
class EBLogService {
  static const _base = '/api/eb/logs';

  /// GET /api/eb/logs/get-all/:organizationId
  /// Optional filters: premisesId, fromDate, toDate, minReading, maxReading, search
  static Future<ApiResponse<List<EBLogModel>>> getAllLogs(
    String organizationId, {
    String? premisesId,
    DateTime? fromDate,
    DateTime? toDate,
    double? minReading,
    double? maxReading,
    String? search,
  }) async {
    try {
      final query = <String, dynamic>{
        if (premisesId != null && premisesId.isNotEmpty)
          'premisesId': premisesId,
        if (fromDate != null) 'fromDate': fromDate.toIso8601String(),
        if (toDate != null) 'toDate': toDate.toIso8601String(),
        if (minReading != null) 'minReading': minReading,
        if (maxReading != null) 'maxReading': maxReading,
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final response = await ApiService.dio.get(
        '$_base/get-all/$organizationId',
        queryParameters: query,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final raw = response.data['data'];
        final list = raw is List ? raw : (raw == null ? [] : [raw]);
        return ApiResponse<List<EBLogModel>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Logs fetched successfully',
          data: list
              .map((e) => EBLogModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }

      if (response.statusCode == 404) {
        return ApiResponse<List<EBLogModel>>(
          success: true,
          statusCode: 200,
          message: 'No logs found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch logs',
        data: <EBLogModel>[],
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
        data: <EBLogModel>[],
      );
    }
  }

  /// GET /api/eb/logs/get/:organizationId/:logId
  static Future<ApiResponse<EBLogModel>> getSingleLog({
    required String organizationId,
    required String logId,
  }) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/get/$organizationId/$logId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<EBLogModel>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Log fetched successfully',
          data: EBLogModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch log details',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// POST /api/eb/logs/create/:organizationId
  static Future<ApiResponse<EBLogModel>> createLog({
    required String organizationId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await ApiService.dio.post(
        '$_base/create/$organizationId',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data['ok'] == true) {
        return ApiResponse<EBLogModel>(
          success: true,
          statusCode: response.statusCode ?? 201,
          message: response.data['message'] ?? 'Log created successfully',
          data: EBLogModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create log',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// PUT /api/eb/logs/update/:organizationId/:logId
  static Future<ApiResponse<EBLogModel>> updateLog({
    required String organizationId,
    required String logId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '$_base/update/$organizationId/$logId',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<EBLogModel>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Log updated successfully',
          data: EBLogModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update log',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// DELETE /api/eb/logs/delete/:organizationId/:logId
  static Future<ApiResponse<dynamic>> deleteLog({
    required String organizationId,
    required String logId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '$_base/delete/$organizationId/$logId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Log deleted successfully',
          data: response.data['data'],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete log',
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

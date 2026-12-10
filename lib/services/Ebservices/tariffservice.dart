import 'package:dio/dio.dart';
import 'package:vertical_living/models/EB%20MODELS/tarriffmodel.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

/// Tariff CRUD calls, matching the same pattern as PremisesService: static
/// methods calling `ApiService.dio` directly, checking `response.data['ok']`,
/// and returning an `ApiResponse<T>`.
class TariffService {
  static const _base = '/api/eb/tariff';

  /// GET /api/eb/tariff/get-all/:organizationId
  static Future<ApiResponse<List<TariffModel>>> getAllTariffs(
    String organizationId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/get-all/$organizationId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final raw = response.data['data'];
        final list = raw is List ? raw : (raw == null ? [] : [raw]);
        return ApiResponse<List<TariffModel>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Tariffs fetched successfully',
          data: list
              .map((e) => TariffModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }

      if (response.statusCode == 404) {
        return ApiResponse<List<TariffModel>>(
          success: true,
          statusCode: 200,
          message: 'No tariffs found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch tariffs',
        data: <TariffModel>[],
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
        data: <TariffModel>[],
      );
    }
  }

  /// GET /api/eb/tariff/get/:organizationId/:tariffId
  static Future<ApiResponse<TariffModel>> getSingleTariff({
    required String organizationId,
    required String tariffId,
  }) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/get/$organizationId/$tariffId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<TariffModel>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Tariff fetched successfully',
          data: TariffModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch tariff details',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// POST /api/eb/tariff/create/:organizationId
  static Future<ApiResponse<TariffModel>> createTariff({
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
        return ApiResponse<TariffModel>(
          success: true,
          statusCode: response.statusCode ?? 201,
          message: response.data['message'] ?? 'Tariff created successfully',
          data: TariffModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create tariff',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// PUT /api/eb/tariff/update/:organizationId/:tariffId
  static Future<ApiResponse<TariffModel>> updateTariff({
    required String organizationId,
    required String tariffId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '$_base/update/$organizationId/$tariffId',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<TariffModel>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Tariff updated successfully',
          data: TariffModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update tariff',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// DELETE /api/eb/tariff/delete/:organizationId/:tariffId
  static Future<ApiResponse<dynamic>> deleteTariff({
    required String organizationId,
    required String tariffId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '$_base/delete/$organizationId/$tariffId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Tariff deleted successfully',
          data: response.data['data'],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete tariff',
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

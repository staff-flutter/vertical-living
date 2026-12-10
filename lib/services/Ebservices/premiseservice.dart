import 'package:dio/dio.dart';
import 'package:vertical_living/models/EB%20MODELS/premisesmodel.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

/// Premises CRUD calls, written to match the existing `ApiService` pattern:
/// each endpoint is its own method that talks to `ApiService.dio` directly,
/// checks `response.data['ok']`, and returns an `ApiResponse<T>`.
class PremisesService {
  static const _base = '/api/premises';

  /// GET /api/premises/get/:organizationId
  static Future<ApiResponse<List<PremisesModel>>> getAllPremises(
    String organizationId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/get/$organizationId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final raw = response.data['data'];
        final list = raw is List ? raw : (raw == null ? [] : [raw]);
        return ApiResponse<List<PremisesModel>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Premises fetched successfully',
          data: list
              .map((e) => PremisesModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }

      if (response.statusCode == 404) {
        return ApiResponse<List<PremisesModel>>(
          success: true,
          statusCode: 200,
          message: 'No premises found',
          data: [],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch premises',
        data: <PremisesModel>[],
      );
    } catch (e) {
      final errorMessage = ApiService.getDetailedErrorMessage(e);
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: errorMessage,
        data: <PremisesModel>[],
      );
    }
  }

  /// GET /api/premises/getsingle/:premisesId
  static Future<ApiResponse<PremisesModel>> getSinglePremises(
    String premisesId,
  ) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/getsingle/$premisesId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<PremisesModel>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Premises fetched successfully',
          data: PremisesModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch premises details',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// POST /api/premises/create/:organizationId
  static Future<ApiResponse<PremisesModel>> createPremises({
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
        return ApiResponse<PremisesModel>(
          success: true,
          statusCode: response.statusCode ?? 201,
          message: response.data['message'] ?? 'Premises created successfully',
          data: PremisesModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create premises',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// PUT /api/premises/update/:organizationId/:premisesId
  static Future<ApiResponse<PremisesModel>> updatePremises({
    required String organizationId,
    required String premisesId,
    required Map<String, dynamic> body,
  }) async {
    try {
      final response = await ApiService.dio.put(
        '$_base/update/$organizationId/$premisesId',
        data: body,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<PremisesModel>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Premises updated successfully',
          data: PremisesModel.fromJson(
            response.data['data'] as Map<String, dynamic>,
          ),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update premises',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  /// DELETE /api/premises/delete/:organizationId/:premisesId
  static Future<ApiResponse<dynamic>> deletePremises({
    required String organizationId,
    required String premisesId,
  }) async {
    try {
      final response = await ApiService.dio.delete(
        '$_base/delete/$organizationId/$premisesId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Premises deleted successfully',
          data: response.data['data'],
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete premises',
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
      );
    }
  }

  // ---------------------------------------------------------------------
  // NOT in the API doc you shared: the "Electricity Cost Summary" chart on
  // the overview screen needs a monthly/yearly billing-history endpoint.
  // Placeholder below, following the same call pattern — swap the URL once
  // you confirm the real route.
  // ---------------------------------------------------------------------

  /// Expected placeholder route: GET /api/premises/billing-summary/:premisesId?year=2026
  static Future<ApiResponse<List<MonthlyCost>>> getBillingSummary({
    required String premisesId,
    required int year,
  }) async {
    try {
      final response = await ApiService.dio.get(
        '$_base/billing-summary/$premisesId',
        queryParameters: {'year': year},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final raw = response.data['data'];
        final list = raw is List ? raw : (raw == null ? [] : [raw]);
        return ApiResponse<List<MonthlyCost>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Billing summary fetched',
          data: list
              .map((e) => MonthlyCost.fromJson(e as Map<String, dynamic>))
              .toList(),
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to fetch billing summary',
        data: <MonthlyCost>[],
      );
    } catch (e) {
      return ApiResponse(
        success: false,
        statusCode: 0,
        message: ApiService.getDetailedErrorMessage(e),
        data: <MonthlyCost>[],
      );
    }
  }
}

class MonthlyCost {
  final int month; // 1-12
  final double amount;

  const MonthlyCost({required this.month, required this.amount});

  factory MonthlyCost.fromJson(Map<String, dynamic> json) {
    return MonthlyCost(
      month: int.tryParse(json['month'].toString()) ?? 1,
      amount: double.tryParse(json['amount'].toString()) ?? 0,
    );
  }
}

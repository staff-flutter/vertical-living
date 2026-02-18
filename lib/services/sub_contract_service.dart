import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class SubContractService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      if (e.response?.data is Map<String, dynamic>) {
        return e.response!.data;
      }
      return {'ok': false, 'message': e.response?.data?.toString() ?? 'An unknown error occurred'};
    }
    return {'ok': false, 'message': e.toString()};
  }

  // Get all subcontracts
  static Future<Map<String, dynamic>> getAllSubContracts({
    required String organizationId,
    int page = 1,
    int limit = 10,
    String? status,
    String? projectId,
    String? search,
    double? labourCostMin,
    double? labourCostMax,
    double? materialCostMin,
    double? materialCostMax,
    double? totalCostMin,
    double? totalCostMax,
    String? dateOfCommencementFrom,
    String? dateOfCommencementTo,
    String? dateOfCompletionFrom,
    String? dateOfCompletionTo,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (status != null) 'status': status,
        if (projectId != null) 'projectId': projectId,
        if (search != null) 'search': search,
        if (labourCostMin != null) 'labourCostMin': labourCostMin,
        if (labourCostMax != null) 'labourCostMax': labourCostMax,
        if (materialCostMin != null) 'materialCostMin': materialCostMin,
        if (materialCostMax != null) 'materialCostMax': materialCostMax,
        if (totalCostMin != null) 'totalCostMin': totalCostMin,
        if (totalCostMax != null) 'totalCostMax': totalCostMax,
        if (dateOfCommencementFrom != null) 'dateOfCommencementFrom': dateOfCommencementFrom,
        if (dateOfCommencementTo != null) 'dateOfCommencementTo': dateOfCommencementTo,
        if (dateOfCompletionFrom != null) 'dateOfCompletionFrom': dateOfCompletionFrom,
        if (dateOfCompletionTo != null) 'dateOfCompletionTo': dateOfCompletionTo,
      };

      final response = await _dio.get(
        '/api/subcontract/getall/$organizationId',
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get single subcontract
  static Future<Map<String, dynamic>> getSingleSubContract(String subContractId) async {
    try {
      final response = await _dio.get('/api/subcontract/getsingle/$subContractId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Create subcontract
  static Future<Map<String, dynamic>> createSubContract({
    required String organizationId,
    required String projectId,
    required String workName,
    String? dateOfCommencement,
    String? dateOfCompletion,
    String? workerName,
    double? labourCost,
    double? materialCost,
    List<MultipartFile>? filesBeforeWork,
  }) async {
    try {
      final formData = FormData.fromMap({
        'organizationId': organizationId,
        'projectId': projectId,
        'workName': workName,
        if (dateOfCommencement != null) 'dateOfCommencement': dateOfCommencement,
        if (dateOfCompletion != null) 'dateOfCompletion': dateOfCompletion,
        if (workerName != null) 'workerName': workerName,
        if (labourCost != null) 'labourCost': labourCost,
        if (materialCost != null) 'materialCost': materialCost,
        if (filesBeforeWork != null) 'filesBeforeWork': filesBeforeWork,
      });
      final response = await _dio.post('/api/subcontract/create', data: formData);
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update subcontract
  static Future<Map<String, dynamic>> updateSubContract(
    String subContractId, {
    required String projectId,
    required String dateOfCommencement,
    required String dateOfCompletion,
    required String workerName,
    required String workName,
    required double labourCost,
    required double materialCost,
    required double totalCost,
  }) async {
    try {
      final response = await _dio.put(
        '/api/subcontract/update/$subContractId',
        data: {
          'workerData': {
            'projectId': projectId,
            'dateOfCommencement': dateOfCommencement,
            'dateOfCompletion': dateOfCompletion,
            'workerName': workerName,
            'workName': workName,
            'labourCost': labourCost,
            'materialCost': materialCost,
            'totalCost': totalCost,
          }
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update subcontract status
  static Future<Map<String, dynamic>> updateSubContractStatus(String subContractId, String status) async {
    try {
      final response = await _dio.put(
        '/api/subcontract/update-status/$subContractId',
        data: {'status': status},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Delete subcontract
  static Future<Map<String, dynamic>> deleteSubContract(String subContractId) async {
    try {
      final response = await _dio.delete('/api/subcontract/delete/$subContractId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Upload before work files
  static Future<Map<String, dynamic>> uploadBeforeWork(String subContractId, List<MultipartFile> files) async {
    try {
      final formData = FormData.fromMap({'files': files});
      final response = await _dio.post(
        '/api/subcontract/public/upload-before-work/$subContractId',
        data: formData,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Upload after work files
  static Future<Map<String, dynamic>> uploadAfterWork(String subContractId, List<MultipartFile> files) async {
    try {
      final formData = FormData.fromMap({'files': files});
      final response = await _dio.post(
        '/api/subcontract/public/upload-after-work/$subContractId',
        data: formData,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}

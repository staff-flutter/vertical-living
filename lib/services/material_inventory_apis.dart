import 'package:dio/dio.dart';

import 'core/api_service_auth.dart';

class MaterialInventoryService {
  static final Dio _dio = ApiService.dio;

  // ===================== INVENTORY APIS =====================

  /// GET: Get all materials with filters
  static Future<ApiResponse<Map<String, dynamic>>> getAllMaterials({
    required String organizationId,
    int page = 1,
    int limit = 20,
    String? search,
    String? category,
    String? subcategory,
    String? brand,
    String? model,
    String? itemCode,
    double? minMrp,
    double? maxMrp,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (category != null && category.isNotEmpty) 'category': category,
        if (subcategory != null && subcategory.isNotEmpty) 'subcategory': subcategory,
        if (brand != null && brand.isNotEmpty) 'brand': brand,
        if (model != null && model.isNotEmpty) 'model': model,
        if (itemCode != null && itemCode.isNotEmpty) 'itemCode': itemCode,
        if (minMrp != null) 'minMrp': minMrp,
        if (maxMrp != null) 'maxMrp': maxMrp,
      };

      final response = await _dio.get(
        '/api/materialinventory/getallmaterial',
        queryParameters: queryParams,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Fetched successfully',
          data: {
            'materials': response.data['data'] ?? [],
            'pagination': {
              'total': response.data['total'],
              'page': response.data['page'],
              'limit': response.data['limit'],
              'totalPages': response.data['totalPages'],
              'hasNextPage': response.data['hasNextPage'],
            }
          },
        );
      }
      return ApiResponse(success: false, statusCode: response.statusCode ?? 400, message: response.data['message'] ?? 'Failed to load materials');
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// GET: Get single material
  static Future<ApiResponse<Map<String, dynamic>>> getSingleMaterial(String id) async {
    try {
      final response = await _dio.get(
        '/api/materialinventory/$id/getsingle',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Fetched successfully',
          data: response.data['data'] ?? {},
        );
      }
      return ApiResponse(success: false, statusCode: response.statusCode ?? 400, message: 'Failed to load material');
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// DELETE: Delete material
  static Future<ApiResponse<dynamic>> deleteMaterial(String id) async {
    try {
      final response = await _dio.delete(
        '/api/materialinventory/$id/deletematerial',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(success: true, statusCode: 200, message: 'Deleted successfully');
      }
      return ApiResponse(success: false, statusCode: response.statusCode ?? 400, message: 'Failed to delete material');
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }

  /// PUT: Update material
  static Future<ApiResponse<Map<String, dynamic>>> updateMaterial({
    required String id,
    required Map<String, dynamic> specification,
  }) async {
    try {
      final body = {'specification': specification};

      final response = await _dio.put(
        '/api/materialinventory/$id/updatematerial',
        data: body,
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse(
          success: true,
          statusCode: 200,
          message: 'Updated successfully',
          data: response.data['data'],
        );
      }
      return ApiResponse(success: false, statusCode: response.statusCode ?? 400, message: response.data['message'] ?? 'Failed to update');
    } catch (e) {
      return ApiResponse(success: false, statusCode: 500, message: 'Error: $e');
    }
  }
}
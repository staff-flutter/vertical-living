import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class MaterialInventoryCartService {
  static final Dio _dio = ApiService.dio;

  /// POST: Add item to cart
  static Future<ApiResponse<Map<String, dynamic>>> addToCart({
    required String organizationId,
    required String projectId,
    required String productId,
    required int quantity,
    required Map<String, dynamic> specification,
  }) async {
    try {
      final response = await _dio.post(
        '/api/materialinventory/cart/add',
        data: {
          'organizationId': organizationId,
          'projectId': projectId,
          'productId': productId,
          'quantity': quantity,
          'specification': specification,
        },
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Item added to cart successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to add item to cart',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to add item to cart',
      );
    }
  }

  /// GET: Get active cart
  static Future<ApiResponse<Map<String, dynamic>>> getCart({
    required String organizationId,
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/materialinventory/cart/get',
        queryParameters: {
          'organizationId': organizationId,
          'projectId': projectId,
        },
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Cart retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve cart',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve cart',
      );
    }
  }

  /// PUT: Update cart item quantity
  static Future<ApiResponse<Map<String, dynamic>>> updateQuantity({
    required String cartId,
    required String itemCode,
    required int quantity,
  }) async {
    try {
      final response = await _dio.put(
        '/api/materialinventory/cart/update-quantity',
        data: {
          'cartId': cartId,
          'itemCode': itemCode,
          'quantity': quantity,
        },
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Cart item quantity updated successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update cart item quantity',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to update cart item quantity',
      );
    }
  }

  /// DELETE: Remove item from cart
  static Future<ApiResponse<Map<String, dynamic>>> removeItem({
    required String cartId,
    required String itemCode,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/materialinventory/cart/remove-item',
        data: {
          'cartId': cartId,
          'itemCode': itemCode,
        },
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Item removed from cart successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to remove item from cart',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to remove item from cart',
      );
    }
  }

  /// GET: Get cart history
  static Future<ApiResponse<List<Map<String, dynamic>>>> getCartHistory({
    required String organizationId,
    required String projectId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/materialinventory/cart/history',
        queryParameters: {
          'organizationId': organizationId,
          'projectId': projectId,
        },
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        final data = response.data['data'];
        List<Map<String, dynamic>> cartHistory = [];
        
        if (data is List) {
          cartHistory = List<Map<String, dynamic>>.from(data);
        }
        
        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Cart history retrieved successfully',
          data: cartHistory,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve cart history',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve cart history',
      );
    }
  }

  /// POST: Generate PDF for cart
  static Future<ApiResponse<Map<String, dynamic>>> generatePdf({
    required String projectId,
    required String cartId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/materialinventory/cart/generatematerial/pdf/$projectId/$cartId',
        options: Options(validateStatus: (status) => status != null && status < 500),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'PDF generated successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to generate PDF',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message: e.response?.data?['message'] ?? e.message ?? 'Failed to generate PDF',
      );
    }
  }
}
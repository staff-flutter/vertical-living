import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class CommonOrderService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      return e.response?.data ?? {'ok': false, 'message': 'An unknown error occurred'};
    }
    return {'ok': false, 'message': e.toString()};
  }

  // 221: Create a new Common Order Project
  static Future<Map<String, dynamic>> createCommonProject(
      String organizationId, String projectName) async {
    try {
      final response = await _dio.post(
        '/api/commonorder/createcommonproject/$organizationId',
        data: {'projectName': projectName},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 222: Edit a Common Order Project name
  static Future<Map<String, dynamic>> editCommonProject(
      String id, String projectName) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/editcommonproject/$id',
        data: {'projectName': projectName},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 223: Delete a Common Order Project
  static Future<Map<String, dynamic>> deleteCommonProject(String id) async {
    try {
      final response = await _dio.delete('/api/commonorder/deletecommonproject/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 224: Create new main unit under a project
  static Future<Map<String, dynamic>> createCommonOrderUnit(
    String id,
    String unitName, {
    int? quantity,
    double? singleUnitCost,
  }) async {
    try {
      final response = await _dio.post(
        '/api/commonorder/createcommonorder/$id/units',
        data: {
          'unitName': unitName,
          'quantity': quantity,
          'singleUnitCost': singleUnitCost,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 225: Edit existing unit details
  static Future<Map<String, dynamic>> editCommonOrderUnit(
    String id,
    String unitId,
    String unitName,
    int quantity,
    double singleUnitCost,
  ) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$id/editcommonorder/$unitId',
        data: {
          'unitName': unitName,
          'quantity': quantity,
          'singleUnitCost': singleUnitCost,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 226: Delete a unit from the project
  static Future<Map<String, dynamic>> deleteCommonOrderUnit(
      String id, String unitId) async {
    try {
      final response =
          await _dio.delete('/api/commonorder/$id/deletecommonorder/$unitId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 227: Add a new sub-item to a unit
  static Future<Map<String, dynamic>> addSubItem(
    String id,
    String unitId,
    String subItemName,
    int quantity,
    String unit,
  ) async {
    try {
      final response = await _dio.post(
        '/api/commonorder/$id/unit/$unitId/addsubitem',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 228: Update a sub-item in a unit
  static Future<Map<String, dynamic>> updateSubItem(
    String id,
    String unitId,
    String subItemId,
    String subItemName,
    int quantity,
    String unit,
  ) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$id/unit/$unitId/updatesubitem/$subItemId',
        data: {'subItemName': subItemName, 'quantity': quantity, 'unit': unit},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 229: Delete a sub-item from a unit
  static Future<Map<String, dynamic>> deleteSubItem(
      String id, String unitId, String subItemId) async {
    try {
      final response = await _dio
          .delete('/api/commonorder/$id/unit/$unitId/deletesubitem/$subItemId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 230: Update delivery location details
  static Future<Map<String, dynamic>> updateDeliveryLocation(
      String id, Map<String, String> details) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$id/delivery-location',
        data: details,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 231: Update shop details for the order
  static Future<Map<String, dynamic>> updateShopDetails(
      String id, Map<String, String> details) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$id/shop',
        data: details,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 232: Fetch all common orders under an organization
  static Future<Map<String, dynamic>> getAllDetails(
      String organizationId) async {
    try {
      final response = await _dio
          .get('/api/commonorder/getalldetails/$organizationId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 233: Fetch a single Common Order Project
  static Future<Map<String, dynamic>> getSingleProject(String id) async {
    try {
      final response = await _dio.get('/api/commonorder/getsingleproject/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 234: Mark a Common Order Project as completed
  static Future<Map<String, dynamic>> markAsCompleted(String id) async {
    try {
      final response = await _dio.put('/api/commonorder/completionstatus/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 235: Generate and attach PDF link for a Common Order
  static Future<Map<String, dynamic>> generatePdfLink(String id) async {
    try {
      final response = await _dio.patch('/api/commonorder/generatelink/$id');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 236: Delete a generated PDF from the project
  static Future<Map<String, dynamic>> deletePdf(String id, String pdfId) async {
    try {
      final response = await _dio.delete('/api/commonorder/delete/$id/$pdfId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // 237: Update PDF status (completed/pending)
  static Future<Map<String, dynamic>> updatePdfStatus(
      String id, String pdfId, String status) async {
    try {
      final response = await _dio.patch(
        '/api/commonorder/upddatepdfstatus/$id/$pdfId',
        data: {'status': status},
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get single submitted common order item
  static Future<Map<String, dynamic>> getSingleOrderedItem(
      String id, String orderItemId) async {
    try {
      final response = await _dio.get(
        '/api/commonorder/$id/$orderItemId/getsingleorderedItem',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Send common order to procurement module
  static Future<Map<String, dynamic>> sendToProcurement(
      String id, String orderItemId, String organizationId) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$id/$orderItemId/$organizationId/senttoprocurement',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Generate and save PDF for specific order item
  static Future<Map<String, dynamic>> generateOrderItemPdf(
      String organizationId, String id, String orderItemId) async {
    try {
      final response = await _dio.patch(
        '/api/commonorder/generatelink/$id/$organizationId/$orderItemId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Delete all sub-items in a common order
  static Future<Map<String, dynamic>> deleteAllSubItems(String id) async {
    try {
      final response = await _dio.delete(
        '/api/commonorder/deleteallsubunits/$id',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Submit common order and generate order number
  static Future<Map<String, dynamic>> submitOrder(String id) async {
    try {
      final response = await _dio.put(
        '/api/commonorder/$id/submitorder',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}

import 'package:dio/dio.dart';

class OrderMaterialService {
  final Dio dio;

  OrderMaterialService(this.dio);

  // Log all responses centrally
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    print('[OrderMaterialService] SUCCESS: ${response.requestOptions.method} ${response.requestOptions.path}');
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Log and handle errors
  T handleError<T>(Object error, [StackTrace? stackTrace]) {
    if (error is DioException) {
      final req = error.requestOptions;
      print('[OrderMaterialService] ERROR: ${req.method} ${req.path} - ${error.message}');
      if (error.response != null) {
        print('[OrderMaterialService] Server Response: ${error.response?.data}');
        throw error.response?.data ?? error.message;
      } else {
        throw error.message.toString();
      }
    } else {
      print('[OrderMaterialService] UNKNOWN ERROR: $error');
      throw error.toString();
    }
  }

  // 1. Get all details about the order material stage for a project
  Future<Map<String, dynamic>> getAllDetails({required String projectId}) async {
    try {
      final response = await dio.get('/api/orderingmaterial/getalldetails/$projectId');
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 2. Generate PDF and clear subItems
  Future<Map<String, dynamic>> generatePdfLink({
    required String projectId,
    required String organizationId,
  }) async {
    try {
      final response = await dio.patch('/api/orderingmaterial/generatelink/$projectId/$organizationId');
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data);
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 3. Delete a PDF
  Future<bool> deletePdf({required String projectId, required String pdfId}) async {
    try {
      final response = await dio.delete('/api/orderingmaterial/delete/$projectId/$pdfId');
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  // 4. Update PDF status
  Future<Map<String, dynamic>> updatePdfStatus({
    required String projectId,
    required String pdfId,
    required String status,
  }) async {
    try {
      final response = await dio.patch(
        '/api/orderingmaterial/upddatepdfstatus/$projectId/$pdfId',
        data: {'status': status},
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 5. Get public details (no authentication)
  Future<Map<String, dynamic>> getPublicDetails({required String projectId}) async {
    try {
      final response = await dio.get('/api/orderingmaterial/getpublic/$projectId');
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 6. Update delivery location
  Future<Map<String, dynamic>> updateDeliveryLocation({
    required String projectId,
    required String siteName,
    required String address,
    required String siteSupervisor,
    required String phoneNumber,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/delivery-location',
        data: {
          'siteName': siteName,
          'address': address,
          'siteSupervisor': siteSupervisor,
          'phoneNumber': phoneNumber,
        },
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 7. Update shop data (from library or manual entry)
  Future<Map<String, dynamic>> updateShop({
    required String projectId,
    required String shopName,
    required String address,
    required String contactPerson,
    required String phoneNumber,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/shop',
        data: {
          'shopName': shopName,
          'address': address,
          'contactPerson': contactPerson,
          'phoneNumber': phoneNumber,
        },
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 8. Add subitem to unit
  Future<Map<String, dynamic>> addSubItem({
    required String projectId,
    required String unitId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.post(
        '/api/orderingmaterial/$projectId/unit/$unitId/addsubitem',
        data: {
          'subItemName': subItemName,
          'quantity': quantity,
          'unit': unit,
        },
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['subItems'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 9. Delete subitem
  Future<bool> deleteSubItem({
    required String projectId,
    required String unitId,
    required String subItemId,
  }) async {
    try {
      final response = await dio.delete(
        '/api/orderingmaterial/$projectId/unit/$unitId/deletesubitem/$subItemId',
      );
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  // 10. Delete all subunits (subitems)
  Future<bool> deleteAllSubUnits({required String projectId}) async {
    try {
      final response = await dio.delete('/api/orderingmaterial/deleteallsubunits/$projectId');
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }

  // 11. Update subitem
  Future<Map<String, dynamic>> updateSubItem({
    required String projectId,
    required String unitId,
    required String subItemId,
    required String subItemName,
    required int quantity,
    required String unit,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/$projectId/unit/$unitId/updatesubitem/$subItemId',
        data: {
          'subItemName': subItemName,
          'quantity': quantity,
          'unit': unit,
        },
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['subItems'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 12. Update deadline
  Future<Map<String, dynamic>> updateDeadline({
    required String projectId,
    required String formId,
    required DateTime deadline,
  }) async {
    try {
      final response = await dio.put(
        '/api/orderingmaterial/deadline/$projectId/$formId',
        data: {
          'deadLine': deadline.toIso8601String(),
        },
      );
      return processResponse<Map<String, dynamic>>(response, transform: (data) => data['data'] ?? {});
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // 13. Mark order material stage as completed
  Future<bool> completeStage({required String projectId}) async {
    try {
      final response = await dio.put('/api/orderingmaterial/completionstatus/$projectId');
      processResponse(response);
      return true;
    } catch (e, stack) {
      handleError(e, stack);
      return false;
    }
  }
}

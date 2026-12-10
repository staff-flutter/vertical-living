// import 'package:dio/dio.dart';

// import '../core/api_service_auth.dart';

// class ProcurementApiService {
//   static final Dio _dio = ApiService.dio;

//   // Update shop details
//   static Future<ApiResponse<Map<String, dynamic>>> updateShop({
//     required String id,
//     required Map<String, dynamic> body,
//   }) async {
//     try {
//       final response = await _dio.put(
//         '/api/department/procurement/updateshop/$id',
//         data: body,
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to update shop',
//       );
//     }
//   }

//   // Update delivery location
//   static Future<ApiResponse<Map<String, dynamic>>> updateDelivery({
//     required String id,
//     required Map<String, dynamic> body,
//   }) async {
//     try {
//       final response = await _dio.put(
//         '/api/department/procurement/updatedelivery/$id',
//         data: body,
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to update delivery',
//       );
//     }
//   }

//   // Update total cost
//   static Future<ApiResponse<Map<String, dynamic>>> updateTotalCost({
//     required String id,
//     required num totalCost,
//   }) async {
//     try {
//       final response = await _dio.put(
//         '/api/department/procurement/updatetotalcost/$id',
//         data: {'totalCost': totalCost},
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to update total cost',
//       );
//     }
//   }

//   // Delete procurement
//   static Future<ApiResponse<Map<String, dynamic>>> deleteProcurement(
//     String id,
//   ) async {
//     try {
//       final response = await _dio.delete(
//         '/api/department/procurement/deleteprocurement/$id',
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to delete procurement',
//       );
//     }
//   }

//   // Get all procurement records (with optional filters)
//   static Future<ApiResponse<List<Map<String, dynamic>>>> getAllProcurements({
//     String? projectId,
//     String? organizationId,
//   }) async {
//     try {
//       Map<String, dynamic> query = {};

//       if (projectId != null && projectId.isNotEmpty) {
//         query['projectId'] = projectId;
//       }

//       if (organizationId != null && organizationId.isNotEmpty) {
//         query['organizationId'] = organizationId;
//       }

//       final response = await _dio.get(
//         '/api/department/procurement/getprocurementall',
//         queryParameters: query,
//       );

//       print('PROCUREMENT RESPONSE: ${response.data}');

//       print("FULL RESPONSE:");
//       print(response.data);

//       final dynamic data = response.data['data'];

//       List<Map<String, dynamic>> procurements = [];

//       if (data is List) {
//         procurements = List<Map<String, dynamic>>.from(data);
//       } else if (data is Map<String, dynamic>) {
//         final nestedList =
//             data['procurements'] ?? data['items'] ?? data['records'] ?? [];

//         procurements = List<Map<String, dynamic>>.from(nestedList);
//       }

//       return ApiResponse<List<Map<String, dynamic>>>(
//         success: true,
//         statusCode: response.statusCode ?? 200,
//         data: procurements,
//         message: response.data['message'],
//       );
//     } on DioException catch (e) {
//       print(e);

//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to get procurement records',
//       );
//     }
//   }

//   // Get single procurement record
//   static Future<ApiResponse<Map<String, dynamic>>> getSingleProcurement(
//     String id,
//   ) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/procurement/getprocurementsingle/$id',
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to get procurement record',
//       );
//     }
//   }

//   // Generate PDF
//   static Future<ApiResponse<Map<String, dynamic>>> generatePdf(
//     String id,
//   ) async {
//     try {
//       final response = await _dio.patch(
//         '/api/department/procurement/generatepdf/$id',
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to generate PDF',
//       );
//     }
//   }

//   // Delete a generated PDF
//   static Future<ApiResponse<Map<String, dynamic>>> deletePdf({
//     required String id,
//     required String pdfId,
//   }) async {
//     try {
//       final response = await _dio.delete(
//         '/api/department/procurement/deletepdf/$id/$pdfId',
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to delete PDF',
//       );
//     }
//   }

//   // Sync to logistics
//   static Future<ApiResponse<Map<String, dynamic>>> syncLogistics(
//     String id,
//   ) async {
//     try {
//       final response = await _dio.post(
//         '/api/department/procurement/synclogistics/$id',
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to sync to logistics',
//       );
//     }
//   }

//   // Sync total cost to accounting
//   static Future<ApiResponse<Map<String, dynamic>>> syncAccounting({
//     required String organizationId,
//     required String projectId,
//     required num totalCost,
//     required String upiId,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/department/procurement/syncaccounting/$organizationId/$projectId',
//         data: {'totalCost': totalCost, 'upiId': upiId},
//       );
//       return ApiResponse.fromJson(response.data, response.statusCode!);
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.message ?? 'Failed to sync to accounting',
//       );
//     }
//   }
// }

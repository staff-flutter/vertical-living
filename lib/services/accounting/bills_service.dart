// import 'dart:io';

// import 'package:dio/dio.dart';

// import '../core/api_service_auth.dart';

// class BillsService {
//   static final Dio _dio = ApiService.dio;

//   // ===================== BILLS APIS =====================

//   /// POST: Create new bill
//   static Future<ApiResponse<Map<String, dynamic>>> createBill({
//     required String organizationId,
//     String? vendorId,
//     required String vendorName,
//     required String accountsPayable,
//     String? subject,
//     required String billDate,
//     required String dueDate,
//     required List<Map<String, dynamic>> items,
//     required double totalAmount,
//     double? discountPercentage,
//     double? taxPercentage,
//     String? notes,
//   }) async {
//     try {
//       final body = {
//         'organizationId': organizationId,
//         'vendorName': vendorName,
//         'accountsPayable': accountsPayable,
//         'billDate': billDate,
//         'dueDate': dueDate,
//         'items': items,
//         'totalAmount': totalAmount,
//         if (vendorId != null) 'vendorId': vendorId,
//         if (subject != null) 'subject': subject,
//         if (discountPercentage != null) 'discountPercentage': discountPercentage,
//         if (taxPercentage != null) 'taxPercentage': taxPercentage,
//         if (notes != null) 'notes': notes,
//       };

//       final response = await _dio.post(
//         '/api/department/accounting/bill/createbill',
//         data: body,
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Bill created successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to create bill',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to create bill',
//       );
//     }
//   }

//   /// GET: Get all bills with filters and pagination
//   static Future<ApiResponse<Map<String, dynamic>>> getAllBills({
//     String? organizationId,
//     String? vendorId,
//     int? page,
//     int? limit,
//     String? date,
//     String? search,
//     String? sortBy,
//     String? sortOrder,
//   }) async {
//     try {
//       final queryParams = <String, dynamic>{};
//       if (organizationId != null) queryParams['organizationId'] = organizationId;
//       if (vendorId != null) queryParams['vendorId'] = vendorId;
//       if (page != null) queryParams['page'] = page;
//       if (limit != null) queryParams['limit'] = limit;
//       if (date != null) queryParams['date'] = date;
//       if (search != null) queryParams['search'] = search;
//       if (sortBy != null) queryParams['sortBy'] = sortBy;
//       if (sortOrder != null) queryParams['sortOrder'] = sortOrder;

//       final response = await _dio.get(
//         '/api/department/accounting/bill/getallbill',
//         queryParameters: queryParams,
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Bill retrieved successfully',
//           data: {
//             'bills': response.data['data'] ?? [],
//             'pagination': response.data['pagination'] ?? {},
//           },
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to retrieve bills',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve bills',
//       );
//     }
//   }

//   /// GET: Get single bill by ID
//   static Future<ApiResponse<Map<String, dynamic>>> getSingleBill({required String id}) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/accounting/bill/getsinglebill/$id',
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'bill retrieved successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to retrieve bill',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve bill',
//       );
//     }
//   }

//   /// DELETE: Delete bill by ID
//   static Future<ApiResponse<Map<String, dynamic>>> deleteBill({required String id}) async {
//     try {
//       final response = await _dio.delete(
//         '/api/department/accounting/bill/deletebill/$id',
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'bill deleted successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to delete bill',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete bill',
//       );
//     }
//   }

//   static Future<ApiResponse<Map<String, dynamic>>> updateBill({
//     required String id,
//     required Map<String, dynamic> updateData,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/department/accounting/bill/updatebill/$id',
//         data: updateData,
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Bill updated successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to update bill',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to update bill',
//       );
//     } catch (e, stackTrace) {
//       rethrow;
//     }
//   }

//   static Future<ApiResponse<Map<String, dynamic>>> uploadImages({
//     required String id,
//     required List<File> files,
//   }) async {
//     try {
//       final formData = FormData();
//       for (var file in files) {
//         formData.files.add(MapEntry(
//           'files', // Field name 'files' based on spec
//           await MultipartFile.fromFile(file.path, filename: file.path.split(Platform.pathSeparator).last),
//         ));
//       }

//       final response = await _dio.post(
//         '/api/department/accounting/bill/upload-images/$id',
//         data: formData,
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'image uploaded successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to upload images',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to upload images',
//       );
//     }
//   }

//   /// DELETE: Delete an image from a bill
//   static Future<ApiResponse<Map<String, dynamic>>> deleteImage({
//     required String id,
//     required String imageId,
//   }) async {
//     try {
//       final response = await _dio.delete(
//         '/api/department/accounting/bill/deleteimage/$id/$imageId',
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && response.data['ok'] == true) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'image deleted successfully',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to delete image',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to delete image',
//       );
//     }
//   }

//   /// POST: Sync bill to payments
//   static Future<ApiResponse<Map<String, dynamic>>> syncToPayments({
//     required String billId,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/department/accounting/bill/synctopayments/$billId',
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && (response.data['ok'] == true || response.data['success'] == true)) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'bill sent to payment section',
//           data: response.data['data'] ?? {},
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to sync bill',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to sync bill',
//       );
//     }
//   }

//   /// GET: Get all customers
//   static Future<ApiResponse<List<Map<String, dynamic>>>> getAllCustomers({
//     required String organizationId,
//   }) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/accounting/customer/getallcustomers',
//         queryParameters: {'organizationId': organizationId},
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && (response.data['ok'] == true || response.data['success'] == true)) {
//         final data = response.data['data'];
//         List<Map<String, dynamic>> customers = [];

//         if (data is List) {
//           customers = List<Map<String, dynamic>>.from(data);
//         }

//         return ApiResponse<List<Map<String, dynamic>>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Customers retrieved successfully',
//           data: customers,
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to retrieve customers',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve customers',
//       );
//     }
//   }

//   /// GET: Get all projects
//   static Future<ApiResponse<List<Map<String, dynamic>>>> getAllProjects({
//     required String organizationId,
//   }) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/accounting/project/getallprojects',
//         queryParameters: {'organizationId': organizationId},
//         options: Options(validateStatus: (status) => status != null && status < 500),
//       );

//       if (response.statusCode == 200 && (response.data['ok'] == true || response.data['success'] == true)) {
//         final data = response.data['data'];
//         List<Map<String, dynamic>> projects = [];

//         if (data is List) {
//           projects = List<Map<String, dynamic>>.from(data);
//         }

//         return ApiResponse<List<Map<String, dynamic>>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Projects retrieved successfully',
//           data: projects,
//         );
//       }

//       return ApiResponse(
//         success: false,
//         statusCode: response.statusCode ?? 400,
//         message: response.data['message'] ?? 'Failed to retrieve projects',
//       );
//     } on DioException catch (e) {
//       return ApiResponse(
//         success: false,
//         statusCode: e.response?.statusCode ?? 0,
//         message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve projects',
//       );
//     }
//   }
//}
/// GET: Get all bills with filtering
// static Future<ApiResponse<Map<String, dynamic>>> getAllBills(
//   Map<String, dynamic> queryParams,
// ) async {
//   try {
//     final response = await _dio.get(
//       '/api/department/accounting/bill/getallbills',
//       queryParameters: queryParams,
//       options: Options(validateStatus: (status) => status != null && status < 500),
//     );

//     if (response.statusCode == 200 && (response.data['ok'] == true || response.data['success'] == true)) {
//       final data = response.data['data'];
//       if (data is List) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Bills retrieved successfully',
//           data: {'data': data},
//         );
//       } else if (data is Map<String, dynamic>) {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Bills retrieved successfully',
//           data: data,
//         );
//       } else {
//         return ApiResponse<Map<String, dynamic>>(
//           success: true,
//           statusCode: 200,
//           message: response.data['message'] ?? 'Bills retrieved successfully',
//           data: {'data': []},
//         );
//       }
//     }

//     return ApiResponse(
//       success: false,
//       statusCode: response.statusCode ?? 400,
//       message: response.data['message'] ?? 'Failed to retrieve bills',
//     );
//   } on DioException catch (e) {
//     return ApiResponse(
//       success: false,
//       statusCode: e.response?.statusCode ?? 0,
//       message: e.response?.data?['message'] ?? e.message ?? 'Failed to retrieve bills',
//     );
//   }
// }

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class BillsService {
  static final Dio _dio = ApiService.dio;

  // ===================== BILLS APIS =====================

  /// 14A POST: Create new bill (v1 - new version with paymentProof & paymentType)
  static Future<ApiResponse<Map<String, dynamic>>> createBill({
    required String organizationId,
    String? vendorId,
    required String vendorName,
    required String accountsPayable,
    String? subject,
    required String billDate,
    required String dueDate,
    required List<Map<String, dynamic>> items,
    required String paymentType,
    required double advancedAmount,
    required double totalAmount,
    double? discountPercentage,
    double? taxPercentage,
    String? notes,
    List<File>? hotCopyFiles,
    List<File>? paymentProofFiles,
  }) async {
    try {
      final formData = FormData.fromMap({
        'organizationId': organizationId,
        'vendorName': vendorName,
        'accountsPayable': accountsPayable,
        'billDate': billDate,
        'dueDate': dueDate,
        'items': items,
        'paymentType': paymentType,
        'advancedAmount': advancedAmount,
        'totalAmount': totalAmount,
        if (vendorId != null) 'vendorId': vendorId,
        if (subject != null) 'subject': subject,
        if (discountPercentage != null)
          'discountPercentage': discountPercentage,
        if (taxPercentage != null) 'taxPercentage': taxPercentage,
        if (notes != null) 'notes': notes,
      });

      // Hot copy files under field name 'files'
      if (hotCopyFiles != null) {
        for (var file in hotCopyFiles) {
          formData.files.add(
            MapEntry(
              'files',
              await MultipartFile.fromFile(
                file.path,
                filename: file.path.split(Platform.pathSeparator).last,
              ),
            ),
          );
        }
      }

      // Payment proof files under field name 'paymentProof'
      if (paymentProofFiles != null) {
        for (var file in paymentProofFiles) {
          formData.files.add(
            MapEntry(
              'paymentProof',
              await MultipartFile.fromFile(
                file.path,
                filename: file.path.split(Platform.pathSeparator).last,
              ),
            ),
          );
        }
      }

      final response = await _dio.post(
        '/api/department/accounting/bill/v1/createbill',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Bill created successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to create bill',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to create bill',
      );
    }
  }

  /// 15 GET: Get all bills with filters and pagination
  static Future<ApiResponse<Map<String, dynamic>>> getAllBills({
    required String organizationId,
    String? vendorId,
    int? page,
    int? limit,
    String? date,
    String? search,
    String? sortBy,
    String? sortOrder,
    String? createdFromDate,
    String? createdToDate,
    String? billFromDate,
    String? billToDate,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (organizationId != null)
        queryParams['organizationId'] = organizationId;
      if (vendorId != null) queryParams['vendorId'] = vendorId;
      if (page != null) queryParams['page'] = page;
      if (limit != null) queryParams['limit'] = limit;
      if (date != null) queryParams['date'] = date;
      if (search != null) queryParams['search'] = search;
      if (sortBy != null) queryParams['sortBy'] = sortBy;
      if (sortOrder != null) queryParams['sortOrder'] = sortOrder;
      if (createdFromDate != null)
        queryParams['createdFromDate'] = createdFromDate;
      if (createdToDate != null) queryParams['createdToDate'] = createdToDate;
      if (billFromDate != null) queryParams['billFromDate'] = billFromDate;
      if (billToDate != null) queryParams['billToDate'] = billToDate;

      final response = await _dio.get(
        '/api/department/accounting/bill/getallbill',
        queryParameters: queryParams,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Bill retrieved successfully',
          data: {
            'bills': response.data['data'] ?? [],
            'pagination': response.data['pagination'] ?? {},
          },
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve bills',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve bills',
      );
    }
  }

  /// 16 GET: Get single bill by ID
  static Future<ApiResponse<Map<String, dynamic>>> getSingleBill({
    required String id,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/bill/getsinglebill/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'bill retrieved successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve bill',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve bill',
      );
    }
  }

  /// 17 DELETE: Delete bill by ID
  static Future<ApiResponse<Map<String, dynamic>>> deleteBill({
    required String id,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/bill/deletebill/$id',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'bill deleted successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete bill',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete bill',
      );
    }
  }

  /// 17A POST: Update bill by ID
  static Future<ApiResponse<Map<String, dynamic>>> updateBill({
    required String id,
    required Map<String, dynamic> updateData,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/bill/updatebill/$id',
        data: updateData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'Bill updated successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to update bill',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to update bill',
      );
    }
  }

  /// 17B POST: Upload hot copy images for a bill
  static Future<ApiResponse<Map<String, dynamic>>> uploadImages({
    required String id,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();
      for (var file in files) {
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split(Platform.pathSeparator).last,
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/api/department/accounting/bill/upload-images/$id',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'image uploaded successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to upload images',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to upload images',
      );
    }
  }

  /// 17C DELETE: Delete a hot copy image from a bill
  static Future<ApiResponse<Map<String, dynamic>>> deleteImage({
    required String id,
    required String imageId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/bill/deleteimage/$id/$imageId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'image deleted successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete image',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete image',
      );
    }
  }

  /// 17D POST: Sync bill to payments section
  static Future<ApiResponse<Map<String, dynamic>>> syncToPayments({
    required String billId,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/bill/synctopayments/$billId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 &&
          (response.data['ok'] == true || response.data['success'] == true)) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'bill sent to payment section',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to sync bill',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ?? e.message ?? 'Failed to sync bill',
      );
    }
  }

  /// 18 POST: Upload payment proof files for a bill
  static Future<ApiResponse<Map<String, dynamic>>> uploadPaymentProof({
    required String id,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();
      for (var file in files) {
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split(Platform.pathSeparator).last,
            ),
          ),
        );
      }

      final response = await _dio.post(
        '/api/department/accounting/bill/upload-payment-proof/$id',
        data: formData,
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'image uploaded successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to upload payment proof',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to upload payment proof',
      );
    }
  }

  /// 19 DELETE: Delete a payment proof file from a bill
  static Future<ApiResponse<Map<String, dynamic>>> deletePaymentProof({
    required String id,
    required String imageId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/bill/deletepaymentproof/$id/$imageId',
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 && response.data['ok'] == true) {
        return ApiResponse<Map<String, dynamic>>(
          success: true,
          statusCode: 200,
          message: response.data['message'] ?? 'image deleted successfully',
          data: response.data['data'] ?? {},
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to delete payment proof',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to delete payment proof',
      );
    }
  }

  /// GET: Get all customers
  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllCustomers({
    required String organizationId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/customer/getallcustomers',
        queryParameters: {'organizationId': organizationId},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      if (response.statusCode == 200 &&
          (response.data['ok'] == true || response.data['success'] == true)) {
        final data = response.data['data'];
        List<Map<String, dynamic>> customers = [];

        if (data is List) {
          customers = List<Map<String, dynamic>>.from(data);
        }

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message:
              response.data['message'] ?? 'Customers retrieved successfully',
          data: customers,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: response.data['message'] ?? 'Failed to retrieve customers',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve customers',
      );
    }
  }

  static Future<ApiResponse<List<Map<String, dynamic>>>> getAllProjects({
    required String organizationId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/project/getallprojects',
        queryParameters: {'organizationId': organizationId},
        options: Options(
          validateStatus: (status) => status != null && status < 500,
          responseType: ResponseType.json, // 👈 add this
        ),
      );

      // Handle if Dio returned a String instead of Map
      final responseData = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;

      if (response.statusCode == 200 &&
          (responseData['ok'] == true || responseData['success'] == true)) {
        final data = responseData['data'];
        List<Map<String, dynamic>> projects = [];

        if (data is List) {
          projects = data
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        }

        return ApiResponse<List<Map<String, dynamic>>>(
          success: true,
          statusCode: 200,
          message: responseData['message'] ?? 'Projects retrieved successfully',
          data: projects,
        );
      }

      return ApiResponse(
        success: false,
        statusCode: response.statusCode ?? 400,
        message: responseData['message'] ?? 'Failed to retrieve projects',
      );
    } on DioException catch (e) {
      return ApiResponse(
        success: false,
        statusCode: e.response?.statusCode ?? 0,
        message:
            e.response?.data?['message'] ??
            e.message ??
            'Failed to retrieve projects',
      );
    }
  }
}

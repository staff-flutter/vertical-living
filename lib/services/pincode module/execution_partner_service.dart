// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// class ExecutionPartnerService {
//   static final Dio _dio = ApiService.dio;

//   static Map<String, dynamic> _handleError(Object e) {
//     if (e is DioException) {
//       if (e.response?.data is Map<String, dynamic>) {
//         return e.response!.data;
//       }
//       return {
//         'ok': false,
//         'message': e.response?.data?.toString() ?? 'An unknown error occurred',
//       };
//     }
//     return {'ok': false, 'message': e.toString()};
//   }

//   // Get all execution partners with filters, pagination
//   static Future<Map<String, dynamic>> getAllExecutionPartners({
//     required String organizationId,
//     int page = 1,
//     int limit = 10,
//     String? search,
//     String? createdFromDate,
//     String? createdToDate,
//     String? sortBy,
//     String? sortOrder,
//   }) async {
//     try {
//       final queryParameters = <String, dynamic>{
//         'organizationId': organizationId,
//         'page': page,
//         'limit': limit,
//         if (search != null) 'search': search,
//         if (createdFromDate != null) 'createdFromDate': createdFromDate,
//         if (createdToDate != null) 'createdToDate': createdToDate,
//         if (sortBy != null) 'sortBy': sortBy,
//         if (sortOrder != null) 'sortOrder': sortOrder,
//       };

//       final response = await _dio.get(
//         '/api/department/accounting/execution-partner/getallexecutionpartner',
//         queryParameters: queryParameters,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Create a new execution partner with documents & shop images upload
//   static Future<Map<String, dynamic>> createExecutionPartner({
//     required String organizationId,
//     required String firstName,
//     String? companyName,
//     String? email,
//     String? phone,
//     String? location,
//     double? openingBalance,
//     List<String>? works,
//     String? mapUrl,
//     List<MultipartFile>? files,
//     List<MultipartFile>? shopImages,
//   }) async {
//     try {
//       final formData = FormData.fromMap({
//         'organizationId': organizationId,
//         'firstName': firstName,
//         if (companyName != null) 'companyName': companyName,
//         if (email != null) 'email': email,
//         if (phone != null) 'phone': phone,
//         if (location != null) 'location': location,
//         if (openingBalance != null) 'openingBalance': openingBalance,
//         if (works != null) 'works': works,
//         if (mapUrl != null) 'mapUrl': mapUrl,
//         if (files != null) 'files': files,
//         if (shopImages != null) 'shopImages': shopImages,
//       });
//       final response = await _dio.post(
//         '/api/department/accounting/execution-partner/createexecutionpartner',
//         data: formData,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Quick create execution partner (minimal fields, no documents/images)
//   static Future<Map<String, dynamic>> quickCreateExecutionPartner({
//     required String organizationId,
//     required String firstName,
//     String? companyName,
//     String? category,
//     String? email,
//     String? phone,
//     String? address,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/department/accounting/execution-partner/quick/createexecutionpartner',
//         data: {
//           'organizationId': organizationId,
//           'firstName': firstName,
//           if (companyName != null) 'companyName': companyName,
//           if (category != null) 'category': category,
//           if (email != null) 'email': email,
//           if (phone != null) 'phone': phone,
//           if (address != null) 'address': address,
//         },
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Update main profile image
//   static Future<Map<String, dynamic>> updateMainImage(
//     String executionPartnerId,
//     MultipartFile mainImage,
//   ) async {
//     try {
//       final formData = FormData.fromMap({'mainImage': mainImage});
//       final response = await _dio.put(
//         '/api/department/accounting/execution-partner/update-main-image/$executionPartnerId',
//         data: formData,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Update execution partner details (editable fields only, no documents/shopImages)
//   static Future<Map<String, dynamic>> updateExecutionPartner(
//     String executionPartnerId, {
//     String? firstName,
//     String? companyName,
//     String? category,
//     String? email,
//     String? phone,
//     String? address,
//     String? location,
//     String? mapUrl,
//     double? openingBalance,
//     List<String>? works,
//     DateTime? nextAvailable,
//     int? maxSites,
//     int? avgDelayDays,
//     int? crewSize,
//     int? escalationLoad,
//     double? defectRate,
//     String? gstin,
//     String? panNumber,
//     String? tanNumber,
//     String? msmeNo,
//     String? cin,
//     String? businessStructure,
//     String? bankName,
//     String? accountHolder,
//     String? accountNumber,
//     String? ifscCode,
//     String? branch,
//     String? upiId,
//     String? paymentTerms,
//   }) async {
//     try {
//       final response = await _dio.put(
//         '/api/department/accounting/execution-partner/updateexecutionpartner/$executionPartnerId',
//         data: {
//           if (firstName != null) 'firstName': firstName,
//           if (companyName != null) 'companyName': companyName,
//           if (category != null) 'category': category,
//           if (email != null) 'email': email,
//           if (phone != null) 'phone': phone,
//           if (address != null) 'address': address,
//           if (location != null) 'location': location,
//           if (mapUrl != null) 'mapUrl': mapUrl,
//           if (openingBalance != null) 'openingBalance': openingBalance,
//           if (works != null) 'works': works,
//           if (nextAvailable != null)
//             'nextAvailable': nextAvailable.toIso8601String(),
//           if (maxSites != null) 'maxSites': maxSites,
//           if (avgDelayDays != null) 'avgDelayDays': avgDelayDays,
//           if (crewSize != null) 'crewSize': crewSize,
//           if (escalationLoad != null) 'escalationLoad': escalationLoad,
//           if (defectRate != null) 'defectRate': defectRate,
//           if (gstin != null) 'gstin': gstin,
//           if (panNumber != null) 'panNumber': panNumber,
//           if (tanNumber != null) 'tanNumber': tanNumber,
//           if (msmeNo != null) 'msmeNo': msmeNo,
//           if (cin != null) 'cin': cin,
//           if (businessStructure != null) 'businessStructure': businessStructure,
//           if (bankName != null) 'bankName': bankName,
//           if (accountHolder != null) 'accountHolder': accountHolder,
//           if (accountNumber != null) 'accountNumber': accountNumber,
//           if (ifscCode != null) 'ifscCode': ifscCode,
//           if (branch != null) 'branch': branch,
//           if (upiId != null) 'upiId': upiId,
//           if (paymentTerms != null) 'paymentTerms': paymentTerms,
//         },
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Upload & append documents
//   static Future<Map<String, dynamic>> updateDocuments(
//     String executionPartnerId,
//     List<MultipartFile> files,
//   ) async {
//     try {
//       final formData = FormData.fromMap({'files': files});
//       final response = await _dio.put(
//         '/api/department/accounting/execution-partner/updateexecutionpartner/$executionPartnerId/document',
//         data: formData,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Upload & append shop images
//   static Future<Map<String, dynamic>> updateShopImages(
//     String executionPartnerId,
//     List<MultipartFile> shopImages,
//   ) async {
//     try {
//       final formData = FormData.fromMap({'shopImages': shopImages});
//       final response = await _dio.put(
//         '/api/department/accounting/execution-partner/updateexecutionpartner/$executionPartnerId/shopimages',
//         data: formData,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Delete execution partner
//   static Future<Map<String, dynamic>> deleteExecutionPartner(
//     String executionPartnerId,
//   ) async {
//     try {
//       final response = await _dio.delete(
//         '/api/department/accounting/execution-partner/deleteexecutionpartner/$executionPartnerId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get single execution partner (with caching)
//   static Future<Map<String, dynamic>> getSingleExecutionPartner(
//     String executionPartnerId,
//   ) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/accounting/execution-partner/singleexecutionpartner/$executionPartnerId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get execution partner dropdown list (name list) - used in Pincode module
//   // partner-assignment picker and Project Partner Allocation "Vendors" filter
//   static Future<Map<String, dynamic>> getAllExecutionPartnerNames(
//     String organizationId,
//   ) async {
//     try {
//       final response = await _dio.get(
//         '/api/department/accounting/execution-partner/getallexecutionpartner-drop-down/$organizationId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }
// }
import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class ExecutionPartnerService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      if (e.response?.data is Map<String, dynamic>) {
        return e.response!.data;
      }
      return {
        'ok': false,
        'message': e.response?.data?.toString() ?? 'An unknown error occurred',
      };
    }
    return {'ok': false, 'message': e.toString()};
  }

  // Get all execution partners with filters, pagination
  static Future<Map<String, dynamic>> getAllExecutionPartners({
    required String organizationId,
    int page = 1,
    int limit = 10,
    String? search,
    String? createdFromDate,
    String? createdToDate,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
        if (search != null) 'search': search,
        if (createdFromDate != null) 'createdFromDate': createdFromDate,
        if (createdToDate != null) 'createdToDate': createdToDate,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
      };

      final response = await _dio.get(
        '/api/department/accounting/execution-partner/getallexecutionpartner',
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Create a new execution partner with documents & shop images upload
  static Future<Map<String, dynamic>> createExecutionPartner({
    required String organizationId,
    required String firstName,
    String? companyName,
    String? email,
    String? phone,
    String? location,
    double? openingBalance,
    List<String>? works,
    String? mapUrl,
    List<MultipartFile>? files,
    List<MultipartFile>? shopImages,
  }) async {
    try {
      final formData = FormData.fromMap({
        'organizationId': organizationId,
        'firstName': firstName,
        if (companyName != null) 'companyName': companyName,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (location != null) 'location': location,
        if (openingBalance != null) 'openingBalance': openingBalance,
        if (works != null) 'works': works,
        if (mapUrl != null) 'mapUrl': mapUrl,
        if (files != null) 'files': files,
        if (shopImages != null) 'shopImages': shopImages,
      });
      final response = await _dio.post(
        '/api/department/accounting/execution-partner/createexecutionpartner',
        data: formData,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Quick create execution partner (minimal fields, no documents/images)
  static Future<Map<String, dynamic>> quickCreateExecutionPartner({
    required String organizationId,
    required String firstName,
    String? companyName,
    String? category,
    String? email,
    String? phone,
    String? address,
  }) async {
    try {
      final response = await _dio.post(
        '/api/department/accounting/execution-partner/quick/createexecutionpartner',
        data: {
          'organizationId': organizationId,
          'firstName': firstName,
          if (companyName != null) 'companyName': companyName,
          if (category != null) 'category': category,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update main profile image
  static Future<Map<String, dynamic>> updateMainImage(
    String executionPartnerId,
    MultipartFile mainImage,
  ) async {
    try {
      final formData = FormData.fromMap({'mainImage': mainImage});
      final response = await _dio.put(
        '/api/department/accounting/execution-partner/update-main-image/$executionPartnerId',
        data: formData,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update execution partner details (editable fields only, no documents/shopImages)
  //
  // NOTE: field-name mapping — the backend document uses different JSON keys
  // than the ones we use as Dart parameter names (kept for readability /
  // consistency with the rest of the codebase). Confirmed from a live
  // getSingleExecutionPartner response on 2026-07-08:
  //   panNumber      -> 'pan'
  //   tanNumber      -> 'tan'
  //   accountHolder  -> 'accHolderName'
  //   accountNumber  -> 'bankAccNo'
  //   branch         -> 'bankBranch'
  // If update ever 400s on one of these, double check the exact key with
  // backend — this mapping was inferred from the read shape, not confirmed
  // against the update route directly.
  static Future<Map<String, dynamic>> updateExecutionPartner(
    String executionPartnerId, {
    String? firstName,
    String? companyName,
    String? category,
    String? email,
    String? phone,
    String? address,
    String? location,
    String? mapUrl,
    double? openingBalance,
    List<String>? works,
    DateTime? nextAvailable,
    int? maxSimultaneousSites,
    int? averageDelayDays,
    int? crewSize,
    int? escalationLoad,
    double? defectRate,
    String? gstin,
    String? panNumber,
    String? tanNumber,
    String? msmeNo,
    String? cin,
    String? businessStructure,
    String? bankName,
    String? accountHolder,
    String? accountNumber,
    String? ifscCode,
    String? branch,
    String? upiId,
    String? paymentTerms,
  }) async {
    try {
      final response = await _dio.put(
        '/api/department/accounting/execution-partner/updateexecutionpartner/$executionPartnerId',
        data: {
          if (firstName != null) 'firstName': firstName,
          if (companyName != null) 'companyName': companyName,
          if (category != null) 'category': category,
          if (email != null) 'email': email,
          if (phone != null) 'phone': phone,
          if (address != null) 'address': address,
          if (location != null) 'location': location,
          if (mapUrl != null) 'mapUrl': mapUrl,
          if (openingBalance != null) 'openingBalance': openingBalance,
          if (works != null) 'works': works,
          if (nextAvailable != null)
            'nextAvailable': nextAvailable.toIso8601String(),
          if (maxSimultaneousSites != null)
            'maxSimultaneousSites': maxSimultaneousSites,
          if (averageDelayDays != null) 'averageDelayDays': averageDelayDays,
          if (crewSize != null) 'crewSize': crewSize,
          if (escalationLoad != null) 'escalationLoad': escalationLoad,
          if (defectRate != null) 'defectRate': defectRate,
          if (gstin != null) 'gstin': gstin,
          if (panNumber != null) 'pan': panNumber,
          if (tanNumber != null) 'tan': tanNumber,
          if (msmeNo != null) 'msmeNo': msmeNo,
          if (cin != null) 'cin': cin,
          if (businessStructure != null) 'businessStructure': businessStructure,
          if (bankName != null) 'bankName': bankName,
          if (accountHolder != null) 'accHolderName': accountHolder,
          if (accountNumber != null) 'bankAccNo': accountNumber,
          if (ifscCode != null) 'ifscCode': ifscCode,
          if (branch != null) 'bankBranch': branch,
          if (upiId != null) 'upiId': upiId,
          if (paymentTerms != null) 'paymentTerms': paymentTerms,
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Upload & append documents
  static Future<Map<String, dynamic>> updateDocuments(
    String executionPartnerId,
    List<MultipartFile> files,
  ) async {
    try {
      final formData = FormData.fromMap({'files': files});
      final response = await _dio.put(
        '/api/department/accounting/execution-partner/updateexecutionpartner/$executionPartnerId/document',
        data: formData,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Upload & append shop images
  static Future<Map<String, dynamic>> updateShopImages(
    String executionPartnerId,
    List<MultipartFile> shopImages,
  ) async {
    try {
      final formData = FormData.fromMap({'shopImages': shopImages});
      final response = await _dio.put(
        '/api/department/accounting/execution-partner/updateexecutionpartner/$executionPartnerId/shopimages',
        data: formData,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Delete execution partner
  static Future<Map<String, dynamic>> deleteExecutionPartner(
    String executionPartnerId,
  ) async {
    try {
      final response = await _dio.delete(
        '/api/department/accounting/execution-partner/deleteexecutionpartner/$executionPartnerId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get single execution partner (with caching)
  static Future<Map<String, dynamic>> getSingleExecutionPartner(
    String executionPartnerId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/execution-partner/singleexecutionpartner/$executionPartnerId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get execution partner dropdown list (name list) - used in Pincode module
  // partner-assignment picker and Project Partner Allocation "Vendors" filter
  //
  // NOTE: spec doc #35E lists this route as
  // 'getallexecutionpartnername/:organizationId', but that 404s. Confirmed
  // via web network tab on 2026-07-08 that the real deployed route is
  // 'getallexecutionpartner-drop-down/:organizationId'. Flag the doc mismatch
  // to backend; using the working path here.
  static Future<Map<String, dynamic>> getAllExecutionPartnerNames(
    String organizationId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/department/accounting/execution-partner/getallexecutionpartner-drop-down/$organizationId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}

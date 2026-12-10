// import 'package:dio/dio.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// class PincodeService {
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

//   // Create a new pincode serviceability record
//   static Future<Map<String, dynamic>> createPincode({
//     required String organizationId,
//     required String pincode,
//     String? areaName,
//     String? localityName,
//     String? taluk,
//     String? district,
//     String? zone,
//     String? state,
//     double? latitude,
//     double? longitude,
//     String? urbanClassification,
//     String? serviceStatus,
//     String? serviceMode,
//     bool? approvalRequired,
//     double? minOrderValue,
//     double? directMarginPercent,
//     double? partnerMarginPercent,
//     double? transportFactor,
//     double? installFactor,
//     double? serviceFactor,
//     double? complexityFactor,
//     String? riskLevel,
//     String? notes,
//     List<dynamic>? partners,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/pincode/createpincode',
//         data: {
//           'organizationId': organizationId,
//           'pincode': pincode,
//           if (areaName != null) 'areaName': areaName,
//           if (localityName != null) 'localityName': localityName,
//           if (taluk != null) 'taluk': taluk,
//           if (district != null) 'district': district,
//           if (zone != null) 'zone': zone,
//           if (state != null) 'state': state,
//           if (latitude != null) 'latitude': latitude,
//           if (longitude != null) 'longitude': longitude,
//           if (urbanClassification != null)
//             'urbanClassification': urbanClassification,
//           if (serviceStatus != null) 'serviceStatus': serviceStatus,
//           if (serviceMode != null) 'serviceMode': serviceMode,
//           if (approvalRequired != null) 'approvalRequired': approvalRequired,
//           if (minOrderValue != null) 'minOrderValue': minOrderValue,
//           if (directMarginPercent != null)
//             'directMarginPercent': directMarginPercent,
//           if (partnerMarginPercent != null)
//             'partnerMarginPercent': partnerMarginPercent,
//           if (transportFactor != null) 'transportFactor': transportFactor,
//           if (installFactor != null) 'installFactor': installFactor,
//           if (serviceFactor != null) 'serviceFactor': serviceFactor,
//           if (complexityFactor != null) 'complexityFactor': complexityFactor,
//           if (riskLevel != null) 'riskLevel': riskLevel,
//           if (notes != null) 'notes': notes,
//           if (partners != null) 'partners': partners,
//         },
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get all pincodes with pagination and filters
//   // NOTE: filter param names are inferred from the Pincode Master UI (search box,
//   // Service Status dropdown, Urban Classification dropdown). Confirm against the
//   // actual query keys the backend expects and adjust if they differ.
//   static Future<Map<String, dynamic>> getAllPincodes({
//     required String organizationId,
//     int page = 1,
//     int limit = 10,
//     String? search,
//     String? serviceStatus,
//     String? urbanClassification,
//     String? city,
//     String? state,
//     String? sortBy,
//     String? sortOrder,
//   }) async {
//     try {
//       final queryParameters = <String, dynamic>{
//         'organizationId': organizationId,
//         'page': page,
//         'limit': limit,
//         if (search != null) 'search': search,
//         if (serviceStatus != null) 'serviceStatus': serviceStatus,
//         if (urbanClassification != null)
//           'urbanClassification': urbanClassification,
//         if (city != null) 'city': city,
//         if (state != null) 'state': state,
//         if (sortBy != null) 'sortBy': sortBy,
//         if (sortOrder != null) 'sortOrder': sortOrder,
//       };

//       final response = await _dio.get(
//         '/api/pincode/get-all-pincodes',
//         queryParameters: queryParameters,
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Get single pincode details (with partner info)
//   static Future<Map<String, dynamic>> getSinglePincode(String pincodeId) async {
//     try {
//       final response = await _dio.get('/api/pincode/get-pincode/$pincodeId');
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Update pincode serviceability and business logic
//   static Future<Map<String, dynamic>> updatePincode(
//     String pincodeId, {
//     String? pincode,
//     String? areaName,
//     String? localityName,
//     String? taluk,
//     String? district,
//     String? zone,
//     String? state,
//     double? latitude,
//     double? longitude,
//     String? urbanClassification,
//     String? activeStatus,
//     String? serviceStatus,
//     String? serviceMode,
//     bool? approvalRequired,
//     double? minOrderValue,
//     double? directMarginPercent,
//     double? partnerMarginPercent,
//     double? transportFactor,
//     double? installFactor,
//     double? serviceFactor,
//     double? complexityFactor,
//     String? riskLevel,
//     String? notes,
//     String? reviewedBy,
//     List<dynamic>? partners,
//   }) async {
//     try {
//       final response = await _dio.patch(
//         '/api/pincode/update-pincode/$pincodeId',
//         data: {
//           if (pincode != null) 'pincode': pincode,
//           if (areaName != null) 'areaName': areaName,
//           if (localityName != null) 'localityName': localityName,
//           if (taluk != null) 'taluk': taluk,
//           if (district != null) 'district': district,
//           if (zone != null) 'zone': zone,
//           if (state != null) 'state': state,
//           if (latitude != null) 'latitude': latitude,
//           if (longitude != null) 'longitude': longitude,
//           if (urbanClassification != null)
//             'urbanClassification': urbanClassification,
//           if (activeStatus != null) 'activeStatus': activeStatus,
//           if (serviceStatus != null) 'serviceStatus': serviceStatus,
//           if (serviceMode != null) 'serviceMode': serviceMode,
//           if (approvalRequired != null) 'approvalRequired': approvalRequired,
//           if (minOrderValue != null) 'minOrderValue': minOrderValue,
//           if (directMarginPercent != null)
//             'directMarginPercent': directMarginPercent,
//           if (partnerMarginPercent != null)
//             'partnerMarginPercent': partnerMarginPercent,
//           if (transportFactor != null) 'transportFactor': transportFactor,
//           if (installFactor != null) 'installFactor': installFactor,
//           if (serviceFactor != null) 'serviceFactor': serviceFactor,
//           if (complexityFactor != null) 'complexityFactor': complexityFactor,
//           if (riskLevel != null) 'riskLevel': riskLevel,
//           if (notes != null) 'notes': notes,
//           if (reviewedBy != null) 'reviewedBy': reviewedBy,
//           if (partners != null) 'partners': partners,
//         },
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }

//   // Delete a pincode record from master list
//   static Future<Map<String, dynamic>> deletePincode(String pincodeId) async {
//     try {
//       final response = await _dio.delete(
//         '/api/pincode/deletepincode/$pincodeId',
//       );
//       return response.data;
//     } catch (e) {
//       return _handleError(e);
//     }
//   }
// }
import 'package:dio/dio.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

class PincodeService {
  static final Dio _dio = ApiService.dio;

  static Map<String, dynamic> _handleError(Object e) {
    if (e is DioException) {
      // Print the full raw error so failures show their real backend
      // message (e.g. validation errors) instead of just a generic
      // snackbar string. Safe to leave in during active development;
      // strip before release if you want quieter logs.
      // ignore: avoid_print
      print(
        'PincodeService error: '
        'status=${e.response?.statusCode} '
        'data=${e.response?.data} '
        'requestPath=${e.requestOptions.path} '
        'requestData=${e.requestOptions.data}',
      );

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

  // Converts a flat list of partner IDs (e.g. from
  // `_partners.map((p) => p['executionPartnerId'])`) into the shape the
  // backend expects on write: [{ partnerId: "<id>" }, ...].
  // CONFIRMED from live GET response: partners[] comes back as
  // [{ partnerId: { _id, firstName, phone, ... }, _id }] — i.e. nested
  // under 'partnerId', not a bare ID. We mirror that shape here so
  // create/update payloads match what the backend round-trips.
  static List<Map<String, dynamic>> _formatPartners(List<dynamic> partners) {
    return partners
        .where((id) => id != null)
        .map((id) => {'partnerId': id})
        .toList();
  }

  // Create a new pincode serviceability record
  // CONFIRMED against API docs: POST /api/pincode/create-pincode (kebab-case,
  // API #221) — the previous '/createpincode' path 404'd because it doesn't
  // match the registered route.
  static Future<Map<String, dynamic>> createPincode({
    required String organizationId,
    required String pincode,
    String? areaName,
    String? localityName,
    String? taluk,
    String? district,
    String? zone,
    String? state,
    double? latitude,
    double? longitude,
    String? urbanClassification,
    String? serviceStatus,
    String? serviceMode,
    bool? approvalRequired,
    double? minOrderValue,
    double? directMarginPercent,
    double? partnerMarginPercent,
    double? transportFactor,
    double? installFactor,
    double? serviceFactor,
    double? complexityFactor,
    String? riskLevel,
    String? notes,
    List<dynamic>? partners,
  }) async {
    try {
      final response = await _dio.post(
        '/api/pincode/create-pincode',
        data: {
          'organizationId': organizationId,
          'pincode': pincode,
          if (areaName != null) 'areaName': areaName,
          if (localityName != null) 'localityName': localityName,
          if (taluk != null) 'taluk': taluk,
          if (district != null) 'district': district,
          if (zone != null) 'zone': zone,
          if (state != null) 'state': state,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          if (urbanClassification != null)
            'urbanClassification': urbanClassification,
          if (serviceStatus != null) 'serviceStatus': serviceStatus,
          if (serviceMode != null) 'serviceMode': serviceMode,
          if (approvalRequired != null) 'approvalRequired': approvalRequired,
          if (minOrderValue != null) 'minOrderValue': minOrderValue,
          if (directMarginPercent != null)
            'directMarginPercent': directMarginPercent,
          if (partnerMarginPercent != null)
            'partnerMarginPercent': partnerMarginPercent,
          if (transportFactor != null) 'transportFactor': transportFactor,
          if (installFactor != null) 'installFactor': installFactor,
          if (serviceFactor != null) 'serviceFactor': serviceFactor,
          if (complexityFactor != null) 'complexityFactor': complexityFactor,
          if (riskLevel != null) 'riskLevel': riskLevel,
          if (notes != null) 'notes': notes,
          if (partners != null) 'partners': _formatPartners(partners),
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get all pincodes with pagination and filters
  // NOTE: filter param names are inferred from the Pincode Master UI (search box,
  // Service Status dropdown, Urban Classification dropdown). Confirm against the
  // actual query keys the backend expects and adjust if they differ.
  static Future<Map<String, dynamic>> getAllPincodes({
    required String organizationId,
    int page = 1,
    int limit = 10,
    String? search,
    String? serviceStatus,
    String? urbanClassification,
    String? city,
    String? state,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'organizationId': organizationId,
        'page': page,
        'limit': limit,
        if (search != null) 'search': search,
        if (serviceStatus != null) 'serviceStatus': serviceStatus,
        if (urbanClassification != null)
          'urbanClassification': urbanClassification,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
      };

      final response = await _dio.get(
        '/api/pincode/get-all-pincodes',
        queryParameters: queryParameters,
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Get single pincode details (with partner info)
  static Future<Map<String, dynamic>> getSinglePincode(String pincodeId) async {
    try {
      final response = await _dio.get('/api/pincode/get-pincode/$pincodeId');
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Update pincode serviceability and business logic
  static Future<Map<String, dynamic>> updatePincode(
    String pincodeId, {
    String? pincode,
    String? areaName,
    String? localityName,
    String? taluk,
    String? district,
    String? zone,
    String? state,
    double? latitude,
    double? longitude,
    String? urbanClassification,
    String? activeStatus,
    String? serviceStatus,
    String? serviceMode,
    bool? approvalRequired,
    double? minOrderValue,
    double? directMarginPercent,
    double? partnerMarginPercent,
    double? transportFactor,
    double? installFactor,
    double? serviceFactor,
    double? complexityFactor,
    String? riskLevel,
    String? notes,
    String? reviewedBy,
    List<dynamic>? partners,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/pincode/update-pincode/$pincodeId',
        data: {
          if (pincode != null) 'pincode': pincode,
          if (areaName != null) 'areaName': areaName,
          if (localityName != null) 'localityName': localityName,
          if (taluk != null) 'taluk': taluk,
          if (district != null) 'district': district,
          if (zone != null) 'zone': zone,
          if (state != null) 'state': state,
          if (latitude != null) 'latitude': latitude,
          if (longitude != null) 'longitude': longitude,
          if (urbanClassification != null)
            'urbanClassification': urbanClassification,
          if (activeStatus != null) 'activeStatus': activeStatus,
          if (serviceStatus != null) 'serviceStatus': serviceStatus,
          if (serviceMode != null) 'serviceMode': serviceMode,
          if (approvalRequired != null) 'approvalRequired': approvalRequired,
          if (minOrderValue != null) 'minOrderValue': minOrderValue,
          if (directMarginPercent != null)
            'directMarginPercent': directMarginPercent,
          if (partnerMarginPercent != null)
            'partnerMarginPercent': partnerMarginPercent,
          if (transportFactor != null) 'transportFactor': transportFactor,
          if (installFactor != null) 'installFactor': installFactor,
          if (serviceFactor != null) 'serviceFactor': serviceFactor,
          if (complexityFactor != null) 'complexityFactor': complexityFactor,
          if (riskLevel != null) 'riskLevel': riskLevel,
          if (notes != null) 'notes': notes,
          if (reviewedBy != null) 'reviewedBy': reviewedBy,
          if (partners != null) 'partners': _formatPartners(partners),
        },
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }

  // Delete a pincode record from master list
  // CONFIRMED against API docs: DELETE /api/pincode/delete-pincode/:id
  // (kebab-case, API #225) — the previous '/deletepincode/:id' path would
  // have 404'd the same way createPincode's did.
  static Future<Map<String, dynamic>> deletePincode(String pincodeId) async {
    try {
      final response = await _dio.delete(
        '/api/pincode/delete-pincode/$pincodeId',
      );
      return response.data;
    } catch (e) {
      return _handleError(e);
    }
  }
}

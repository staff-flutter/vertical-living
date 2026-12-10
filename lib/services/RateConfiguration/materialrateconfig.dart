// // import 'package:dio/dio.dart';

// // import '../core/api_service_auth.dart';

// // class MaterialRateConfigService {
// //   static final Dio _dio = ApiService.dio;

// //   // Helper to process and log response
// //   T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
// //     if (transform != null) return transform(response.data);
// //     return response.data;
// //   }

// //   // Helper to process errors
// //   T handleError<T>(Object error, [StackTrace? stackTrace]) {
// //     if (error is DioException) {
// //       if (error.response != null) {
// //         throw error.response?.data ?? error.message;
// //       } else {
// //         throw error.message.toString();
// //       }
// //     } else {
// //       throw error.toString();
// //     }
// //   }

// //   /// 284. Get all material categories for an organization
// //   Future<List<dynamic>> getCategories(String organizationId) async {
// //     try {
// //       final response = await _dio.get(
// //         '/api/quote/rateconfig/categories/$organizationId',
// //       );
// //       return processResponse<List<dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? [],
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return [];
// //     }
// //   }

// //   /// 284A. Get categories where isProductSpecific == true — used in Pre Sales
// //   Future<List<dynamic>> getPreSalesCategories(String organizationId) async {
// //     try {
// //       final response = await _dio.get(
// //         '/api/quote/rateconfig/categories/v1/presales/$organizationId',
// //       );
// //       return processResponse<List<dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? [],
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return [];
// //     }
// //   }

// //   /// 284B. Get categories where isProductSpecific == true — used in Internal Quote / Materials
// //   Future<List<dynamic>> getInternalQuoteCategories(
// //     String organizationId,
// //   ) async {
// //     try {
// //       final response = await _dio.get(
// //         '/api/quote/rateconfig/categories/v1/internalquote/$organizationId',
// //       );
// //       return processResponse<List<dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? [],
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return [];
// //     }
// //   }

// //   /// 285. Get all material items under a specific category
// //   Future<List<dynamic>> getCategoryItems(String categoryId) async {
// //     try {
// //       final response = await _dio.get(
// //         '/api/quote/rateconfig/categories/$categoryId/items',
// //       );
// //       return processResponse<List<dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? [],
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return [];
// //     }
// //   }

// //   /// 286. Create a new material category
// //   Future<Map<String, dynamic>> createCategory({
// //     required String organizationId,
// //     required String name,
// //     required List<Map<String, dynamic>> fields,
// //     required bool isProductSpecific,
// //   }) async {
// //     try {
// //       final response = await _dio.post(
// //         '/api/quote/rateconfig/categories',
// //         data: {
// //           'organizationId': organizationId,
// //           'name': name,
// //           'fields': fields,
// //           'isProductSpecific': isProductSpecific,
// //         },
// //       );
// //       return processResponse<Map<String, dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   /// 286A. Update a category (only name, field names, and isProductSpecific — NOT field types)
// //   /// PUT /api/quote/rateconfig/categories/update/:organizationId/:categoryId
// //   Future<Map<String, dynamic>> updateCategory({
// //     required String categoryId,
// //     required String organizationId,
// //     required String name,
// //     required List<Map<String, dynamic>> fields,
// //     required bool isProductSpecific,
// //   }) async {
// //     try {
// //       final response = await _dio.put(
// //         '/api/quote/rateconfig/categories/update/$organizationId/$categoryId',
// //         data: {
// //           'name': name,
// //           'fields': fields,
// //           'isProductSpecific': isProductSpecific,
// //         },
// //       );
// //       return processResponse<Map<String, dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   /// 287. Delete a category and all its items
// //   Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
// //     try {
// //       final response = await _dio.delete(
// //         '/api/quote/rateconfig/categories/$categoryId',
// //       );
// //       return processResponse<Map<String, dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   /// 288. Create multiple items under a category
// //   Future<List<dynamic>> createCategoryItems({
// //     required String organizationId,
// //     required String categoryId,
// //     required List<Map<String, dynamic>> items,
// //   }) async {
// //     try {
// //       final response = await _dio.post(
// //         '/api/quote/rateconfig/categories/$organizationId/$categoryId/items',
// //         data: {'items': items},
// //       );
// //       return processResponse<List<dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? [],
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return [];
// //     }
// //   }

// //   /// 289. Update a single material item
// //   Future<Map<String, dynamic>> updateItem(
// //     String itemId,
// //     Map<String, dynamic> fields,
// //   ) async {
// //     try {
// //       final response = await _dio.put(
// //         '/api/quote/rateconfig/items/$itemId',
// //         data: fields,
// //       );
// //       return processResponse<Map<String, dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   /// 290. Delete a single material item
// //   Future<Map<String, dynamic>> deleteItem(String itemId) async {
// //     try {
// //       final response = await _dio.delete('/api/quote/rateconfig/items/$itemId');
// //       return processResponse<Map<String, dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return {};
// //     }
// //   }

// //   /// 290A. Update whatsIncluded / whatsNotIncluded / disclaimer for a category
// //   Future<Map<String, dynamic>> updateCategoryDescription({
// //     required String categoryId,
// //     required String
// //     field, // "whatsIncluded" | "whatsNotIncluded" | "disclaimer"
// //     required String content,
// //   }) async {
// //     try {
// //       final response = await _dio.put(
// //         '/api/quote/rateconfig/categories/$categoryId/description',
// //         data: {'field': field, 'content': content},
// //       );
// //       return processResponse<Map<String, dynamic>>(
// //         response,
// //         transform: (data) => data['data'] ?? {},
// //       );
// //     } catch (e, stack) {
// //       handleError(e, stack);
// //       return {};
// //     }
// //   }
// // }
// import 'dart:io';

// import 'package:dio/dio.dart';

// import '../core/api_service_auth.dart';

// class MaterialRateConfigService {
//   static final Dio _dio = ApiService.dio;

//   // Helper to process and log response
//   T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
//     if (transform != null) return transform(response.data);
//     return response.data;
//   }

//   // Helper to process errors
//   T handleError<T>(Object error, [StackTrace? stackTrace]) {
//     if (error is DioException) {
//       if (error.response != null) {
//         throw error.response?.data ?? error.message;
//       } else {
//         throw error.message.toString();
//       }
//     } else {
//       throw error.toString();
//     }
//   }

//   /// 284. Get all material categories for an organization
//   Future<List<dynamic>> getCategories(String organizationId) async {
//     try {
//       final response = await _dio.get(
//         '/api/quote/rateconfig/categories/$organizationId',
//       );
//       return processResponse<List<dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? [],
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return [];
//     }
//   }

//   /// 284A. Get all material categories for an organization, scoped to the
//   /// Presales module. Backed by the v1 module-specific endpoint:
//   /// GET /api/quote/rateconfig/categories/v1/presales/{organizationId}
//   Future<List<dynamic>> getPresalesCategories(String organizationId) async {
//     try {
//       final response = await _dio.get(
//         '/api/quote/rateconfig/categories/v1/presales/$organizationId',
//       );
//       return processResponse<List<dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? [],
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return [];
//     }
//   }

//   /// 285. Get all material items under a specific category
//   Future<List<dynamic>> getCategoryItems(String categoryId) async {
//     try {
//       final response = await _dio.get(
//         '/api/quote/rateconfig/categories/$categoryId/items',
//       );
//       return processResponse<List<dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? [],
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return [];
//     }
//   }

//   /// 286. Create a new material category
//   Future<Map<String, dynamic>> createCategory({
//     required String organizationId,
//     required String name,
//     required List<Map<String, dynamic>> fields,
//     required bool isProductSpecific,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/quote/rateconfig/categories',
//         data: {
//           'organizationId': organizationId,
//           'name': name,
//           'fields': fields,
//           'isProductSpecific': isProductSpecific,
//         },
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 286A. Update a category (only name, field names, and isProductSpecific — NOT field types)
//   Future<Map<String, dynamic>> updateCategory({
//     required String categoryId,
//     required String organizationId,
//     required String name,
//     required List<Map<String, dynamic>> fields,
//     required bool isProductSpecific,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/quote/rateconfig/categories',
//         data: {
//           'name': name,
//           'fields': fields,
//           'isProductSpecific': isProductSpecific,
//         },
//         queryParameters: {
//           'categoryId': categoryId,
//           'organizationId': organizationId,
//         },
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 287. Delete a category and all its items
//   Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
//     try {
//       final response = await _dio.delete(
//         '/api/quote/rateconfig/categories/$categoryId',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 288. Create multiple items under a category
//   Future<List<dynamic>> createCategoryItems({
//     required String organizationId,
//     required String categoryId,
//     required List<Map<String, dynamic>> items,
//   }) async {
//     try {
//       final response = await _dio.post(
//         '/api/quote/rateconfig/categories/$organizationId/$categoryId/items',
//         data: {'items': items},
//       );
//       return processResponse<List<dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? [],
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return [];
//     }
//   }

//   /// 289. Update a single material item
//   Future<Map<String, dynamic>> updateItem(
//     String itemId,
//     Map<String, dynamic> fields,
//   ) async {
//     try {
//       final response = await _dio.put(
//         '/api/quote/rateconfig/items/$itemId',
//         data: fields,
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 290. Delete a single material item
//   Future<Map<String, dynamic>> deleteItem(String itemId) async {
//     try {
//       final response = await _dio.delete('/api/quote/rateconfig/items/$itemId');
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 290A. Update whatsIncluded / whatsNotIncluded / disclaimer for a category
//   Future<Map<String, dynamic>> updateCategoryDescription({
//     required String categoryId,
//     required String
//     field, // "whatsIncluded" | "whatsNotIncluded" | "disclaimer"
//     required String content,
//   }) async {
//     try {
//       final response = await _dio.put(
//         '/api/quote/rateconfig/categories/$categoryId/description',
//         data: {'field': field, 'content': content},
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   // ───────────────────────────────────────────────────────────────────────
//   // NEW — added to support the Items table Image column and the Catalogue
//   // viewer page. These endpoints/paths are NOT confirmed against the live
//   // backend; they follow the same REST conventions and FormData multipart
//   // upload style as the rest of this service (mirrors the existing
//   // multipart FormData pattern used elsewhere in the app, e.g.
//   // updateQuotePDFDetails). Adjust the path strings below if the backend
//   // expects something different — everything else (response shape via
//   // processResponse/handleError) follows the established pattern so a path
//   // change is a one-line fix per method.
//   // ───────────────────────────────────────────────────────────────────────

//   /// 291. Upload/replace the image for a single rate-config item.
//   /// POST /api/quote/rateconfig/items/{itemId}/image  (multipart/form-data)
//   /// Returns the updated item (expected to include the new image URL under
//   /// item.data.<imageFieldKey> or a top-level `imageUrl`, depending on how
//   /// the backend stores it — calling code should re-fetch via
//   /// getCategoryItems/updateItem result to pick up the final shape).
//   Future<Map<String, dynamic>> uploadCategoryItemImage({
//     required String itemId,
//     required File imageFile,
//   }) async {
//     try {
//       final fileName = imageFile.path.split(Platform.pathSeparator).last;
//       final formData = FormData.fromMap({
//         'image': await MultipartFile.fromFile(
//           imageFile.path,
//           filename: fileName,
//         ),
//       });
//       final response = await _dio.post(
//         '/api/quote/rateconfig/items/$itemId/image',
//         data: formData,
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 292. List catalogue documents (PDFs/images) attached to a category.
//   /// GET /api/quote/rateconfig/categories/{categoryId}/catalogue
//   Future<List<dynamic>> getCategoryCatalogueDocuments(String categoryId) async {
//     try {
//       final response = await _dio.get(
//         '/api/quote/rateconfig/categories/$categoryId/catalogue',
//       );
//       return processResponse<List<dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? [],
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return [];
//     }
//   }

//   /// 293. Upload a catalogue document (PDF or image) for a category.
//   /// POST /api/quote/rateconfig/categories/{categoryId}/catalogue
//   /// (multipart/form-data)
//   Future<Map<String, dynamic>> uploadCategoryCatalogueDocument({
//     required String categoryId,
//     required File file,
//   }) async {
//     try {
//       final fileName = file.path.split(Platform.pathSeparator).last;
//       final formData = FormData.fromMap({
//         'file': await MultipartFile.fromFile(file.path, filename: fileName),
//       });
//       final response = await _dio.post(
//         '/api/quote/rateconfig/categories/$categoryId/catalogue',
//         data: formData,
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }

//   /// 294. Delete a catalogue document by its id.
//   /// DELETE /api/quote/rateconfig/categories/catalogue/{documentId}
//   Future<Map<String, dynamic>> deleteCategoryCatalogueDocument(
//     String documentId,
//   ) async {
//     try {
//       final response = await _dio.delete(
//         '/api/quote/rateconfig/categories/catalogue/$documentId',
//       );
//       return processResponse<Map<String, dynamic>>(
//         response,
//         transform: (data) => data['data'] ?? {},
//       );
//     } catch (e, stack) {
//       handleError(e, stack);
//       return {};
//     }
//   }
// }
import 'dart:io';

import 'package:dio/dio.dart';

import '../core/api_service_auth.dart';

class MaterialRateConfigService {
  static final Dio _dio = ApiService.dio;

  // Helper to process and log response
  T processResponse<T>(Response response, {T Function(dynamic)? transform}) {
    if (transform != null) return transform(response.data);
    return response.data;
  }

  // Helper to process errors
  T handleError<T>(Object error, [StackTrace? stackTrace]) {
    if (error is DioException) {
      if (error.response != null) {
        throw error.response?.data ?? error.message;
      } else {
        throw error.message.toString();
      }
    } else {
      throw error.toString();
    }
  }

  /// 284. Get all material categories for an organization
  Future<List<dynamic>> getCategories(String organizationId) async {
    try {
      final response = await _dio.get(
        '/api/quote/rateconfig/categories/$organizationId',
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 284A. Categories where isProductSpecific is true — used in Presales.
  Future<List<dynamic>> getPresalesCategories(String organizationId) async {
    try {
      final response = await _dio.get(
        '/api/quote/rateconfig/categories/v1/presales/$organizationId',
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 284B. Categories where isProductSpecific is true — used in the
  /// general Materials / Internal Quote module.
  Future<List<dynamic>> getInternalQuoteCategories(
    String organizationId,
  ) async {
    try {
      final response = await _dio.get(
        '/api/quote/rateconfig/categories/v1/internalquote/$organizationId',
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 285. Get all material items under a specific category
  Future<List<dynamic>> getCategoryItems(String categoryId) async {
    try {
      final response = await _dio.get(
        '/api/quote/rateconfig/categories/$categoryId/items',
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 286. Create a new material category
  Future<Map<String, dynamic>> createCategory({
    required String organizationId,
    required String name,
    required List<Map<String, dynamic>> fields,
    required bool isProductSpecific,
  }) async {
    try {
      final response = await _dio.post(
        '/api/quote/rateconfig/categories',
        data: {
          'organizationId': organizationId,
          'name': name,
          'fields': fields,
          'isProductSpecific': isProductSpecific,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 286A. Update a category (name, field names, isProductSpecific — NOT
  /// field types). Corrected to PUT /categories/update/:organizationId/:categoryId
  /// (previous version of this method incorrectly used a POST with query
  /// params on the bare /categories path — fixed here).
  Future<Map<String, dynamic>> updateCategory({
    required String categoryId,
    required String organizationId,
    required String name,
    required List<Map<String, dynamic>> fields,
    required bool isProductSpecific,
  }) async {
    try {
      final response = await _dio.put(
        '/api/quote/rateconfig/categories/update/$organizationId/$categoryId',
        data: {
          'name': name,
          'fields': fields,
          'isProductSpecific': isProductSpecific,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 287. Delete a category and all its items
  Future<Map<String, dynamic>> deleteCategory(String categoryId) async {
    try {
      final response = await _dio.delete(
        '/api/quote/rateconfig/categories/$categoryId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 288. Create multiple items under a category
  Future<List<dynamic>> createCategoryItems({
    required String organizationId,
    required String categoryId,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final response = await _dio.post(
        '/api/quote/rateconfig/categories/$organizationId/$categoryId/items',
        data: {'items': items},
      );
      return processResponse<List<dynamic>>(
        response,
        transform: (data) => data['data'] ?? [],
      );
    } catch (e, stack) {
      handleError(e, stack);
      return [];
    }
  }

  /// 289. Update a single material item (flat object with fields to update)
  Future<Map<String, dynamic>> updateItem(
    String itemId,
    Map<String, dynamic> fields,
  ) async {
    try {
      final response = await _dio.put(
        '/api/quote/rateconfig/items/$itemId',
        data: fields,
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290. Delete a single material item
  Future<Map<String, dynamic>> deleteItem(String itemId) async {
    try {
      final response = await _dio.delete('/api/quote/rateconfig/items/$itemId');
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290A. Update whatsIncluded / whatsNotIncluded / disclaimer for a category
  Future<Map<String, dynamic>> updateCategoryDescription({
    required String categoryId,
    required String
    field, // "whatsIncluded" | "whatsNotIncluded" | "disclaimer"
    required String content,
  }) async {
    try {
      final response = await _dio.put(
        '/api/quote/rateconfig/categories/$categoryId/description',
        data: {'field': field, 'content': content},
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // 290B — Version History
  // ───────────────────────────────────────────────────────────────────────

  /// 290B. Get the change/version history for a category (optionally
  /// scoped to a single item). Supports pagination.
  Future<Map<String, dynamic>> getVersionHistory({
    required String organizationId,
    required String categoryId,
    String? itemId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'organizationId': organizationId,
        'categoryId': categoryId,
        'page': page,
        'limit': limit,
      };
      if (itemId != null && itemId.isNotEmpty) {
        queryParams['itemId'] = itemId;
      }
      final response = await _dio.get(
        '/api/quote/rateconfig/version/get-all',
        queryParameters: queryParams,
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data is Map<String, dynamic> ? data : {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // 290C–290E — Rate Configuration Backup
  // (Deleted categories/items land here; can be viewed and restored.)
  // ───────────────────────────────────────────────────────────────────────

  /// 290C. Fetch all deleted Rate Configuration backups for an organization.
  Future<Map<String, dynamic>> getAllBackups({
    required String organizationId,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/quote/rateconfig/backup/get-all',
        queryParameters: {
          'organizationId': organizationId,
          'page': page,
          'limit': limit,
        },
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data is Map<String, dynamic> ? data : {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290D. Fetch a single backup record by id (full details before restore).
  Future<Map<String, dynamic>> getSingleBackup(String backupId) async {
    try {
      final response = await _dio.get(
        '/api/quote/rateconfig/backup/single/$backupId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290E. Restore deleted data from a backup record. The backup record is
  /// permanently removed after a successful restore.
  Future<Map<String, dynamic>> restoreBackup({
    required String organizationId,
    required String backupId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/quote/rateconfig/backup/restore/$organizationId/$backupId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // 290F–290I — Rate Configuration Catalogue
  // NOTE: these live under a different base path (/api/materialshop/...)
  // than the rest of this service (/api/quote/rateconfig/...) — confirmed
  // from the backend spec, not a typo.
  // ───────────────────────────────────────────────────────────────────────

  /// 290F. Upload material catalogue documents (PDF/Image, multiple files)
  /// for a material category. If a document already exists for this
  /// organization + category, files are appended; otherwise a new
  /// catalogue document is created.
  Future<Map<String, dynamic>> uploadCatalogueDocuments({
    required String organizationId,
    required String materialCategoryId,
    required String categoryName,
    required List<File> files,
  }) async {
    try {
      final formData = FormData();
      formData.fields
        ..add(MapEntry('organizationId', organizationId))
        ..add(MapEntry('materialCategoryId', materialCategoryId))
        ..add(MapEntry('categoryName', categoryName));
      for (final file in files) {
        final fileName = file.path.split(Platform.pathSeparator).last;
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(file.path, filename: fileName),
          ),
        );
      }
      final response = await _dio.post(
        '/api/materialshop/document/uploadmaterials/v1',
        data: formData,
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290G. Fetch the material shop document (uploaded catalogue files +
  /// extraction info) for a specific material category.
  Future<Map<String, dynamic>> getCatalogueDocument(String categoryId) async {
    try {
      final response = await _dio.get(
        '/api/materialshop/document/getsingle/v1/$categoryId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290H. Delete a single uploaded catalogue file from a category's
  /// material shop document. `categoryId` here is the material shop
  /// document id (per spec), `fileId` is the uploaded file id to remove.
  Future<Map<String, dynamic>> deleteCatalogueFile({
    required String categoryId,
    required String fileId,
  }) async {
    try {
      final response = await _dio.delete(
        '/api/materialshop/document/deletefile/$categoryId/$fileId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  /// 290I. Extract material item details from an uploaded catalogue file
  /// via AI processing. Reads category fields dynamically and saves
  /// extracted items into the material item collection. `id` is the
  /// material shop document id, `fileId` is the uploaded file to extract.
  Future<Map<String, dynamic>> extractCatalogueFile({
    required String organizationId,
    required String categoryId,
    required String id,
    required String fileId,
  }) async {
    try {
      final response = await _dio.put(
        '/api/materialshop/document/extract/v1/$organizationId/$categoryId/$id/$fileId',
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }

  // ───────────────────────────────────────────────────────────────────────
  // Item image upload — NOT in the provided endpoint spec (290B–290I cover
  // version history, backup, and catalogue, not per-item image upload).
  // Until a dedicated endpoint is confirmed, item images are uploaded the
  // same way any other item field is updated: PUT the image field's key
  // through updateItem (289) as part of a normal multipart-free JSON PUT,
  // OR — since image fields are files, not JSON-serializable values — via
  // this dedicated multipart endpoint, kept under the same
  // /api/quote/rateconfig/items path as updateItem/deleteItem for
  // consistency. CONFIRM this path with backend before relying on it.
  // ───────────────────────────────────────────────────────────────────────

  /// Upload/replace the image for a single rate-config item.
  /// POST /api/quote/rateconfig/items/{itemId}/image (multipart/form-data)
  /// ⚠️ Unconfirmed — not part of the 290B–290I spec provided. Flagged for
  /// backend confirmation; update the path here once confirmed.
  Future<Map<String, dynamic>> uploadCategoryItemImage({
    required String itemId,
    required File imageFile,
  }) async {
    try {
      final fileName = imageFile.path.split(Platform.pathSeparator).last;
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          imageFile.path,
          filename: fileName,
        ),
      });
      final response = await _dio.post(
        '/api/quote/rateconfig/items/$itemId/image',
        data: formData,
      );
      return processResponse<Map<String, dynamic>>(
        response,
        transform: (data) => data['data'] ?? {},
      );
    } catch (e, stack) {
      handleError(e, stack);
      return {};
    }
  }
}
